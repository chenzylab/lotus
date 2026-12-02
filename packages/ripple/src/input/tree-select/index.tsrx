import { useInputGroup } from '../input-group/input-group-context.js';
import { track, untrack, effect, type Tracked } from 'ripple';
import {
    TreeSelectFoundation,
    buildKeyEntities,
    flattenTreeData,
    calcExpandedKeys,
    calcAllExpandedKeys,
    calcCheckedKeys,
    computeSearchResult,
    normalizeCheckedKeysToValue,
    foldTags,
    getNodeKey,
    getNodeDisabled,
    getNodeChildren,
    getNodeIsLeaf,
    type TreeSelectState,
    type TreeSelectCheckRelation,
    type TreeNodeData,
    type FilterTreeNode,
    type KeyEntities,
    type FlatTreeNode,
    type KeyMapProps,
} from '@lotus/foundation/input/tree-select';
import type { FloatingPosition } from '@lotus/foundation/base/floating-position';
import { calcVirtualRange } from '@lotus/foundation/base/virtual-list';
import { IconChevronDown, IconChevronRight, IconClear, IconLoading, IconSearch } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { Popover } from '../../show/popover/index.tsrx';
import { Highlight } from '../../show/highlight/index.tsrx';
import { Checkbox } from '../checkbox/index.tsrx';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type TreeSelectSize = 'large' | 'default' | 'small';
export type TreeSelectValidateStatus = 'default' | 'warning' | 'error';
export type { TreeSelectCheckRelation };
export type { TreeNodeData };

export interface TreeSelectProps {
    treeData?: MaybeTracked<TreeNodeData[]>;
    /** 自定义字段名映射，适配字段名不是 key/label/value/children/disabled/isLeaf
     * 的数据源（对齐 Semi Tree/TreeSelect `keyMaps`）。 */
    keyMaps?: KeyMapProps;
    value?: MaybeTracked<string | string[]>;
    defaultValue?: string | string[];
    multiple?: boolean;
    disabled?: MaybeTracked<boolean>;
    placeholder?: any;
    size?: MaybeTracked<TreeSelectSize>;
    validateStatus?: MaybeTracked<TreeSelectValidateStatus>;
    borderless?: boolean;
    showClear?: boolean;
    position?: FloatingPosition;
    /** 多选三态级联开关，'unRelated' 时选中态互相独立，默认 'related'。 */
    checkRelation?: TreeSelectCheckRelation;
    /** 多选：父全选时 value 只保留父 key，不逐一列出子孙，默认 true。 */
    autoMergeValue?: boolean;
    /** 多选：value 只保留叶子节点 key，默认 false，优先级高于 autoMergeValue。 */
    leafOnly?: boolean;
    /** 多选标签超出该数量后折叠为 "+N"。 */
    maxTagCount?: number;
    expandedKeys?: MaybeTracked<string[]>;
    defaultExpandedKeys?: string[];
    defaultExpandAll?: boolean;
    autoExpandParent?: boolean;
    onExpand?: (expandedKeys: string[], info: { expanded: boolean; node: TreeNodeData }) => void;
    filterTreeNode?: FilterTreeNode;
    /** 搜索字段；默认 label 使用 keyMaps.label 映射，其它字段优先。过滤回调第二参仍为字符串。 */
    treeNodeFilterProp?: string;
    showFilteredOnly?: boolean;
    searchPlaceholder?: any;
    onSearch?: (input: string) => void;
    loadData?: (node: TreeNodeData) => Promise<TreeNodeData[]>;
    onLoad?: (loadedKeys: string[], node: TreeNodeData) => void;
    onLoadError?: (node: TreeNodeData, error: unknown) => void;
    /** 接管普通标签；label/原始节点/搜索原文变化时重建标签内容，参数为当前快照。 */
    renderLabel?: (label: any, node: TreeNodeData, searchWord: string) => any;
    /** 大数据量场景下开启固定行高虚拟滚动（对齐 Select/Cascader 已验证的实现
     * 模式，复用同一份 `base/virtual-list.ts` 纯算法）——`flatNodes` 已经是
     * "展开路径上可见节点"的扁平数组，天然固定行高（不因层级/展开状态变化），
     * 直接对这个一维数组做虚拟化即可，不需要像 Cascader 那样按列拆分。 */
    virtualize?: { height?: number; itemSize: number };
    onChange?: (value: string | string[] | undefined) => void;
    onSelect?: (selectedKey: string | null, selected: boolean, node: TreeNodeData) => void;
    onClear?: () => void;
    onFocus?: (event: FocusEvent) => void;
    onBlur?: (event: FocusEvent) => void;
    onDropdownVisibleChange?: (visible: boolean) => void;
    /** 浮层挂载的目标容器，不传则挂载在 Popover 默认位置（对齐 Semi getPopupContainer）。 */
    getPopupContainer?: () => HTMLElement | null;
    /** 浮层层级（对齐 Semi zIndex）。 */
    zIndex?: number;
    /** 浮层与触发器的间距微调（对齐 Semi dropdownMargin，透传给 Popover spacing）。 */
    dropdownMargin?: number;
    /** 浮层内容点击是否阻止事件冒泡到 document（对齐 Semi stopPropagation，默认 true）。 */
    stopPropagation?: boolean;
    /** 自定义清除按钮图标（对齐 Semi clearIcon）。 */
    clearIcon?: any;
    /** 挂载时默认展开面板（对齐 Semi defaultOpen，非受控展开态的初值）。 */
    defaultOpen?: boolean;
    /** 完全自定义触发器渲染，替换默认展示区域（对齐 Semi triggerRender）。 */
    triggerRender?: (props: { value: string | string[] | undefined; placeholder: any; open: boolean; disabled: boolean }) => any;
    /** 多选标签自定义渲染（对齐 Semi renderSelectedItem），接收
     * `(node, { index, onClose })`，onClose 需调用方自行绑定到移除触发点。 */
    renderSelectedItem?: (node: TreeNodeData, meta: { index: number; onClose: () => void }) => any;
    /** filterTreeNode 开启时自动聚焦搜索框；trigger 模式初始化打开面板，dropdown 模式在打开后聚焦。 */
    searchAutoFocus?: boolean;
    /** 搜索框内容非空时是否展示清除按钮（对齐 Semi showSearchClear，默认 true）。 */
    showSearchClear?: boolean;
    /** 触发器前缀内容（对齐 Semi prefix）。 */
    prefix?: any;
    /** 触发器后缀内容（对齐 Semi suffix）。 */
    suffix?: any;
    /** 内嵌标签文案，渲染在触发器内部（对齐 Semi insetLabel）。 */
    insetLabel?: any;
    /** 触发器上方/下方插槽（对齐 Semi outerTopSlot/outerBottomSlot）。 */
    outerTopSlot?: any;
    outerBottomSlot?: any;
    /** 折叠时 "+N" 是否 hover 弹出展示被折叠的标签（对齐 Semi showRestTagsPopover，默认 false）。 */
    showRestTagsPopover?: boolean;
    /** 折叠气泡 Popover 的透传配置（对齐 Semi restTagsPopoverProps）。 */
    restTagsPopoverProps?: Record<string, any>;
    /** 多选场景勾选是否严格按 disabled 节点隔离级联（对齐 Semi disableStrictly，
     * 默认 false——disabled 节点参与正常三态级联；true 时 disabled 节点的选中
     * 状态独立，不受父节点批量操作影响）。 */
    disableStrictly?: boolean;
    /** 点击触发展开/收起的方式（对齐 Semi expandAction），'click' 整行可点，
     * 'doubleClick' 双击展开，false 只能点展开图标。 */
    expandAction?: 'click' | 'doubleClick' | false;
    /** 自定义展开图标；函数每个存活控件挂载时调用一次，expanded 为 getter，需在 JSX/派生值中读取。
     * 静态内容由外层控件接管点击；函数绑定传入 onClick 时会停止冒泡，避免重复展开。 */
    expandIcon?: any | ((props: { onClick: (e: MouseEvent) => void; className: string; expanded: boolean }) => any);
    /** 自定义搜索框；false 隐藏 dropdown/单选 trigger 搜索框，多选 trigger 沿用内置输入。
     * 单选 trigger 回调每次挂载执行一次，value 为 getter；onChange 沿用 Event 契约。 */
    searchRender?: boolean | ((inputProps: { value: string; placeholder: any; onChange: (event: Event) => void }) => any);
    /** 搜索框位置（对齐 Semi searchPosition），'trigger' 允许直接在触发器上输入过滤。 */
    searchPosition?: 'dropdown' | 'trigger';
    /** 替换整行内容；每个存活行挂载时调用一次。level/className/data/checkStatus/filtered/searchWord
     * 通过 getter 更新，需在 JSX/派生值内读取，避免 setup 解构成静态快照。
     * filtered 只表示节点自身命中；searchWord 为当前搜索原文，空搜索时为 ''。 */
    renderFullLabel?: (props: { level: number; className: string; onExpand: (e: MouseEvent) => void; onClick: (e: MouseEvent) => void; onDoubleClick: (e: MouseEvent) => void; expandIcon: any; checkStatus: { checked: boolean; halfChecked: boolean }; data: TreeNodeData; filtered: boolean; searchWord: string; onCheck?: (e: MouseEvent | KeyboardEvent) => void }) => any;
    /** 默认选中项展示字段；keyMaps.label 优先，树行始终使用映射后的 label。 */
    treeNodeLabelProp?: string;
    /** 是否开启动画（对齐 Semi motion/motionExpand，lotus 用纯 CSS transition 恒定实现，此开关仅控制是否应用该 transition）。 */
    motion?: boolean;
    /** 聚焦时是否阻止浏览器自动滚动到视口，透传给原生 focus() 同名选项（对齐 Semi preventScroll）。 */
    preventScroll?: boolean;
    /** 多选 + searchPosition="trigger" 时，是否允许触发器内标签换行显示多行（对齐 Semi triggerTagWrap）。 */
    triggerTagWrap?: boolean;
    /** 单选场景选中一个节点后是否自动关闭面板（对齐 Semi clickToHide，默认 true）。 */
    clickToHide?: boolean;
    /** 浮层超出视口时是否自动调整弹出方向（对齐 Semi autoAdjustOverflow，透传给 Popover，默认 true）。 */
    autoAdjustOverflow?: boolean;
    'aria-label'?: string;
    style?: Record<string, any>;
    class?: string;
}

function toKeyArray(value: string | string[] | undefined): string[] {
    if (value === undefined) return [];
    return Array.isArray(value) ? value : [value];
}

function TreeSelectSearchContent({ render, inputProps }: {
    render: Exclude<TreeSelectProps['searchRender'], boolean | undefined>;
    inputProps: Parameters<Exclude<TreeSelectProps['searchRender'], boolean | undefined>>[0];
}) {
    return render(inputProps);
}

function TreeSelectLabelContent({ render, label, data, searchWord }: {
    render: NonNullable<TreeSelectProps['renderLabel']>;
    label: any;
    data: TreeNodeData;
    searchWord: string;
}) {
    return render(label, data, searchWord);
}

type TreeSelectFullLabelProps = Parameters<NonNullable<TreeSelectProps['renderFullLabel']>>[0];

function TreeSelectFullLabelContent({ render, labelProps }: {
    render: NonNullable<TreeSelectProps['renderFullLabel']>;
    labelProps: TreeSelectFullLabelProps;
}) {
    return render(labelProps);
}

type TreeSelectExpandIconProps = { onClick: (event: MouseEvent) => void; className: string; expanded: boolean };

function TreeSelectExpandIconContent({ render, iconProps }: {
    render: (props: TreeSelectExpandIconProps) => any;
    iconProps: TreeSelectExpandIconProps;
}) {
    return render(iconProps);
}

function TreeSelectExpandControl({ node, expanded, loading, icon, onExpand }: {
    node: Tracked<FlatTreeNode>;
    expanded: Tracked<boolean>;
    loading: Tracked<boolean>;
    icon?: TreeSelectProps['expandIcon'];
    onExpand: (event: MouseEvent) => void;
}) @{
    // 函数图标也只在存活控件挂载时调用；expanded 由模板读取 getter。
    const iconProps: TreeSelectExpandIconProps = {
        onClick: onExpand,
        className: 'lotus-tree-select-switcher-icon',
        get expanded() { return expanded.value; },
    };
    <>
        @if (loading.value) {
            <span class="lotus-tree-select-switcher" onClick={(event: MouseEvent) => event.stopPropagation()}>
                <span class="lotus-tree-select-switcher-loading"><IconLoading /></span>
            </span>
        } @else if (!node.value.isLeaf) {
            <span
                class={['lotus-tree-select-switcher', !icon && expanded.value ? 'lotus-tree-select-switcher-expanded' : ''].filter(Boolean).join(' ')}
                onClick={onExpand}
            >
                @if (typeof icon === 'function') {
                    <TreeSelectExpandIconContent render={icon} iconProps={iconProps} />
                } @else if (icon) {
                    <span class="lotus-tree-select-switcher-icon">{icon}</span>
                } @else {
                    <IconChevronRight />
                }
            </span>
        } @else {
            <span class="lotus-tree-select-switcher lotus-tree-select-switcher-placeholder" onClick={(event: MouseEvent) => event.stopPropagation()} />
        }
        <style>
            .lotus-tree-select-switcher {
                display: flex;
                align-items: center;
                justify-content: center;
                flex-shrink: 0;
                width: 20px;
                height: 20px;
                cursor: pointer;
                color: var(--lotus-color-text-2);
                transition: transform 0.2s ease;
            }
            .lotus-tree-select-switcher-icon {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                max-width: 100%;
                max-height: 100%;
                overflow: hidden;
                white-space: nowrap;
            }
            .lotus-tree-select-switcher-placeholder { cursor: default; }
            .lotus-tree-select-switcher-expanded { transform: rotate(90deg); }
            .lotus-tree-select-switcher-loading {
                display: flex;
                animation: lotus-tree-select-spin 1s linear infinite;
            }
            @keyframes lotus-tree-select-spin { to { transform: rotate(360deg); } }
        </style>
    </>
}

interface TreeSelectNodeItemProps {
    node: Tracked<FlatTreeNode>;
    multiple: boolean;
    /** `selected`/`checked`/`halfChecked`/`expanded`/`active` 必须传
     * `Tracked<boolean>` 容器本身而非解出的 `.value`——这几个字段依赖父组件
     * `state`/`activeIndex` 后续变化持续更新，而 Ripple 的自定义组件 props
     * 只在挂载时捕获一次普通值，不会响应父组件重渲染（真机复现：多选勾选
     * 父节点后，已挂载的父节点行 checkbox 不会勾上，但之后因勾选而新展开
     * 出来的子节点却能正确显示勾选态——因为新挂载实例才会拿到最新值）。
     * 详见 `feedback_ripple_tracked_prop_must_pass_container` 记录。 */
    selected: Tracked<boolean>;
    checked: Tracked<boolean>;
    halfChecked: Tracked<boolean>;
    expanded: Tracked<boolean>;
    active: Tracked<boolean>;
    id?: MaybeTracked<string>;
    loading: Tracked<boolean>;
    filtered: Tracked<boolean>;
    searchWord: Tracked<string>;
    disabled: MaybeTracked<boolean>;
    renderLabel?: (label: any, node: TreeNodeData, searchWord: string) => any;
    renderFullLabel?: TreeSelectProps['renderFullLabel'];
    expandAction: 'click' | 'doubleClick' | false;
    expandIcon?: any | ((props: { onClick: (e: MouseEvent) => void; className: string; expanded: boolean }) => any);
    onToggleExpand: (key: string, data: TreeNodeData, hasChildren: boolean) => void;
    onSelectNode: (key: string, data: TreeNodeData) => void;
}

/** 单个树节点行的渲染抽成子组件，供虚拟化/非虚拟化两条渲染路径共用
 * （对齐 Select/Cascader 已验证的同一模式）。`active` 是键盘导航的虚拟
 * 焦点（aria-activedescendant 模式），与 `selected`/`checked` 这类真正
 * 的选中态是两回事。 */
function TreeSelectNodeItem({
    node,
    multiple,
    selected,
    checked,
    halfChecked,
    expanded,
    active,
    id,
    loading,
    filtered,
    searchWord,
    disabled,
    renderLabel,
    renderFullLabel,
    expandAction,
    expandIcon,
    onToggleExpand,
    onSelectNode,
}: TreeSelectNodeItemProps) @{
    const nodeLabelId = `lotus-tree-select-label-${Math.random().toString(36).slice(2)}`;
    const nodeClassName = track<string>(() => ['lotus-tree-select-node', !multiple && selected.value ? 'lotus-tree-select-node-selected' : '', active.value ? 'lotus-tree-select-node-active' : '', node.value.disabled ? 'lotus-tree-select-node-disabled' : ''].filter(Boolean).join(' '));

    function handleExpandClick(event: MouseEvent) {
        event.stopPropagation();
        event.stopImmediatePropagation();
        if (loading.value || node.value.isLeaf) return;
        onToggleExpand(node.value.key, node.value.data, node.value.hasChildren);
    }

    let lastSelectionClickAt: number | undefined;

    /** doubleClick 首击立即选择，后续点击延长逐行 500ms 静默窗口，无尾随调用。 */
    function handleRowClick() {
        if (expandAction === 'doubleClick') {
            const now = performance.now();
            const suppressed = lastSelectionClickAt !== undefined && now - lastSelectionClickAt < 500;
            lastSelectionClickAt = now;
            if (suppressed) return;
        }
        onSelectNode(node.value.key, node.value.data);
    }

    function handleCheck(event: MouseEvent | KeyboardEvent) {
        if (resolveProp(disabled) || node.value.disabled) return;
        event.stopPropagation();
        onSelectNode(node.value.key, node.value.data);
    }

    /** expandAction='click' 对齐 Semi 真实语义：整行点击同时触发选中和
     * 展开（不是"只展开不选中"，调研已核实 Semi TreeNode.onClick 源码：
     * onSelect(e) 后紧接着 onExpand(e)，两者都会发生）。 */
    function handleRowClickWithExpand() {
        onSelectNode(node.value.key, node.value.data);
        if (!node.value.isLeaf) onToggleExpand(node.value.key, node.value.data, node.value.hasChildren);
    }

    /** 双击事件负责展开；此前的首个 click 已执行选择。 */
    function handleDoubleClick(event: MouseEvent) {
        event.stopPropagation();
        event.stopImmediatePropagation();
        if (expandAction !== 'doubleClick' || node.value.isLeaf) return;
        onToggleExpand(node.value.key, node.value.data, node.value.hasChildren);
    }

    const expandControl = <TreeSelectExpandControl node={node} expanded={expanded} loading={loading} icon={expandIcon} onExpand={handleExpandClick} />;

    // 回调仅在行挂载时执行；动态字段由 JSX 读取 getter，避免状态更新替换整行。
    const fullLabelProps: TreeSelectFullLabelProps | undefined = renderFullLabel ? {
        get level() { return node.value.level; },
        get className() { return nodeClassName.value; },
        onExpand: handleExpandClick,
        onClick: expandAction === 'click' ? handleRowClickWithExpand : handleRowClick,
        onDoubleClick: handleDoubleClick,
        expandIcon: expandControl,
        checkStatus: {
            get checked() { return checked.value; },
            get halfChecked() { return halfChecked.value; },
        },
        get data() { return node.value.data; },
        get filtered() { return filtered.value; },
        get searchWord() { return searchWord.value; },
        onCheck: multiple ? handleCheck : undefined,
    } : undefined;

    <>
    @if (renderFullLabel) {
        <TreeSelectFullLabelContent render={renderFullLabel} labelProps={fullLabelProps!} />
    } @else {
    <div
        id={resolveProp(id)}
        role="treeitem"
        aria-selected={!multiple && selected.value}
        aria-disabled={node.value.disabled}
        aria-expanded={!node.value.isLeaf ? expanded.value : undefined}
        class={nodeClassName.value}
        style={{ paddingLeft: `${node.value.level * 20}px` }}
        onDblClick={handleDoubleClick}
    >
        {expandControl}

        @if (multiple) {
            <span class="lotus-tree-select-node-checkbox" onClick={(event: MouseEvent) => event.stopPropagation()}>
                <Checkbox addonId={nodeLabelId} checked={checked} indeterminate={halfChecked} disabled={track(() => !!resolveProp(disabled) || !!node.value.disabled)} onChange={() => onSelectNode(node.value.key, node.value.data)} />
            </span>
        }

        <span id={nodeLabelId} class="lotus-tree-select-node-content" onClick={expandAction === 'click' ? handleRowClickWithExpand : handleRowClick}>
            @if (node.value.icon) {
                <span class="lotus-tree-select-node-icon">{node.value.icon}</span>
            }
            <span class="lotus-tree-select-node-label">
                @if (renderLabel) {
                    @for (const data of [node.value.data]; key data) {
                        @for (const label of [node.value.label]; key label) {
                            @for (const word of [searchWord.value]; key word) {
                                <TreeSelectLabelContent render={renderLabel} label={label} data={data} searchWord={word} />
                            }
                        }
                    }
                } @else if (typeof node.value.label === 'string' && filtered.value && searchWord.value) {
                    <Highlight
                        component="span"
                        sourceString={track(() => String(node.value.label))}
                        searchWords={track(() => [searchWord.value])}
                        highlightClassName="lotus-tree-select-label-highlight"
                        highlightStyle={{ backgroundColor: 'inherit', color: 'var(--lotus-color-link)', fontWeight: 'var(--lotus-font-weight-bold)' }}
                    />
                } @else {
                    <span>{node.value.label}</span>
                }
            </span>
        </span>
    </div>
    }

    <style>
        .lotus-tree-select-node {
            display: flex;
            align-items: center;
            gap: 4px;
            min-height: 32px;
            border-radius: var(--lotus-border-radius-small);
        }

        .lotus-tree-select-node:hover:not(.lotus-tree-select-node-disabled) {
            background: var(--lotus-color-fill-0);
        }

        .lotus-tree-select-node-selected {
            background: var(--lotus-color-fill-1);
            color: var(--lotus-color-primary);
        }

        .lotus-tree-select-node-active {
            background: var(--lotus-color-fill-0);
        }

        .lotus-tree-select-node-disabled {
            color: var(--lotus-color-disabled-text);
            cursor: not-allowed;
        }

        .lotus-tree-select-node-checkbox {
            display: inline-flex;
            align-items: center;
            flex-shrink: 0;
        }

        .lotus-tree-select-node-content {
            display: flex;
            align-items: center;
            gap: 6px;
            flex: 1;
            min-width: 0;
            cursor: pointer;
            padding: 2px 4px;
        }

        .lotus-tree-select-node-icon {
            display: flex;
            align-items: center;
            flex-shrink: 0;
        }

        .lotus-tree-select-node-label {
            min-width: 0;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
    </style>
    </>
}

/**
 * TreeSelect：树形选择器。本质是"Select 式触发器外壳 + Tree 渲染逻辑塞进
 * 浮层"——算法层（entity 索引、展开、三态级联、搜索）100% 复用 Tree 的
 * 四个纯函数模块（经 Foundation re-export），不重新实现；渲染层不直接嵌入
 * 整个 `<Tree>` 组件（会有双重搜索框/容器样式冲突，状态也难以和触发器
 * 联动），而是内联一份精简的节点渲染（去掉 Tree 自带的外层容器/搜索框/
 * 空状态定位，只保留展开开关+checkbox+label 三个核心视觉单元）。
 *
 * 触发器开关状态管理（document 级 mousedown 常驻监听 + 双 contains 判断）
 * 照搬 Cascader 已验证过的模式。响应式派生值（columns/searchResults 等）
 * 统一直接读 `state.xxx` 建立依赖，不经过 Foundation 方法（对齐 Cascader
 * 踩坑 #74 的教训——`foundation.method()` 内部用 `untrack()` 包裹的
 * `getState()` 会阻断 track() 的响应式依赖追踪）。
 */
export function TreeSelect({
    treeData: treeDataProp = [],
    keyMaps,
    value: valueProp,
    defaultValue,
    multiple = false,
    disabled: disabledProp,
    placeholder,
    size: sizeProp,
    validateStatus: validateStatusProp = 'default',
    borderless = false,
    showClear = false,
    position = 'bottomLeft',
    checkRelation = 'related',
    autoMergeValue = true,
    leafOnly = false,
    maxTagCount,
    expandedKeys: expandedKeysProp,
    defaultExpandedKeys,
    defaultExpandAll = false,
    autoExpandParent = true,
    onExpand,
    filterTreeNode = false,
    treeNodeFilterProp = 'label',
    showFilteredOnly = false,
    searchPlaceholder,
    onSearch,
    loadData,
    onLoad,
    onLoadError,
    renderLabel,
    virtualize,
    onChange,
    onSelect,
    onClear,
    onFocus: onFocusProp,
    onBlur: onBlurProp,
    onDropdownVisibleChange,
    getPopupContainer,
    zIndex,
    dropdownMargin,
    stopPropagation = true,
    clearIcon,
    defaultOpen = false,
    triggerRender,
    renderSelectedItem,
    searchAutoFocus = false,
    showSearchClear = true,
    prefix,
    suffix,
    insetLabel,
    outerTopSlot,
    outerBottomSlot,
    showRestTagsPopover = false,
    restTagsPopoverProps,
    disableStrictly = false,
    expandAction = false,
    expandIcon,
    searchRender,
    searchPosition = 'dropdown',
    renderFullLabel,
    treeNodeLabelProp = 'label',
    preventScroll,
    clickToHide = true,
    autoAdjustOverflow = true,
    'aria-label': ariaLabel,
    style,
    class: className,
}: TreeSelectProps) @{
    const treeData = track(() => resolveProp(treeDataProp));
    const value = track(() => resolveProp(valueProp));
    const { size, disabled, onFocus, onBlur } = useInputGroup(sizeProp, disabledProp, onFocusProp, onBlurProp);
    const validateStatus = track(() => resolveProp(validateStatusProp));
    const expandedKeys = track(() => resolveProp(expandedKeysProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    // 注意：这里必须传入已经算好的值（而非 `() => ...` 函数形式）——
    // `track(fn)` 单参数函数重载创建的是只读 Derived，下方 loadData 异步
    // 加载完子节点后需要手动 `entities.value = buildKeyEntities(...)`
    // 强制刷新（因为 treeData 是外部 prop 不是 track，loadData 直接 mutate
    // 了 treeData 内部某个节点的 children，引用不变，这个 derived 即使是
    // 函数形式也不会自动感知这次 mutation），若仍用函数形式初始化，这次
    // 手动赋值会在开发模式下触发 Ripple 的 "Writing to a read-only
    // derived" 警告且不生效（真机复现：异步加载子节点后展开的新子节点
    // 列表不会真正更新，entities 索引静默停留在加载前的旧值）。传非函数
    // 值才会落进 `track(value)` 重载，得到可写的 `Tracked<V>`。
    const entities = track<KeyEntities>(buildKeyEntities(treeData.value, keyMaps));
    // 外部 treeData 变化（MaybeTracked）时重建索引；loadData 场景仍通过下方手动赋值刷新。
    let treeDataSeen = false;
    effect(() => {
        const data = treeData.value;
        if (!treeDataSeen) { treeDataSeen = true; return; }
        untrack(() => { entities.value = buildKeyEntities(data, keyMaps); });
    });

    const isValueControlled = valueProp !== undefined;
    const isExpandControlled = expandedKeysProp !== undefined;

    function computeInitialExpanded(ents: KeyEntities): Set<string> {
        if (isExpandControlled) return calcExpandedKeys(untrack(() => expandedKeys.value)!, ents, autoExpandParent);
        if (defaultExpandAll) return calcAllExpandedKeys(ents);
        if (defaultExpandedKeys) return calcExpandedKeys(defaultExpandedKeys, ents, autoExpandParent);
        return new Set<string>();
    }

    const initialEntities = buildKeyEntities(treeData.value, keyMaps);
    const initialCheckedSource = multiple ? (isValueControlled ? value.value : defaultValue) : undefined;
    const initialCascade = initialCheckedSource !== undefined
        ? calcCheckedKeys(toKeyArray(initialCheckedSource), initialEntities)
        : { checkedKeys: new Set<string>(), halfCheckedKeys: new Set<string>() };
    const initialIndependent = multiple && checkRelation === 'unRelated' && initialCheckedSource !== undefined
        ? new Set(toKeyArray(initialCheckedSource).filter((k) => initialEntities[k]))
        : new Set<string>();
    const initialSingleSelected = !multiple
        ? ((isValueControlled ? value.value : defaultValue) as string | undefined) ?? null
        : null;

    const state = track<TreeSelectState>({
        expandedKeys: computeInitialExpanded(initialEntities),
        checkedKeys: checkRelation === 'unRelated' ? new Set<string>() : initialCascade.checkedKeys,
        halfCheckedKeys: checkRelation === 'unRelated' ? new Set<string>() : initialCascade.halfCheckedKeys,
        independentCheckedKeys: initialIndependent,
        selectedKey: initialSingleSelected,
        searchInput: '',
        loadedKeys: new Set<string>(),
        loadingKeys: new Set<string>(),
    });
    const triggerSearchEnabled = !!filterTreeNode && searchPosition === 'trigger';
    const isOpen = track<boolean>(defaultOpen || (triggerSearchEnabled && searchAutoFocus && !disabled.value));
    const rootNode = track<HTMLElement | null>(null);
    const listNode = track<HTMLElement | null>(null);
    let searchInputNode: HTMLInputElement | null = null;

    // 浮层挂载后再聚焦；关闭或禁用时取消尚未执行的聚焦。
    effect(() => {
        if (!filterTreeNode || disabled.value || !isOpen.value) return;
        if (!triggerSearchEnabled && !searchAutoFocus) return;
        const timer = setTimeout(() => {
            untrack(() => {
                if (!isOpen.value || disabled.value) return;
                const input = triggerSearchEnabled ? rootNode.value?.querySelector('input') : searchInputNode;
                input?.focus(preventScroll !== undefined ? { preventScroll } : undefined);
            });
        }, 0);
        return () => clearTimeout(timer);
    });
    // 键盘导航虚拟焦点（对齐 Select 已验证的 aria-activedescendant 模式）：
    // DOM 焦点留在 trigger 上，activeIndex 指向 flatNodes（已按展开状态摊平
    // 的可见节点数组）里第几项。
    const activeIndex = track<number>(-1);
    const componentId = Math.random().toString(36).slice(2);

    function nodeDomId(index: number): string {
        return `lotus-tree-select-node-${componentId}-${index}`;
    }

    const foundation = new TreeSelectFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<TreeSelectState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });

    // 受控 value 同步：外部传入新值时，重新算三态（multiple related）/独立
    // 集合（multiple unRelated）/直接替换（单选）。
    effect(() => {
        if (!isValueControlled) return;
        const current = untrack(() => state.value);
        const ents = untrack(() => entities.value);
        if (multiple) {
            const keys = toKeyArray(value.value);
            if (checkRelation === 'unRelated') {
                const next = new Set(keys.filter((k) => ents[k]));
                const same = current.independentCheckedKeys.size === next.size && [...next].every((k) => current.independentCheckedKeys.has(k));
                if (same) return;
                untrack(() => { state.value = { ...current, independentCheckedKeys: next }; });
                return;
            }
            const result = calcCheckedKeys(keys, ents);
            const same = current.checkedKeys.size === result.checkedKeys.size
                && [...result.checkedKeys].every((k) => current.checkedKeys.has(k));
            if (same) return;
            untrack(() => { state.value = { ...current, checkedKeys: result.checkedKeys, halfCheckedKeys: result.halfCheckedKeys }; });
        } else {
            const next = (value.value as string | undefined) ?? null;
            if (current.selectedKey === next) return;
            untrack(() => { state.value = { ...current, selectedKey: next }; });
        }
    });

    // 受控 expandedKeys 同步。
    effect(() => {
        if (!isExpandControlled) return;
        const ents = untrack(() => entities.value);
        const next = calcExpandedKeys(expandedKeys.value!, ents, autoExpandParent);
        const current = untrack(() => state.value);
        const same = current.expandedKeys.size === next.size && [...next].every((k) => current.expandedKeys.has(k));
        if (same) return;
        untrack(() => { state.value = { ...current, expandedKeys: next }; });
    });

    function filterLabelOf(node: TreeNodeData): string {
        const field = treeNodeFilterProp === 'label' ? keyMaps?.label ?? 'label' : treeNodeFilterProp;
        return String(node[field] ?? '');
    }

    // 直接读 state.searchInput/state.expandedKeys 建立响应式依赖（不经过
    // foundation 方法，参照 Cascader 踩坑 #74）。
    const searchResult = track(() =>
        filterTreeNode && state.value.searchInput ? computeSearchResult(state.value.searchInput, entities.value, filterTreeNode, filterLabelOf, keyMaps) : null,
    );

    const flatNodes = track<FlatTreeNode[]>(() =>
        flattenTreeData(
            treeData.value,
            state.value.expandedKeys,
            showFilteredOnly && searchResult.value ? searchResult.value.filteredShownKeys : null,
            keyMaps,
        ).map(node => ({
            ...node,
            isLeaf: getNodeIsLeaf(node.data, keyMaps) ?? (!node.hasChildren && (!loadData || state.value.loadedKeys.has(node.key))),
        })),
    );

    function firstEnabledNodeIndex(): number {
        return untrack(() => flatNodes.value).findIndex((n) => !n.disabled);
    }

    function nextEnabledNodeIndex(from: number, step: 1 | -1): number {
        const nodes = untrack(() => flatNodes.value);
        if (nodes.length === 0) return -1;
        let i = from;
        for (let count = 0; count < nodes.length; count++) {
            i = (i + step + nodes.length) % nodes.length;
            if (!nodes[i]?.disabled) return i;
        }
        return -1;
    }

    const virtualScrollTop = track<number>(0);

    function handleVirtualScroll(event: Event) {
        const scrollTop = (event.target as HTMLElement).scrollTop;
        untrack(() => { virtualScrollTop.value = scrollTop; });
    }

    const virtualRange = track(() => {
        if (!virtualize) return null;
        return calcVirtualRange({
            itemCount: flatNodes.value.length,
            itemHeight: virtualize.itemSize,
            containerHeight: virtualize.height ?? 280,
            scrollTop: virtualScrollTop.value,
        });
    });

    const virtualVisibleNodes = track<Array<{ node: FlatTreeNode; index: number }>>(() => {
        if (!virtualRange.value) return [];
        const result: Array<{ node: FlatTreeNode; index: number }> = [];
        const nodes = flatNodes.value;
        for (let i = virtualRange.value.startIndex; i <= virtualRange.value.endIndex; i++) {
            const node = nodes[i];
            if (node) result.push({ node, index: i });
        }
        return result;
    });

    function checkedKeysFor(): Set<string> {
        return checkRelation === 'unRelated' ? untrack(() => state.value).independentCheckedKeys : untrack(() => state.value).checkedKeys;
    }

    function notifyCheckedChange(keys: Set<string>) {
        // 受控模式不会把点击结果写入内部 state，通知必须使用本次计算出的新集合。
        const next = checkRelation === 'unRelated' ? [...keys] : normalizeCheckedKeysToValue(keys, untrack(() => entities.value), { autoMergeValue, leafOnly, keyMaps });
        onChange?.(next);
    }

    function handleToggleExpand(key: string, node: TreeNodeData, hasChildren: boolean) {
        const currentState = untrack(() => state.value);
        // 所有展开入口共享加载保护；空结果只在未显式声明非叶子时转为叶子。
        if (currentState.loadingKeys.has(key) || getNodeIsLeaf(node, keyMaps) === true) return;
        if (!hasChildren && (!loadData || (currentState.loadedKeys.has(key) && getNodeIsLeaf(node, keyMaps) !== false))) return;
        const wasExpanded = currentState.expandedKeys.has(key);

        if (!wasExpanded && loadData && !hasChildren && !currentState.loadedKeys.has(key)) {
            foundation.handleLoadStart(key);
            loadData(node)
                .then((children) => {
                    (node as any)[keyMaps?.children ?? 'children'] = children;
                    entities.value = buildKeyEntities(treeData.value, keyMaps);
                    foundation.handleLoadEnd(key, true);
                    const next = isExpandControlled ? new Set([...untrack(() => state.value).expandedKeys, key]) : foundation.handleExpand(key);
                    onLoad?.([...untrack(() => state.value).loadedKeys], node);
                    onExpand?.([...next], { expanded: true, node });
                })
                .catch((error: unknown) => {
                    foundation.handleLoadEnd(key, false);
                    onLoadError?.(node, error);
                });
            return;
        }

        if (isExpandControlled) {
            const next = wasExpanded
                ? new Set([...currentState.expandedKeys].filter((k) => k !== key))
                : new Set([...currentState.expandedKeys, key]);
            onExpand?.([...next], { expanded: !wasExpanded, node });
            return;
        }
        const next = foundation.handleExpand(key);
        onExpand?.([...next], { expanded: !wasExpanded, node });
    }

    function disabledKeysFor(): Set<string> | undefined {
        if (!disableStrictly) return undefined;
        const ents = untrack(() => entities.value);
        return new Set(Object.keys(ents).filter((k) => ents[k] && getNodeDisabled(ents[k]!.data, keyMaps)));
    }

    function handleSelectNode(key: string, node: TreeNodeData) {
        if (disabled.value || getNodeDisabled(node, keyMaps)) return;
        if (multiple) {
            const next = foundation.handleCheck(key, untrack(() => entities.value), checkRelation, isValueControlled, disabledKeysFor());
            notifyCheckedChange(next.checkedKeys);
            if (triggerSearchEnabled) clearTriggerSearch();
            return;
        }
        const next = foundation.handleSelect(key, isValueControlled);
        onSelect?.(next, next !== null, node);
        onChange?.(next ?? undefined);
        if (next !== null && clickToHide) setOpen(false);
    }

    function clearTriggerSearch() {
        if (!triggerSearchEnabled || !untrack(() => state.value).searchInput) return;
        foundation.handleSearch('', untrack(() => entities.value), filterTreeNode, filterLabelOf, keyMaps);
        activeIndex.value = -1;
    }

    function setOpen(next: boolean) {
        if (!next) clearTriggerSearch();
        if (untrack(() => isOpen.value) === next) return;
        isOpen.value = next;
        onDropdownVisibleChange?.(next);
    }

    function handleSearchInput(event: Event) {
        if (disabled.value) return;
        const input = (event.target as HTMLInputElement).value;
        if (triggerSearchEnabled) {
            setOpen(true);
            activeIndex.value = -1;
        }
        foundation.handleSearch(input, untrack(() => entities.value), filterTreeNode, filterLabelOf, keyMaps);
        onSearch?.(input);
    }

    function handleTriggerClick(event: MouseEvent) {
        if (disabled.value) return;
        if (triggerSearchEnabled && (event.target instanceof HTMLInputElement || untrack(() => state.value).searchInput)) {
            setOpen(true);
            return;
        }
        setOpen(!untrack(() => isOpen.value));
    }

    function scrollActiveNodeIntoView() {
        const list = untrack(() => listNode.value);
        if (!list) return;
        const el = list.querySelector(`#${nodeDomId(untrack(() => activeIndex.value))}`);
        el?.scrollIntoView({ block: 'nearest' });
    }

    /** 键盘无障碍：DOM 焦点留在 trigger 上，ArrowDown/ArrowUp 打开面板并在
     * flatNodes（已按展开状态摊平的可见节点）间移动虚拟高亮，ArrowRight/
     * ArrowLeft 展开/收起当前高亮节点，Enter 选中/勾选，Escape 关闭——
     * TreeSelect 用 Popover trigger="custom" 完全接管开关状态，Popover
     * 内建的 closeOnEsc 只在非受控模式下生效（`!isControlled` 短路判断），
     * 这里必须自己实现 Esc 处理（同 Select/Cascader）。 */
    function handleTriggerKeyDown(event: KeyboardEvent) {
        if (disabled.value || event.isComposing || event.keyCode === 229) return;
        if (triggerSearchEnabled && event.target instanceof HTMLInputElement && (event.key === 'ArrowLeft' || event.key === 'ArrowRight' || event.key === ' ')) return;
        const open = untrack(() => isOpen.value);
        switch (event.key) {
            case 'ArrowDown':
            case 'ArrowUp': {
                event.preventDefault();
                if (!open) {
                    isOpen.value = true;
                    onDropdownVisibleChange?.(true);
                    activeIndex.value = firstEnabledNodeIndex();
                    scrollActiveNodeIntoView();
                    return;
                }
                const current = untrack(() => activeIndex.value);
                activeIndex.value = nextEnabledNodeIndex(current, event.key === 'ArrowDown' ? 1 : -1);
                scrollActiveNodeIntoView();
                return;
            }
            case 'ArrowRight': {
                if (!open) return;
                const currentActiveIndex = untrack(() => activeIndex.value);
                const node = untrack(() => flatNodes.value)[currentActiveIndex];
                if (!node || node.isLeaf) return;
                event.preventDefault();
                if (!untrack(() => state.value).expandedKeys.has(node.key)) {
                    handleToggleExpand(node.key, node.data, node.hasChildren);
                }
                return;
            }
            case 'ArrowLeft': {
                if (!open) return;
                const currentActiveIndex = untrack(() => activeIndex.value);
                const node = untrack(() => flatNodes.value)[currentActiveIndex];
                if (!node) return;
                event.preventDefault();
                if (!node.isLeaf && untrack(() => state.value).expandedKeys.has(node.key)) {
                    handleToggleExpand(node.key, node.data, node.hasChildren);
                }
                return;
            }
            case 'Enter': {
                if (!open) return;
                event.preventDefault();
                const currentActiveIndex = untrack(() => activeIndex.value);
                const node = untrack(() => flatNodes.value)[currentActiveIndex];
                if (node) handleSelectNode(node.key, node.data);
                return;
            }
            case 'Escape': {
                if (!open) return;
                event.preventDefault();
                setOpen(false);
                return;
            }
            default:
                return;
        }
    }

    // 面板内搜索框：焦点在输入框里，只转发不影响文本编辑的导航键（左右键/空格留给光标与输入）
    function handleSearchKeyDown(event: KeyboardEvent) {
        if (event.key === 'ArrowDown' || event.key === 'ArrowUp' || event.key === 'Enter' || event.key === 'Escape') {
            handleTriggerKeyDown(event);
        }
    }

    function handleClear(event: MouseEvent) {
        event.stopPropagation();
        if (!isValueControlled) {
            untrack(() => {
                state.value = { ...state.value, selectedKey: null, checkedKeys: new Set(), halfCheckedKeys: new Set(), independentCheckedKeys: new Set() };
            });
        }
        onChange?.(multiple ? [] : undefined);
        if (onClear) onClear();
    }

    // 同 Cascader：document 级常驻 mousedown 监听，双 contains 判断处理 Portal 场景。
    effect(() => {
        const handleDocumentMouseDown = (event: MouseEvent) => {
            if (!untrack(() => isOpen.value)) return;
            if (!(event.target instanceof Node)) return;
            const root = untrack(() => rootNode.value);
            if (root?.contains(event.target)) return;
            const list = untrack(() => listNode.value);
            if (list?.contains(event.target)) return;
            setOpen(false);
        };
        document.addEventListener('mousedown', handleDocumentMouseDown);
        return () => document.removeEventListener('mousedown', handleDocumentMouseDown);
    });

    function selectedLabelOf(node: TreeNodeData) {
        return node[keyMaps?.label ?? treeNodeLabelProp];
    }

    const singleSelectedLabel = track<any>(() => {
        if (multiple || !state.value.selectedKey) return undefined;
        const entity = entities.value[state.value.selectedKey];
        return entity ? selectedLabelOf(entity.data) : undefined;
    });

    const selectedNodesData = track<TreeNodeData[]>(() => {
        if (!multiple) return [];
        const keys = checkRelation === 'unRelated' ? state.value.independentCheckedKeys : state.value.checkedKeys;
        const value = checkRelation === 'unRelated' ? [...keys] : normalizeCheckedKeysToValue(keys, entities.value, { autoMergeValue, leafOnly, keyMaps });
        return value.map((k) => entities.value[k]?.data).filter((d): d is TreeNodeData => !!d);
    });

    const tagFold = track(() => foldTags(selectedNodesData.value, maxTagCount));

    function removeTagValue(node: TreeNodeData) {
        const next = foundation.handleCheck(getNodeKey(node, keyMaps), untrack(() => entities.value), checkRelation, isValueControlled, disabledKeysFor());
        notifyCheckedChange(next.checkedKeys);
    }

    function handleRemoveTag(node: TreeNodeData, event: MouseEvent) {
        event.stopPropagation();
        removeTagValue(node);
    }

    const allowClear = track<boolean>(() => {
        if (disabled.value || !showClear) return false;
        return multiple ? selectedNodesData.value.length > 0 : !!state.value.selectedKey;
    });

    const triggerSearchProps = {
        get value() { return state.value.searchInput; },
        placeholder: searchPlaceholder,
        onChange: handleSearchInput,
    };

    const classes = track<string>(() =>
        [
            'lotus-tree-select',
            `lotus-tree-select-size-${size.value}`,
            `lotus-tree-select-status-${validateStatus.value}`,
            borderless ? 'lotus-tree-select-borderless' : '',
            disabled.value ? 'lotus-tree-select-disabled' : '',
            isOpen.value ? 'lotus-tree-select-open' : '',
            multiple ? 'lotus-tree-select-multiple' : '',
            className ?? '',
        ].filter(Boolean).join(' '),
    );

    <>
        <div class={classes.value} style={style} ref={(node: HTMLElement) => { rootNode.value = node; }}>
            <Popover
                trigger="custom"
                visible={isOpen}
                position={position}
                spacing={dropdownMargin ?? 4}
                closeOnEsc={true}
                getPopupContainer={getPopupContainer}
                zIndex={zIndex}
                stopPropagation={stopPropagation}
                autoAdjustOverflow={autoAdjustOverflow}
                content={
                    <div class="lotus-tree-select-panel" ref={(node: HTMLElement) => { listNode.value = node; }}>
                        @if (outerTopSlot) {
                            <div class="lotus-tree-select-outer-slot">{outerTopSlot}</div>
                        }
                        {filterTreeNode && searchPosition === 'dropdown' ? (
                            searchRender === false ? undefined : typeof searchRender === 'function' ? (
                                searchRender({
                                    value: state.value.searchInput,
                                    placeholder: searchPlaceholder,
                                    onChange: handleSearchInput,
                                })
                            ) : (
                                <div class="lotus-tree-select-search-box">
                                    <IconSearch />
                                    <input
                                        class="lotus-tree-select-search-input"
                                        type="text"
                                        value={state.value.searchInput}
                                        placeholder={searchPlaceholder}
                                        onInput={handleSearchInput}
                                        onKeyDown={handleSearchKeyDown}
                                        ref={(node: HTMLInputElement) => { searchInputNode = node; }}
                                    />
                                    {showSearchClear && state.value.searchInput ? (
                                        <button
                                            type="button"
                                            class="lotus-tree-select-search-clear"
                                            aria-label={locale.value.Select.clear}
                                            onClick={() => {
                                                foundation.handleSearch('', untrack(() => entities.value), filterTreeNode, filterLabelOf, keyMaps);
                                                onSearch?.('');
                                                if (searchInputNode) searchInputNode.focus();
                                            }}
                                        >
                                            <IconClear />
                                        </button>
                                    ) : undefined}
                                </div>
                            )
                        ) : undefined}
                        @if (flatNodes.value.length === 0) {
                            <div class="lotus-tree-select-empty">暂无数据</div>
                        }
                        @if (virtualize) {
                            <div
                                class="lotus-tree-select-tree lotus-tree-select-tree-virtual"
                                role="tree"
                                aria-multiselectable={multiple}
                                style={{ height: `${virtualize.height ?? 280}px` }}
                                onScroll={handleVirtualScroll}
                            >
                                <div style={{ height: `${virtualRange.value?.totalHeight ?? 0}px` }}>
                                    <div style={{ transform: `translateY(${virtualRange.value?.offsetY ?? 0}px)` }}>
                                        @for (const entry of virtualVisibleNodes.value; key entry.node.key) {
                                            <div style={{ height: `${virtualize.itemSize}px` }}>
                                                <TreeSelectNodeItem
                                                    node={track(() => entry.node)}
                                                    multiple={multiple}
                                                    selected={track(() => entry.node.key === state.value.selectedKey)}
                                                    checked={track(() => (checkRelation === 'unRelated' ? state.value.independentCheckedKeys : state.value.checkedKeys).has(entry.node.key))}
                                                    halfChecked={track(() => checkRelation === 'related' && state.value.halfCheckedKeys.has(entry.node.key))}
                                                    expanded={track(() => state.value.expandedKeys.has(entry.node.key))}
                                                    active={track(() => entry.index === activeIndex.value)}
                                                    id={track(() => nodeDomId(entry.index))}
                                                    loading={track(() => state.value.loadingKeys.has(entry.node.key))}
                                                    filtered={track(() => searchResult.value?.filteredKeys.has(entry.node.key) ?? false)}
                                                    searchWord={track(() => state.value.searchInput)}
                                                    disabled={disabled}
                                                    renderLabel={renderLabel}
                                                    renderFullLabel={renderFullLabel}
                                                    expandAction={expandAction}
                                                    expandIcon={expandIcon}
                                                    onToggleExpand={handleToggleExpand}
                                                    onSelectNode={handleSelectNode}
                                                />
                                            </div>
                                        }
                                    </div>
                                </div>
                            </div>
                        } @else {
                            <div class="lotus-tree-select-tree" role="tree" aria-multiselectable={multiple}>
                                @for (const node of flatNodes.value; index i; key node.key) {
                                    <TreeSelectNodeItem
                                        node={track(() => node)}
                                        multiple={multiple}
                                        selected={track(() => node.key === state.value.selectedKey)}
                                        checked={track(() => (checkRelation === 'unRelated' ? state.value.independentCheckedKeys : state.value.checkedKeys).has(node.key))}
                                        halfChecked={track(() => checkRelation === 'related' && state.value.halfCheckedKeys.has(node.key))}
                                        expanded={track(() => state.value.expandedKeys.has(node.key))}
                                        active={track(() => i === activeIndex.value)}
                                        id={track(() => nodeDomId(i))}
                                        loading={track(() => state.value.loadingKeys.has(node.key))}
                                        filtered={track(() => searchResult.value?.filteredKeys.has(node.key) ?? false)}
                                        searchWord={track(() => state.value.searchInput)}
                                        disabled={disabled}
                                        renderLabel={renderLabel}
                                        renderFullLabel={renderFullLabel}
                                        expandAction={expandAction}
                                        expandIcon={expandIcon}
                                        onToggleExpand={handleToggleExpand}
                                        onSelectNode={handleSelectNode}
                                    />
                                }
                            </div>
                        }
                        @if (outerBottomSlot) {
                            <div class="lotus-tree-select-outer-slot">{outerBottomSlot}</div>
                        }
                    </div>
                }
            >
                {triggerRender ? (
                <div onClick={handleTriggerClick} onKeyDown={handleTriggerKeyDown}>
                    {triggerRender({ value: multiple ? foundation.resolveValue(entities.value, checkRelation, { autoMergeValue, leafOnly, keyMaps }) : (state.value.selectedKey ?? undefined), placeholder, open: isOpen.value, disabled: disabled.value })}
                </div>
                ) : (
                <div
                    role="combobox"
                    aria-expanded={isOpen.value}
                    aria-haspopup="tree"
                    aria-label={ariaLabel}
                    aria-disabled={disabled.value}
                    aria-activedescendant={isOpen.value && activeIndex.value >= 0 ? nodeDomId(activeIndex.value) : undefined}
                    tabIndex={disabled.value || (triggerSearchEnabled && (multiple || searchRender !== false)) ? -1 : 0}
                    class="lotus-tree-select-trigger"
                    onClick={handleTriggerClick}
                    onKeyDown={handleTriggerKeyDown}
                    onFocus={(event: FocusEvent) => onFocus?.(event)}
                    onBlur={(event: FocusEvent) => onBlur?.(event)}
                >
                    {(prefix || insetLabel) ? (
                        <span class="lotus-tree-select-prefix">{prefix ?? insetLabel}</span>
                    ) : undefined}
                    @if (multiple) {
                        <div class="lotus-tree-select-tags">
                            @if (selectedNodesData.value.length === 0 && !triggerSearchEnabled) {
                                <span class="lotus-tree-select-placeholder">{placeholder}</span>
                            } @else {
                                <>
                                    @for (const node of tagFold.value.visible; index tagIndex; key node.key) {
                                        <span class="lotus-tree-select-tag-slot">
                                            {renderSelectedItem ? renderSelectedItem(node, { index: tagIndex, onClose: () => removeTagValue(node) }) : (
                                                <span class="lotus-tree-select-tag">
                                                    <span class="lotus-tree-select-tag-label">{selectedLabelOf(node)}</span>
                                                    <span class="lotus-tree-select-tag-remove" onClick={(event: MouseEvent) => handleRemoveTag(node, event)}>
                                                        <IconClear />
                                                    </span>
                                                </span>
                                            )}
                                        </span>
                                    }
                                    {tagFold.value.restCount > 0 ? (
                                        showRestTagsPopover ? (
                                            <Popover
                                                trigger="hover"
                                                {...(restTagsPopoverProps ?? {})}
                                                content={
                                                    <div class="lotus-tree-select-rest-popover">
                                                        @for (const node of tagFold.value.rest; key node.key) {
                                                            <span class="lotus-tree-select-tag">{selectedLabelOf(node)}</span>
                                                        }
                                                    </div>
                                                }
                                            >
                                                <span class="lotus-tree-select-tag lotus-tree-select-tag-rest">{`+${tagFold.value.restCount}`}</span>
                                            </Popover>
                                        ) : (
                                            <span class="lotus-tree-select-tag lotus-tree-select-tag-rest">{`+${tagFold.value.restCount}`}</span>
                                        )
                                    ) : undefined}
                                </>
                            }
                            @if (triggerSearchEnabled) {
                                <input
                                    class="lotus-tree-select-trigger-search-input"
                                    type="text"
                                    aria-label={locale.value.Tree.searchPlaceholder}
                                    aria-autocomplete="list"
                                    aria-activedescendant={isOpen.value && activeIndex.value >= 0 ? nodeDomId(activeIndex.value) : undefined}
                                    value={state.value.searchInput}
                                    placeholder={isOpen.value ? searchPlaceholder ?? placeholder : singleSelectedLabel.value ?? searchPlaceholder ?? placeholder}
                                    disabled={disabled.value}
                                    onInput={handleSearchInput}
                                    onKeyDown={(event: KeyboardEvent) => {
                                        if (event.key === 'ArrowDown' || event.key === 'ArrowUp' || event.key === 'Enter' || event.key === 'Escape') event.stopPropagation();
                                        handleSearchKeyDown(event);
                                    }}
                                />
                            }
                        </div>
                    } @else if (triggerSearchEnabled && searchRender !== false) {
                        @if (typeof searchRender === 'function') {
                            <TreeSelectSearchContent render={searchRender} inputProps={triggerSearchProps} />
                        } @else {
                            <input
                                    class="lotus-tree-select-trigger-search-input"
                                    type="text"
                                    aria-label={locale.value.Tree.searchPlaceholder}
                                    aria-autocomplete="list"
                                    aria-activedescendant={isOpen.value && activeIndex.value >= 0 ? nodeDomId(activeIndex.value) : undefined}
                                    value={state.value.searchInput}
                                    placeholder={isOpen.value ? searchPlaceholder ?? placeholder : singleSelectedLabel.value ?? searchPlaceholder ?? placeholder}
                                    disabled={disabled.value}
                                    onInput={handleSearchInput}
                                    onKeyDown={(event: KeyboardEvent) => {
                                        if (event.key === 'ArrowDown' || event.key === 'ArrowUp' || event.key === 'Enter' || event.key === 'Escape') event.stopPropagation();
                                        handleSearchKeyDown(event);
                                    }}
                                />
                        }
                    } @else {
                        @if (singleSelectedLabel.value !== undefined) {
                            <span class="lotus-tree-select-value">{singleSelectedLabel.value}</span>
                        } @else {
                            <span class="lotus-tree-select-placeholder">{placeholder}</span>
                        }
                    }
                    @if (allowClear.value) {
                        <span class="lotus-tree-select-clear" aria-label={locale.value.Select.clear} onClick={handleClear}>
                            {clearIcon ?? <IconClear />}
                        </span>
                    }
                    {suffix ? (
                        <span class="lotus-tree-select-suffix">{suffix}</span>
                    ) : undefined}
                    <span class="lotus-tree-select-arrow">
                        <IconChevronDown />
                    </span>
                </div>
                )}
            </Popover>
        </div>

        <style>
            .lotus-tree-select {
                display: inline-block;
                width: 100%;
            }

            .lotus-tree-select-trigger {
                display: flex;
                align-items: center;
                width: 100%;
                box-sizing: border-box;
                gap: 6px;
                padding: 0 var(--lotus-spacing-tight);
                background: var(--lotus-color-bg-1);
                border: var(--lotus-border-width-control) solid var(--lotus-color-border);
                border-radius: var(--lotus-border-radius-small);
                cursor: pointer;
                transition: border-color 0.2s ease;
            }

            .lotus-tree-select-open .lotus-tree-select-trigger,
            .lotus-tree-select-trigger:hover {
                border-color: var(--lotus-color-primary);
            }

            .lotus-tree-select-borderless .lotus-tree-select-trigger {
                border-color: transparent;
                background: transparent;
            }

            .lotus-tree-select-disabled .lotus-tree-select-trigger {
                background: var(--lotus-color-disabled-bg);
                cursor: not-allowed;
                border-color: var(--lotus-color-border);
            }

            .lotus-tree-select-status-warning .lotus-tree-select-trigger { border-color: var(--lotus-color-warning); }
            .lotus-tree-select-status-error .lotus-tree-select-trigger { border-color: var(--lotus-color-danger); }

            .lotus-tree-select-size-large .lotus-tree-select-trigger { height: var(--lotus-height-control-large); font-size: var(--lotus-font-body-size); }
            .lotus-tree-select-size-default .lotus-tree-select-trigger { height: var(--lotus-height-control-default); font-size: var(--lotus-font-body-size); }
            .lotus-tree-select-size-small .lotus-tree-select-trigger { height: var(--lotus-height-control-small); font-size: var(--lotus-font-label-size); }

            .lotus-tree-select-multiple .lotus-tree-select-trigger {
                height: auto;
                min-height: var(--lotus-height-control-default);
                padding: 4px var(--lotus-spacing-tight);
            }

            .lotus-tree-select-trigger-search-input {
                flex: 1;
                width: 100%;
                min-width: var(--lotus-height-control-default);
                padding: 0;
                border: 0;
                outline: none;
                background: transparent;
                color: var(--lotus-color-text-0);
                font: inherit;
            }

            .lotus-tree-select-trigger-search-input::placeholder { color: var(--lotus-color-text-3); }
            .lotus-tree-select-trigger:focus-within { border-color: var(--lotus-color-primary); }
            .lotus-tree-select-tags .lotus-tree-select-trigger-search-input { width: 0; }
            .lotus-tree-select-trigger-search-input:disabled { cursor: not-allowed; color: var(--lotus-color-disabled-text); }

            .lotus-tree-select-value,
            .lotus-tree-select-placeholder {
                flex: 1;
                min-width: 0;
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
                color: var(--lotus-color-text-0);
            }

            .lotus-tree-select-placeholder { color: var(--lotus-color-text-3); }

            .lotus-tree-select-disabled .lotus-tree-select-value,
            .lotus-tree-select-disabled .lotus-tree-select-placeholder {
                color: var(--lotus-color-disabled-text);
            }

            .lotus-tree-select-arrow {
                display: inline-flex;
                align-items: center;
                color: var(--lotus-color-text-2);
                flex-shrink: 0;
                font-size: 12px;
                transition: transform 0.2s ease;
            }

            .lotus-tree-select-open .lotus-tree-select-arrow { transform: rotate(180deg); }

            .lotus-tree-select-clear {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                color: var(--lotus-color-text-2);
                cursor: pointer;
                flex-shrink: 0;
            }

            .lotus-tree-select-clear:hover { color: var(--lotus-color-text-0); }

            .lotus-tree-select-tags {
                display: flex;
                flex: 1;
                flex-wrap: wrap;
                gap: 4px;
                min-width: 0;
            }

            .lotus-tree-select-tag-slot {
                display: contents;
            }

            .lotus-tree-select-tag {
                display: inline-flex;
                align-items: center;
                gap: 4px;
                padding: 2px 6px;
                background: var(--lotus-color-fill-0);
                border-radius: var(--lotus-border-radius-small);
                font-size: var(--lotus-font-label-size);
                color: var(--lotus-color-text-0);
            }

            .lotus-tree-select-tag-rest {
                color: var(--lotus-color-text-2);
            }

            .lotus-tree-select-tag-remove {
                display: inline-flex;
                align-items: center;
                color: var(--lotus-color-text-2);
                cursor: pointer;
                font-size: 10px;
            }

            .lotus-tree-select-tag-remove:hover { color: var(--lotus-color-text-0); }

            .lotus-tree-select-panel {
                display: flex;
                flex-direction: column;
                min-width: 240px;
                max-width: 360px;
            }

            .lotus-tree-select-search-box {
                display: flex;
                align-items: center;
                gap: 6px;
                padding: 6px 8px;
                border-bottom: 1px solid var(--lotus-color-border);
                color: var(--lotus-color-text-2);
            }

            .lotus-tree-select-search-input {
                flex: 1;
                border: none;
                outline: none;
                background: transparent;
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-0);
            }

            .lotus-tree-select-search-clear {
                border: 0;
                padding: 0;
                background: transparent;
                font: inherit;
                display: inline-flex;
                align-items: center;
                cursor: pointer;
                color: var(--lotus-color-text-2);
                flex-shrink: 0;
            }

            .lotus-tree-select-search-clear:hover { color: var(--lotus-color-text-0); }

            .lotus-tree-select-outer-slot {
                padding: 6px 8px;
            }

            .lotus-tree-select-prefix,
            .lotus-tree-select-suffix {
                display: inline-flex;
                align-items: center;
                color: var(--lotus-color-text-2);
                flex-shrink: 0;
            }

            .lotus-tree-select-rest-popover {
                display: flex;
                flex-wrap: wrap;
                gap: 4px;
                max-width: 240px;
                padding: 4px;
            }

            .lotus-tree-select-tree :global(.lotus-tree-select-switcher-icon) {
                display: flex;
                align-items: center;
                justify-content: center;
            }

            .lotus-tree-select-tree {
                max-height: 300px;
                overflow-y: auto;
                padding: 4px;
            }

            .lotus-tree-select-tree-virtual {
                max-height: none;
            }

            .lotus-tree-select-empty {
                padding: var(--lotus-spacing-base);
                text-align: center;
                color: var(--lotus-color-text-2);
            }
        </style>
    </>
}
