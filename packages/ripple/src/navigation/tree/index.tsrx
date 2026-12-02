import { track, effect, untrack, type Tracked } from 'ripple';
import {
    TreeFoundation,
    createInitialTreeState,
    buildKeyEntities,
    flattenTreeData,
    getNodeDisabled,
    getNodeIsLeaf,
    getNodeLabel,
    getNodeKey,
    getNodeChildren,
    calcExpandedKeys,
    calcAllExpandedKeys,
    calcCheckedKeys,
    normalizeCheckedKeysToValue,
    computeSearchResult,
    calcDropRelativePosition,
    type TreeState,
    type TreeNodeData,
    type FilterTreeNode,
    type KeyEntities,
    type FlatTreeNode,
    getTreeKeyboardAction,
    type TreeCheckRelation,
    type KeyMapProps,
} from '@lotus/foundation/navigation/tree';
import { calcVirtualRange } from '@lotus/foundation/base/virtual-list';
import { Checkbox } from '../../input/checkbox/index.tsrx';
import { IconChevronRight, IconLoading, IconSearch, IconClose, IconFile, IconFolder, IconFolderOpen } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { TreeNodeData, FilterTreeNode, TreeCheckRelation };

export type TreeExpandAction = 'click' | 'doubleClick' | false;

export interface TreeExpandIconProps {
    class: string;
    expanded: boolean;
    onClick: (event: MouseEvent) => void;
}

export interface TreeVirtualize {
    height?: number;
    itemSize: number;
}

/** 每行挂载时传入的稳定对象；动态字段需在 JSX 或 track 派生中读取。 */
export interface TreeRenderFullLabelProps {
    level: number;
    className: string;
    style?: Record<string, any>;
    onExpand: (e: MouseEvent) => void;
    onClick: (e: MouseEvent) => void;
    onDoubleClick: (e: MouseEvent) => void;
    onContextMenu: (e: MouseEvent) => void;
    onCheck?: (e: MouseEvent | KeyboardEvent) => void;
    /** 可直接渲染的完整展开控件，包含加载/叶占位与点击接线。 */
    expandIcon: any;
    checkStatus: { checked: boolean; halfChecked: boolean };
    expandStatus: { expanded: boolean; loading: boolean };
    /** 节点自身是否命中搜索，不含为展示结果而保留的祖先/后代。 */
    filtered: boolean;
    searchWord: string;
    data: TreeNodeData;
}

export interface TreeSearchRenderProps {
    class: string;
    placeholder: string;
    showClear: boolean;
    value: string;
    onChange: (value: string) => void;
}

export interface TreeDragEventInfo {
    event: DragEvent;
    node: TreeNodeData;
    dragNode?: TreeNodeData | null;
    dragNodesKeys?: string[];
    dropPosition?: number;
    dropToGap?: boolean;
}

export interface TreeProps {
    treeData: MaybeTracked<TreeNodeData[]>;
    /** 自定义字段名映射，适配字段名不是 key/label/value/children/disabled/isLeaf
     * 的数据源（对齐 Semi Tree `keyMaps`）。 */
    keyMaps?: KeyMapProps;
    multiple?: boolean;
    checkRelation?: TreeCheckRelation;
    leafOnly?: boolean;
    autoMergeValue?: boolean;
    value?: MaybeTracked<string | string[]>;
    defaultValue?: string | string[];
    /** `onChangeWithObject` 为 true 时，回调传节点数据（对象/对象数组）而非 key。 */
    onChange?: (value: string | string[] | TreeNodeData | TreeNodeData[] | undefined) => void;
    onChangeWithObject?: boolean;
    onSelect?: (selectedKey: string, selected: boolean, node: TreeNodeData) => void;
    expandedKeys?: MaybeTracked<string[]>;
    defaultExpandedKeys?: string[];
    defaultExpandAll?: boolean;
    autoExpandParent?: boolean;
    onExpand?: (expandedKeys: string[], info: { expanded: boolean; node: TreeNodeData }) => void;
    disabled?: MaybeTracked<boolean>;
    disableStrictly?: boolean;
    filterTreeNode?: FilterTreeNode;
    treeNodeFilterProp?: string;
    showFilteredOnly?: boolean;
    searchPlaceholder?: string;
    searchRender?: ((props: TreeSearchRenderProps) => any) | false;
    onSearch?: (input: string, filteredExpandedKeys: string[]) => void;
    loadData?: (node: TreeNodeData) => Promise<TreeNodeData[]>;
    loadedKeys?: MaybeTracked<string[]>;
    onLoad?: (loadedKeys: string[], node: TreeNodeData) => void;
    renderLabel?: (label: any, node: TreeNodeData) => any;
    renderFullLabel?: (props: TreeRenderFullLabelProps) => any;
    icon?: any | ((node: TreeNodeData) => any);
    expandIcon?: any;
    expandAction?: TreeExpandAction;
    directory?: boolean;
    showLine?: boolean;
    blockNode?: boolean;
    virtualize?: TreeVirtualize;
    emptyContent?: any;
    onDoubleClick?: (event: MouseEvent, node: TreeNodeData) => void;
    onContextMenu?: (event: MouseEvent, node: TreeNodeData) => void;
    draggable?: boolean;
    autoExpandWhenDragEnter?: boolean;
    hideDraggingNode?: boolean;
    onDragStart?: (info: TreeDragEventInfo) => void;
    onDragEnter?: (info: TreeDragEventInfo) => void;
    onDragOver?: (info: TreeDragEventInfo) => void;
    onDragLeave?: (info: TreeDragEventInfo) => void;
    onDrop?: (info: TreeDragEventInfo) => void;
    onDragEnd?: (info: TreeDragEventInfo) => void;
    style?: Record<string, any>;
    class?: string;
    'aria-label'?: string;
}

function toKeyArray(value: string | string[] | undefined): string[] {
    if (value === undefined) return [];
    return Array.isArray(value) ? value : [value];
}

interface TreeNodeItemProps {
    node: MaybeTracked<FlatTreeNode>;
    multiple: boolean;
    /** `selected`/`checked`/`halfChecked`/`expanded`/`loading`/`isDragging`/
     * `dragOver`/`dropPosition` 必须传 `Tracked<T>` 容器本身而非解出的
     * `.value`——TreeNodeItem 是 `@for` 循环渲染的长期存活实例（带 key，
     * 不会因兄弟节点变化而重新挂载），这些字段依赖父组件 `state` 后续持续
     * 变化，若传普通类型已挂载实例不会响应更新（同
     * `feedback_ripple_tracked_prop_must_pass_container` 记录的 TreeSelect
     * 案例）。 */
    selected: Tracked<boolean>;
    checked: Tracked<boolean>;
    halfChecked: Tracked<boolean>;
    expanded: Tracked<boolean>;
    loading: Tracked<boolean>;
    filtered: Tracked<boolean>;
    searchWord: Tracked<string>;
    loadData: MaybeTracked<boolean>;
    disabled: MaybeTracked<boolean>;
    disableStrictly: boolean;
    renderLabel?: (label: any, node: TreeNodeData) => any;
    renderFullLabel?: (props: TreeRenderFullLabelProps) => any;
    icon?: any | ((node: TreeNodeData) => any);
    expandIcon?: any;
    expandAction: TreeExpandAction;
    directory: boolean;
    draggable: boolean;
    isDragging: Tracked<boolean>;
    dragOver: Tracked<boolean>;
    dropPosition: Tracked<-1 | 0 | 1 | null>;
    ariaLabel: MaybeTracked<string>;
    /** 是否是 roving tabindex 的唯一 Tab 停靠节点 */
    tabStop: Tracked<boolean>;
    onFocusNode: (key: string) => void;
    onToggleExpand: (key: string, data: TreeNodeData, hasChildren: boolean) => void;
    onSelectNode: (key: string, data: TreeNodeData) => void;
    onDoubleClickNode?: (event: MouseEvent, node: TreeNodeData) => void;
    onContextMenuNode?: (event: MouseEvent, node: TreeNodeData) => void;
    onDragStartNode?: (event: DragEvent, node: TreeNodeData) => void;
    onDragEnterNode?: (event: DragEvent, node: TreeNodeData, rect: DOMRect) => void;
    onDragOverNode?: (event: DragEvent, node: TreeNodeData, rect: DOMRect) => void;
    onDragLeaveNode?: (event: DragEvent, node: TreeNodeData) => void;
    onDropNode?: (event: DragEvent, node: TreeNodeData) => void;
    onDragEndNode?: (event: DragEvent, node: TreeNodeData) => void;
}

function TreeExpandControl({ node, expanded, loading, canLoadData, icon, onExpand }: {
    node: Tracked<FlatTreeNode>;
    expanded: Tracked<boolean>;
    loading: Tracked<boolean>;
    canLoadData: Tracked<boolean>;
    icon?: any;
    onExpand: (event: MouseEvent) => void;
}) {
    return <>
        @if (loading.value) {
            <span class="lotus-tree-switcher" onClick={(event: MouseEvent) => event.stopPropagation()}>
                <span class="lotus-tree-switcher-loading"><IconLoading /></span>
            </span>
        } @else if (!node.value.isLeaf || canLoadData.value) {
            <span
                class={['lotus-tree-switcher', !icon && expanded.value ? 'lotus-tree-switcher-expanded' : ''].filter(Boolean).join(' ')}
                onClick={onExpand}
            >
                @if (typeof icon === 'function') {
                    <span style="display:contents">{icon({ class: 'lotus-tree-expand-icon', expanded: expanded.value, onClick: onExpand })}</span>
                } @else if (icon) {
                    <span class="lotus-tree-expand-icon">{icon}</span>
                } @else {
                    <IconChevronRight />
                }
            </span>
        } @else {
            <span class="lotus-tree-switcher lotus-tree-switcher-placeholder" />
        }
    </>;
}

function TreeFullLabelContent({ render, labelProps }: {
    render: (props: TreeRenderFullLabelProps) => any;
    labelProps: TreeRenderFullLabelProps;
}) {
    return render(labelProps);
}

/** 单个树节点行渲染，供虚拟化/非虚拟化两条渲染路径共用（对齐 TreeSelect
 * 已验证的 NodeItem 拆分模式）。directory 模式下无自定义 icon 时自动展示
 * 文件夹/文件图标（对齐 Semi TreeNode.renderIcon 语义）。 */
function TreeNodeItem({
    node: nodeProp,
    multiple,
    selected,
    checked,
    halfChecked,
    expanded,
    loading,
    filtered,
    searchWord,
    loadData,
    disabled,
    disableStrictly,
    renderLabel,
    renderFullLabel,
    icon,
    expandIcon,
    expandAction,
    directory,
    draggable,
    isDragging,
    dragOver,
    dropPosition,
    ariaLabel,
    tabStop,
    onFocusNode,
    onToggleExpand,
    onSelectNode,
    onDoubleClickNode,
    onContextMenuNode,
    onDragStartNode,
    onDragEnterNode,
    onDragOverNode,
    onDragLeaveNode,
    onDropNode,
    onDragEndNode,
}: TreeNodeItemProps) @{
    const node = track(() => resolveProp(nodeProp));
    const label = track(() => resolveProp(ariaLabel));
    const canLoadData = track(() => !!resolveProp(loadData));
    const isDisabled = track<boolean>(() => !!resolveProp(disabled) || !!node.value.disabled);
    const nodeClassName = track<string>(() => [
        'lotus-tree-node',
        !multiple && selected.value ? 'lotus-tree-node-selected' : '',
        node.value.disabled ? 'lotus-tree-node-disabled' : '',
        isDragging.value ? 'lotus-tree-node-dragging' : '',
        dragOver.value && dropPosition.value === 0 ? 'lotus-tree-node-drag-over' : '',
        dragOver.value && dropPosition.value === -1 ? 'lotus-tree-node-drag-over-top' : '',
        dragOver.value && dropPosition.value === 1 ? 'lotus-tree-node-drag-over-bottom' : '',
    ].filter(Boolean).join(' '));

    function handleExpandClick(event: MouseEvent) {
        event.stopPropagation();
        if (loading.value) return;
        onToggleExpand(node.value.key, node.value.data, node.value.hasChildren);
    }

    let lastSelectionClickAt: number | undefined;

    /** doubleClick 首次立即选择，后续点击延长 500ms 静默窗口，不安排尾随调用。 */
    function handleRowClick() {
        if (expandAction === 'doubleClick') {
            const now = performance.now();
            const suppressed = lastSelectionClickAt !== undefined && now - lastSelectionClickAt < 500;
            lastSelectionClickAt = now;
            if (suppressed) return;
        }
        onSelectNode(node.value.key, node.value.data);
        if (expandAction === 'click' && (node.value.hasChildren || canLoadData.value)) {
            onToggleExpand(node.value.key, node.value.data, node.value.hasChildren);
        }
    }

    function handleCheck(event: MouseEvent | KeyboardEvent) {
        if (isDisabled.value) return;
        event.stopPropagation();
        onSelectNode(node.value.key, node.value.data);
    }

    function handleRowDoubleClickExpand() {
        if (!node.value.hasChildren && !canLoadData.value) return;
        onToggleExpand(node.value.key, node.value.data, node.value.hasChildren);
    }

    function handleDoubleClick(event: MouseEvent) {
        onDoubleClickNode?.(event, node.value.data);
        if (expandAction === 'doubleClick') handleRowDoubleClickExpand();
    }

    function handleContextMenu(event: MouseEvent) {
        onContextMenuNode?.(event, node.value.data);
    }

    function handleDragStart(event: DragEvent) {
        if (isDisabled.value) {
            event.preventDefault();
            return;
        }
        onDragStartNode?.(event, node.value.data);
    }

    function handleDragEnter(event: DragEvent) {
        event.preventDefault();
        onDragEnterNode?.(event, node.value.data, (event.currentTarget as HTMLElement).getBoundingClientRect());
    }

    function handleDragOver(event: DragEvent) {
        event.preventDefault();
        onDragOverNode?.(event, node.value.data, (event.currentTarget as HTMLElement).getBoundingClientRect());
    }

    function handleDragLeave(event: DragEvent) {
        onDragLeaveNode?.(event, node.value.data);
    }

    function handleDrop(event: DragEvent) {
        event.preventDefault();
        onDropNode?.(event, node.value.data);
    }

    function handleDragEnd(event: DragEvent) {
        onDragEndNode?.(event, node.value.data);
    }

    function resolveIcon(): any {
        if (node.value.icon) return node.value.icon;
        if (typeof icon === 'function') return icon(node.value.data);
        if (icon) return icon;
        if (directory) {
            if (!node.value.hasChildren && node.value.isLeaf && !canLoadData.value) return <IconFile />;
            return expanded.value ? <IconFolderOpen /> : <IconFolder />;
        }
        return null;
    }

    const resolvedIcon = track<any>(() => resolveIcon());

    // 稳定参数对象在挂载时交给渲染回调；动态字段由 JSX/派生状态按需读取。
    // 不在外层插值中重调回调，否则每次状态变化都会销毁整行 DOM。
    const fullLabelProps: TreeRenderFullLabelProps | undefined = renderFullLabel ? {
        get level() { return node.value.level; },
        get className() { return nodeClassName.value; },
        get style() { return { paddingLeft: `${node.value.level * 20}px` }; },
        onExpand: handleExpandClick,
        onClick: handleRowClick,
        onDoubleClick: handleDoubleClick,
        onContextMenu: handleContextMenu,
        onCheck: multiple ? handleCheck : undefined,
        expandIcon: <TreeExpandControl node={node} expanded={expanded} loading={loading} canLoadData={canLoadData} icon={expandIcon} onExpand={handleExpandClick} />,
        checkStatus: {
            get checked() { return checked.value; },
            get halfChecked() { return halfChecked.value; },
        },
        expandStatus: {
            get expanded() { return expanded.value; },
            get loading() { return loading.value; },
        },
        get filtered() { return filtered.value; },
        get searchWord() { return searchWord.value; },
        get data() { return node.value.data; },
    } : undefined;

    <>
    @if (renderFullLabel) {
        <div
            style={{ display: draggable ? 'block' : 'contents' }}
            draggable={draggable && !isDisabled.value}
            onDragStart={draggable ? handleDragStart : undefined}
            onDragEnter={draggable ? handleDragEnter : undefined}
            onDragOver={draggable ? handleDragOver : undefined}
            onDragLeave={draggable ? handleDragLeave : undefined}
            onDrop={draggable ? handleDrop : undefined}
            onDragEnd={draggable ? handleDragEnd : undefined}
        ><TreeFullLabelContent render={renderFullLabel} labelProps={fullLabelProps!} /></div>
    } @else {
        <div
            role="treeitem"
            data-key={node.value.key}
            tabIndex={tabStop.value ? 0 : -1}
            onFocus={(e: FocusEvent) => { if (e.target === e.currentTarget) onFocusNode(node.value.key); }}
            aria-label={label.value}
            aria-selected={multiple ? checked.value : selected.value}
            aria-disabled={isDisabled.value}
            aria-expanded={node.value.hasChildren || canLoadData.value ? expanded.value : undefined}
            aria-level={node.value.level + 1}
            class={nodeClassName.value}
            style={{ paddingLeft: `${node.value.level * 20}px` }}
            draggable={draggable && !isDisabled.value}
            onDblClick={handleDoubleClick}
            onContextMenu={handleContextMenu}
            onDragStart={draggable ? handleDragStart : undefined}
            onDragEnter={draggable ? handleDragEnter : undefined}
            onDragOver={draggable ? handleDragOver : undefined}
            onDragLeave={draggable ? handleDragLeave : undefined}
            onDrop={draggable ? handleDrop : undefined}
            onDragEnd={draggable ? handleDragEnd : undefined}
        >
            <TreeExpandControl node={node} expanded={expanded} loading={loading} canLoadData={canLoadData} icon={expandIcon} onExpand={handleExpandClick} />

            @if (multiple) {
                <span class="lotus-tree-node-checkbox" onClick={(event: MouseEvent) => event.stopPropagation()}>
                    <Checkbox
                        checked={checked}
                        indeterminate={halfChecked}
                        disabled={isDisabled}
                        onChange={() => onSelectNode(node.value.key, node.value.data)}
                        aria-label={typeof node.value.label === 'string' ? node.value.label : node.value.key}
                    />
                </span>
            }

            <span
                class="lotus-tree-node-content"
                onClick={handleRowClick}
            >
                @if (resolvedIcon.value) {
                    <span class="lotus-tree-node-icon">{resolvedIcon.value}</span>
                }
                <span class="lotus-tree-node-label">{renderLabel ? renderLabel(node.value.label, node.value.data) : node.value.label}</span>
            </span>
        </div>
    }
    </>
}

/**
 * Tree：完整版（展开/收起、单选/多选三态级联含 checkRelation='unRelated'/
 * disableStrictly、搜索过滤、loadData 异步懒加载、拖拽排序、虚拟滚动、
 * directory 文件夹风格）。渲染层用 Foundation 的 flattenTreeData 摊平结果
 * 做单层 @for，不在循环体内做可见性判断（对齐 Breadcrumb 的踩坑 #13
 * 修复范式——可见性过滤在数据生成阶段完成，不是渲染阶段）。
 *
 * 拖拽不直接改 treeData——Foundation 只管拖拽过程的视觉状态（dragging/
 * dragOverNodeKey/dropPosition），真正的数据重排交给消费方在 onDrop
 * 回调里自行操作 treeData（对齐 Semi 本身的设计：onDrop 只给
 * dropPosition/dropToGap 信息，不直接修改 treeData）。
 */
export function Tree({
    treeData: treeDataProp,
    keyMaps,
    multiple = false,
    checkRelation = 'related',
    leafOnly = false,
    autoMergeValue = true,
    value: valueProp,
    defaultValue,
    onChange,
    onChangeWithObject = false,
    onSelect,
    expandedKeys: expandedKeysProp,
    defaultExpandedKeys,
    defaultExpandAll = false,
    autoExpandParent = true,
    onExpand,
    disabled: disabledProp = false,
    disableStrictly = false,
    filterTreeNode = false,
    treeNodeFilterProp = 'label',
    showFilteredOnly = false,
    searchPlaceholder,
    searchRender,
    onSearch,
    loadData,
    loadedKeys: loadedKeysProp,
    onLoad,
    renderLabel,
    renderFullLabel,
    icon,
    expandIcon,
    expandAction = false,
    directory = false,
    showLine = false,
    blockNode = true,
    virtualize,
    emptyContent,
    onDoubleClick,
    onContextMenu,
    draggable = false,
    autoExpandWhenDragEnter = false,
    hideDraggingNode = false,
    onDragStart,
    onDragEnter,
    onDragOver,
    onDragLeave,
    onDrop,
    onDragEnd,
    style,
    class: className,
    'aria-label': ariaLabel,
}: TreeProps) @{
    const treeData = track(() => resolveProp(treeDataProp));
    const value = track(() => resolveProp(valueProp));
    const disabled = track(() => !!resolveProp(disabledProp));
    const expandedKeys = track(() => resolveProp(expandedKeysProp));
    const loadedKeys = track(() => resolveProp(loadedKeysProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const isValueControlled = valueProp !== undefined;
    const isExpandControlled = expandedKeysProp !== undefined;
    const isLoadedControlled = loadedKeysProp !== undefined;

    // 注意：这里必须传入已经算好的值（而非 `() => ...` 函数形式）——
    // `track(fn)` 单参数函数重载创建的是只读 Derived，下方 loadData 异步
    // 加载完子节点后需要手动 `entities.value = buildKeyEntities(...)`
    // 强制刷新（因为 treeData 是外部 prop 不是 track，loadData 直接 mutate
    // 了 treeData 内部某个节点的 children，引用不变，这个 derived 即使是
    // 函数形式也不会自动感知这次 mutation），若仍用函数形式初始化，这次
    // 手动赋值会在开发模式下触发 Ripple 的 "Writing to a read-only
    // derived" 警告且不生效（同 TreeSelect 已验证的同款修复，见
    // feedback_ripple_tracked_prop_must_pass_container 记录）。传非函数
    // 值才会落进 `track(value)` 重载，得到可写的 `Tracked<V>`。
    const entities = track<KeyEntities>(buildKeyEntities(treeData.value, keyMaps));
    // 外部 treeData 变化（MaybeTracked）时重建索引；loadData 场景仍通过下方手动赋值刷新。
    let treeDataSeen = false;
    effect(() => {
        const data = treeData.value;
        if (!treeDataSeen) { treeDataSeen = true; return; }
        untrack(() => { entities.value = buildKeyEntities(data, keyMaps); });
    });

    function disabledKeysFor(ents: KeyEntities): Set<string> | undefined {
        if (!disableStrictly) return undefined;
        const result = new Set<string>();
        for (const key of Object.keys(ents)) {
            if (getNodeDisabled(ents[key]!.data, keyMaps)) result.add(key);
        }
        return result;
    }

    function computeInitialExpanded(ents: KeyEntities): Set<string> {
        if (isExpandControlled) return calcExpandedKeys(untrack(() => expandedKeys.value)!, ents, autoExpandParent);
        if (defaultExpandAll) return calcAllExpandedKeys(ents);
        if (defaultExpandedKeys) return calcExpandedKeys(defaultExpandedKeys, ents, autoExpandParent);
        return new Set<string>();
    }

    const initialEntities = buildKeyEntities(treeData.value, keyMaps);
    const initialCheckedSource = multiple ? (isValueControlled ? untrack(() => value.value) : defaultValue) : undefined;
    const initialCascade = initialCheckedSource !== undefined && checkRelation === 'related'
        ? calcCheckedKeys(toKeyArray(initialCheckedSource), initialEntities, disabledKeysFor(initialEntities))
        : { checkedKeys: new Set<string>(), halfCheckedKeys: new Set<string>() };
    const initialIndependent = multiple && checkRelation === 'unRelated' && initialCheckedSource !== undefined
        ? new Set(toKeyArray(initialCheckedSource).filter((k) => initialEntities[k]))
        : new Set<string>();
    const initialSingleSelected = !multiple
        ? ((isValueControlled ? untrack(() => value.value) : defaultValue) as string | undefined) ?? null
        : null;

    const state = track<TreeState>({
        ...createInitialTreeState(),
        expandedKeys: computeInitialExpanded(initialEntities),
        checkedKeys: initialCascade.checkedKeys,
        halfCheckedKeys: initialCascade.halfCheckedKeys,
        independentCheckedKeys: initialIndependent,
        selectedKey: initialSingleSelected,
        loadedKeys: isLoadedControlled ? new Set(untrack(() => loadedKeys.value)!) : new Set<string>(),
    });

    const foundation = new TreeFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<TreeState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });

    // 受控 value 同步：外部传入新值时，重新算三态（多选 related）/直接替换
    // 独立集合（多选 unRelated）/直接替换（单选）。
    effect(() => {
        if (!isValueControlled) return;
        const current = untrack(() => state.value);
        const ents = untrack(() => entities.value);
        if (multiple) {
            if (checkRelation === 'unRelated') {
                const keys = new Set(toKeyArray(value.value).filter((k) => ents[k]));
                const same = current.independentCheckedKeys.size === keys.size && [...keys].every((k) => current.independentCheckedKeys.has(k));
                if (same) return;
                state.value = { ...current, independentCheckedKeys: keys };
                return;
            }
            const keys = toKeyArray(value.value);
            const result = calcCheckedKeys(keys, ents, disabledKeysFor(ents));
            const same = current.checkedKeys.size === result.checkedKeys.size
                && [...result.checkedKeys].every((k) => current.checkedKeys.has(k));
            if (same) return;
            state.value = { ...current, checkedKeys: result.checkedKeys, halfCheckedKeys: result.halfCheckedKeys };
        } else {
            const next = (value.value as string | undefined) ?? null;
            if (current.selectedKey === next) return;
            state.value = { ...current, selectedKey: next };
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
        state.value = { ...current, expandedKeys: next };
    });

    // 受控 loadedKeys 同步。
    effect(() => {
        if (!isLoadedControlled) return;
        const next = new Set(loadedKeys.value!);
        const current = untrack(() => state.value);
        const same = current.loadedKeys.size === next.size && [...next].every((k) => current.loadedKeys.has(k));
        if (same) return;
        state.value = { ...current, loadedKeys: next };
    });

    function labelOf(data: TreeNodeData): string {
        // treeNodeFilterProp 默认值 'label' 与 keyMaps.label 是两套独立机制：
        // treeNodeFilterProp 显式传自定义字段名时优先生效；未显式传（仍是默认值）
        // 时应遵循 keyMaps.label 的映射，而非死读字面量 'label' 字段。
        if (treeNodeFilterProp !== 'label') return String((data as any)[treeNodeFilterProp] ?? '');
        return String(getNodeLabel(data, keyMaps) ?? '');
    }

    // foundation.handleSearch() 已经把展开祖先链的副作用写进 state；这里
    // 用同一个纯函数 computeSearchResult 幂等地重新计算一次搜索结果，
    // 只是为了拿到 filteredShownKeys 供 showFilteredOnly 过滤渲染列表。
    const searchResult = track(() =>
        filterTreeNode && state.value.searchInput ? computeSearchResult(state.value.searchInput, entities.value, filterTreeNode, labelOf) : null,
    );

    const flatNodes = track(() =>
        flattenTreeData(
            treeData.value,
            state.value.expandedKeys,
            showFilteredOnly && searchResult.value ? searchResult.value.filteredShownKeys : null,
            keyMaps,
        ),
    );

    // 渲染路径专用（`track(() => checkedKeysReactive().has(...))` 这类
    // derived/JSX 属性表达式调用）：不经过 untrack()，直接读 state.value
    // 建立响应式依赖。不要在事件 handler 里直接调用它建立不必要的依赖——
    // 需要一次性读值时改用 `untrack(() => state.value).checkedKeys` 等
    // 写法（对齐 Cascader 踩坑 #74：untrack() 包裹会阻断依赖追踪，两种
    // 场景不能共用同一个函数）。
    function checkedKeysReactive(): Set<string> {
        return checkRelation === 'unRelated' ? state.value.independentCheckedKeys : state.value.checkedKeys;
    }

    function handleToggleExpand(key: string, node: TreeNodeData, hasChildren: boolean) {
        const currentState = untrack(() => state.value);
        const wasExpanded = currentState.expandedKeys.has(key);

        if (!wasExpanded && loadData && getNodeIsLeaf(node, keyMaps) !== true && !hasChildren && !currentState.loadedKeys.has(key)) {
            foundation.handleLoadStart(key);
            loadData(node).then((children) => {
                (node as any)[keyMaps?.children ?? 'children'] = children;
                entities.value = buildKeyEntities(treeData.value, keyMaps);
                foundation.handleLoadEnd(key);
                const next = isExpandControlled ? new Set([...untrack(() => state.value).expandedKeys, key]) : foundation.handleExpand(key);
                onLoad?.([...untrack(() => state.value).loadedKeys], node);
                onExpand?.([...next], { expanded: true, node });
            });
            return;
        }

        if (!hasChildren && (!loadData || getNodeIsLeaf(node, keyMaps) === true)) return;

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

    function handleSelectNode(key: string, node: TreeNodeData) {
        if (disabled.value || getNodeDisabled(node, keyMaps)) return;
        if (multiple) {
            const ents = untrack(() => entities.value);
            const result = foundation.handleCheck(key, ents, checkRelation, disabledKeysFor(ents), !isValueControlled);
            const keys = checkRelation === 'unRelated'
                ? [...result.checkedKeys]
                : normalizeCheckedKeysToValue(result.checkedKeys, ents, { autoMergeValue, leafOnly, keyMaps });
            onSelect?.(key, result.checkedKeys.has(key), node);
            onChange?.(onChangeWithObject ? keys.map((k) => ents[k]?.data).filter(Boolean) as TreeNodeData[] : keys);
            return;
        }
        const previous = untrack(() => state.value).selectedKey;
        const next = foundation.handleSelect(key, !isValueControlled);
        onSelect?.(next, true, node);
        if (previous === next) return;
        onChange?.(onChangeWithObject ? node : next);
    }

    function handleSearchInput(input: string) {
        const result = foundation.handleSearch(input, untrack(() => entities.value), filterTreeNode, labelOf, keyMaps);
        onSearch?.(input, [...result.expandedAncestorKeys]);
    }

    function handleClearSearch() {
        handleSearchInput('');
    }

    // ===================== 拖拽 =====================

    function handleDragStartNode(event: DragEvent, node: TreeNodeData) {
        foundation.handleDragStart(getNodeKey(node, keyMaps), untrack(() => entities.value));
        if (hideDraggingNode) {
            const target = event.currentTarget as HTMLElement;
            const dragImg = target.cloneNode(true) as HTMLElement;
            dragImg.style.opacity = '0';
            document.body.appendChild(dragImg);
            event.dataTransfer?.setDragImage(dragImg, 0, 0);
            setTimeout(() => document.body.removeChild(dragImg), 0);
        }
        onDragStart?.({ event, node });
    }

    function handleDragEnterNode(event: DragEvent, node: TreeNodeData, rect: DOMRect) {
        const dropPosition = calcDropRelativePosition(event.clientY, rect);
        const key = getNodeKey(node, keyMaps);
        const accepted = foundation.handleDragEnter(key, dropPosition);
        if (!accepted) return;
        const dragState = untrack(() => state.value).drag;
        if (autoExpandWhenDragEnter && getNodeChildren(node, keyMaps)?.length && !untrack(() => state.value).expandedKeys.has(key)) {
            handleToggleExpand(key, node, true);
        }
        onDragEnter?.({ event, node, dragNodesKeys: [...dragState.dragNodesKeys] });
    }

    function handleDragOverNode(event: DragEvent, node: TreeNodeData, rect: DOMRect) {
        const dropPosition = calcDropRelativePosition(event.clientY, rect);
        const accepted = foundation.handleDragOver(getNodeKey(node, keyMaps), dropPosition);
        if (!accepted) return;
        onDragOver?.({ event, node });
    }

    function handleDragLeaveNode(event: DragEvent, node: TreeNodeData) {
        foundation.handleDragLeave();
        onDragLeave?.({ event, node });
    }

    function handleDropNode(event: DragEvent, node: TreeNodeData) {
        const dragState = foundation.clearDragState();
        if (dragState.dragNodesKeys.has(getNodeKey(node, keyMaps))) return;
        const dragNodeEntity = dragState.dragNodeKey ? untrack(() => entities.value)[dragState.dragNodeKey] : undefined;
        onDrop?.({
            event,
            node,
            dragNode: dragNodeEntity?.data,
            dragNodesKeys: [...dragState.dragNodesKeys],
            dropPosition: dragState.dropPosition ?? 0,
            dropToGap: dragState.dropPosition !== 0,
        });
    }

    function handleDragEndNode(event: DragEvent, node: TreeNodeData) {
        foundation.clearDragState();
        onDragEnd?.({ event, node });
    }

    // ===================== 虚拟滚动 =====================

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

    const virtualVisibleNodes = track<FlatTreeNode[]>(() => {
        if (!virtualRange.value) return [];
        const result: FlatTreeNode[] = [];
        const nodes = flatNodes.value;
        for (let i = virtualRange.value.startIndex; i <= virtualRange.value.endIndex; i++) {
            const node = nodes[i];
            if (node) result.push(node);
        }
        return result;
    });

    // 键盘导航（roving tabindex）：同一时间只有一个节点 tabIndex=0；优先最近聚焦过的节点，其次选中节点，再次第一个可见节点
    const focusKey = track<string | null>(null);
    const tabStopKey = track<string | null>(() => {
        const nodes = flatNodes.value;
        const has = (k: string | null) => k !== null && nodes.some((n) => n.key === k);
        if (has(focusKey.value)) return focusKey.value;
        if (has(state.value.selectedKey)) return state.value.selectedKey;
        return nodes[0]?.key ?? null;
    });
    let listNode: HTMLElement | null = null;

    function handleFocusNode(key: string) {
        focusKey.value = key;
    }

    function focusNodeElement(key: string) {
        const find = () => listNode?.querySelector<HTMLElement>(`[role="treeitem"][data-key="${CSS.escape(key)}"]`) ?? null;
        const el = find();
        if (el) { el.focus(); return; }
        // 虚拟滚动下目标可能不在渲染区间：先滚过去，渲染后再聚焦
        if (virtualize) {
            const index = untrack(() => flatNodes.value).findIndex((n) => n.key === key);
            const viewport = listNode?.querySelector<HTMLElement>('.lotus-tree-virtual-viewport');
            if (index >= 0 && viewport) {
                const top = index * virtualize.itemSize;
                const height = virtualize.height ?? 280;
                if (top < viewport.scrollTop) viewport.scrollTop = top;
                else if (top + virtualize.itemSize > viewport.scrollTop + height) viewport.scrollTop = top + virtualize.itemSize - height;
                untrack(() => { virtualScrollTop.value = viewport.scrollTop; });
            }
        }
        requestAnimationFrame(() => find()?.focus());
    }

    function handleTreeKeyDown(event: KeyboardEvent) {
        const target = event.target as HTMLElement;
        // 只处理焦点在节点本身时的按键（节点内的复选框等自己处理）
        if (target.getAttribute('role') !== 'treeitem') return;
        const currentKey = target.dataset.key ?? null;
        const nodes = untrack(() => flatNodes.value);
        const expandedKeys = untrack(() => state.value.expandedKeys);
        const action = getTreeKeyboardAction(nodes, currentKey, event.key, (k) => expandedKeys.has(k), (n) => n.hasChildren || (!!loadData && getNodeIsLeaf(n.data, keyMaps) !== true));
        if (!action) return;
        event.preventDefault();
        const node = nodes.find((n) => n.key === action.key);
        if (action.type === 'focus') {
            focusKey.value = action.key;
            focusNodeElement(action.key);
        } else if (node && (action.type === 'expand' || action.type === 'collapse')) {
            handleToggleExpand(node.key, node.data, node.hasChildren);
        } else if (node && action.type === 'select') {
            handleSelectNode(node.key, node.data);
        }
    }

    const classes = track<string>(() =>
        [
            'lotus-tree',
            blockNode ? 'lotus-tree-block' : '',
            disabled.value ? 'lotus-tree-disabled' : '',
            showLine ? 'lotus-tree-show-line' : '',
            className ?? '',
        ].filter(Boolean).join(' '),
    );

    function nodeAriaLabel(node: FlatTreeNode): string {
        return typeof node.label === 'string' ? node.label : node.key;
    }

    const hasSearch = searchRender !== false && !!filterTreeNode;

    <>
        <div
            class={classes.value}
            style={style}
            role={hasSearch ? (ariaLabel ? 'group' : undefined) : 'tree'}
            aria-label={ariaLabel}
            aria-multiselectable={!hasSearch && multiple ? true : undefined}
        >
            @if (searchRender !== false) {
                @if (filterTreeNode) {
                    @if (searchRender) {
                        <span style="display:contents">{searchRender({
                            class: 'lotus-tree-search-input',
                            placeholder: searchPlaceholder ?? locale.value.Tree.searchPlaceholder,
                            showClear: !!state.value.searchInput,
                            value: state.value.searchInput,
                            onChange: handleSearchInput,
                        })}</span>
                    } @else {
                        <div class="lotus-tree-search">
                            <span class="lotus-tree-search-icon"><IconSearch /></span>
                            <input
                                type="text"
                                class="lotus-tree-search-input"
                                placeholder={searchPlaceholder ?? locale.value.Tree.searchPlaceholder}
                                aria-label={searchPlaceholder ?? locale.value.Tree.searchPlaceholder}
                                value={state.value.searchInput}
                                onInput={(e: Event) => handleSearchInput((e.target as HTMLInputElement).value)}
                            />
                            @if (state.value.searchInput) {
                                <button
                                    type="button"
                                    class="lotus-tree-search-clear"
                                    aria-label={locale.value.Tree.clearSearch}
                                    onClick={handleClearSearch}
                                >
                                    <IconClose />
                                </button>
                            }
                        </div>
                    }
                }
            }

            @if (flatNodes.value.length === 0) {
                <div class="lotus-tree-empty">{emptyContent ?? locale.value.Tree.emptyContent}</div>
            }

            // 有搜索框时 tree 角色下沉到只包节点列表的内层（搜索框不是 treeitem，放进 tree 里不合规）
            <div class="lotus-tree-list" ref={(node: HTMLElement | null) => { listNode = node; }} onKeyDown={handleTreeKeyDown} role={hasSearch ? 'tree' : undefined} aria-label={hasSearch ? ariaLabel : undefined} aria-multiselectable={hasSearch && multiple ? true : undefined}>
            @if (virtualize) {
                <div
                    class="lotus-tree-virtual-viewport"
                    style={{ height: `${virtualize.height ?? 280}px` }}
                    onScroll={handleVirtualScroll}
                >
                    <div style={{ height: `${virtualRange.value?.totalHeight ?? 0}px` }}>
                        <div style={{ transform: `translateY(${virtualRange.value?.offsetY ?? 0}px)` }}>
                            @for (const node of virtualVisibleNodes.value; key node.key) {
                                <div style={{ height: `${virtualize.itemSize}px` }}>
                                    <TreeNodeItem
                                        node={track(() => node)}
                                        multiple={multiple}
                                        selected={track(() => node.key === state.value.selectedKey)}
                                        checked={track(() => checkedKeysReactive().has(node.key))}
                                        halfChecked={track(() => checkRelation === 'related' && state.value.halfCheckedKeys.has(node.key))}
                                        expanded={track(() => state.value.expandedKeys.has(node.key))}
                                        loading={track(() => state.value.loadingKeys.has(node.key))}
                                        filtered={track(() => searchResult.value?.filteredKeys.has(node.key) ?? false)}
                                        searchWord={track(() => state.value.searchInput)}
                                        loadData={track(() => !!loadData && getNodeIsLeaf(node.data, keyMaps) !== true && !state.value.loadedKeys.has(node.key))}
                                        disabled={disabled}
                                        disableStrictly={disableStrictly}
                                        renderLabel={renderLabel}
                                        renderFullLabel={renderFullLabel}
                                        icon={icon}
                                        expandIcon={expandIcon}
                                        expandAction={expandAction}
                                        directory={directory}
                                        draggable={draggable}
                                        isDragging={track(() => state.value.drag.dragNodeKey === node.key)}
                                        dragOver={track(() => state.value.drag.dragOverNodeKey === node.key)}
                                        dropPosition={track(() => state.value.drag.dragOverNodeKey === node.key ? state.value.drag.dropPosition : null)}
                                        ariaLabel={track(() => nodeAriaLabel(node))}
                                        tabStop={track(() => tabStopKey.value === node.key)}
                                        onFocusNode={handleFocusNode}
                                        onToggleExpand={handleToggleExpand}
                                        onSelectNode={handleSelectNode}
                                        onDoubleClickNode={onDoubleClick}
                                        onContextMenuNode={onContextMenu}
                                        onDragStartNode={handleDragStartNode}
                                        onDragEnterNode={handleDragEnterNode}
                                        onDragOverNode={handleDragOverNode}
                                        onDragLeaveNode={handleDragLeaveNode}
                                        onDropNode={handleDropNode}
                                        onDragEndNode={handleDragEndNode}
                                    />
                                </div>
                            }
                        </div>
                    </div>
                </div>
            } @else {
                @for (const node of flatNodes.value; key node.key) {
                    <TreeNodeItem
                        node={track(() => node)}
                        multiple={multiple}
                        selected={track(() => node.key === state.value.selectedKey)}
                        checked={track(() => checkedKeysReactive().has(node.key))}
                        halfChecked={track(() => checkRelation === 'related' && state.value.halfCheckedKeys.has(node.key))}
                        expanded={track(() => state.value.expandedKeys.has(node.key))}
                        loading={track(() => state.value.loadingKeys.has(node.key))}
                        filtered={track(() => searchResult.value?.filteredKeys.has(node.key) ?? false)}
                        searchWord={track(() => state.value.searchInput)}
                        loadData={track(() => !!loadData && getNodeIsLeaf(node.data, keyMaps) !== true && !state.value.loadedKeys.has(node.key))}
                        disabled={disabled}
                        disableStrictly={disableStrictly}
                        renderLabel={renderLabel}
                        renderFullLabel={renderFullLabel}
                        icon={icon}
                        expandIcon={expandIcon}
                        expandAction={expandAction}
                        directory={directory}
                        draggable={draggable}
                        isDragging={track(() => state.value.drag.dragNodeKey === node.key)}
                        dragOver={track(() => state.value.drag.dragOverNodeKey === node.key)}
                        dropPosition={track(() => state.value.drag.dragOverNodeKey === node.key ? state.value.drag.dropPosition : null)}
                        ariaLabel={track(() => nodeAriaLabel(node))}
                        tabStop={track(() => tabStopKey.value === node.key)}
                                        onFocusNode={handleFocusNode}
                                        onToggleExpand={handleToggleExpand}
                        onSelectNode={handleSelectNode}
                        onDoubleClickNode={onDoubleClick}
                        onContextMenuNode={onContextMenu}
                        onDragStartNode={handleDragStartNode}
                        onDragEnterNode={handleDragEnterNode}
                        onDragOverNode={handleDragOverNode}
                        onDragLeaveNode={handleDragLeaveNode}
                        onDropNode={handleDropNode}
                        onDragEndNode={handleDragEndNode}
                    />
                }
            }
            </div>
        </div>

        <style>
            .lotus-tree {
                display: flex;
                flex-direction: column;
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-0);
            }

            .lotus-tree-list {
                display: contents;
            }

            .lotus-tree-search {
                display: flex;
                align-items: center;
                gap: 6px;
                height: var(--lotus-height-control-default);
                padding: 0 var(--lotus-spacing-tight);
                margin-bottom: var(--lotus-spacing-tight);
                border: var(--lotus-border-width-control) solid var(--lotus-color-border);
                border-radius: var(--lotus-border-radius-small);
                background: var(--lotus-color-bg-1);
            }

            .lotus-tree-search-icon {
                display: flex;
                align-items: center;
                color: var(--lotus-color-text-2);
                flex-shrink: 0;
            }

            .lotus-tree-search-input {
                flex: 1;
                min-width: 0;
                border: none;
                outline: none;
                background: transparent;
                font-family: var(--lotus-font-family);
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-0);
            }

            .lotus-tree-search-clear {
                display: flex;
                align-items: center;
                justify-content: center;
                flex-shrink: 0;
                width: 18px;
                height: 18px;
                padding: 0;
                border: none;
                background: transparent;
                color: var(--lotus-color-text-2);
                cursor: pointer;
            }

            .lotus-tree-empty {
                padding: var(--lotus-spacing-base);
                text-align: center;
                color: var(--lotus-color-text-2);
            }

            .lotus-tree-virtual-viewport {
                overflow-y: auto;
            }

            .lotus-tree :global(.lotus-tree-node:focus) {
                outline: none;
            }

            .lotus-tree :global(.lotus-tree-node:focus-visible) {
                outline: 2px solid var(--lotus-color-primary);
                outline-offset: -2px;
            }

            .lotus-tree :global(.lotus-tree-node) {
                display: flex;
                align-items: center;
                gap: 4px;
                min-height: 32px;
                border-radius: var(--lotus-border-radius-small);
                position: relative;
            }

            .lotus-tree-block :global(.lotus-tree-node:hover:not(.lotus-tree-node-disabled)) {
                background: var(--lotus-color-fill-0);
            }

            .lotus-tree :global(.lotus-tree-node-selected) {
                background: var(--lotus-color-fill-1);
            }

            .lotus-tree :global(.lotus-tree-node-disabled) {
                color: var(--lotus-color-disabled-text);
                cursor: not-allowed;
            }

            .lotus-tree :global(.lotus-tree-node-dragging) {
                opacity: 0.4;
            }

            .lotus-tree :global(.lotus-tree-node-drag-over) {
                background: var(--lotus-color-fill-1);
                outline: 1px dashed var(--lotus-color-primary);
            }

            .lotus-tree :global(.lotus-tree-node-drag-over-top::before),
            .lotus-tree :global(.lotus-tree-node-drag-over-bottom::after) {
                content: '';
                position: absolute;
                left: 0;
                right: 0;
                height: 2px;
                background: var(--lotus-color-primary);
            }

            .lotus-tree :global(.lotus-tree-node-drag-over-top::before) {
                top: 0;
            }

            .lotus-tree :global(.lotus-tree-node-drag-over-bottom::after) {
                bottom: 0;
            }

            .lotus-tree :global(.lotus-tree-switcher) {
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

            .lotus-tree :global(.lotus-tree-switcher-placeholder) {
                cursor: default;
            }

            .lotus-tree :global(.lotus-tree-switcher-expanded) {
                transform: rotate(90deg);
            }

            .lotus-tree :global(.lotus-tree-switcher-loading) {
                display: flex;
                animation: lotus-tree-spin 1s linear infinite;
            }

            @keyframes lotus-tree-spin {
                to { transform: rotate(360deg); }
            }

            .lotus-tree :global(.lotus-tree-node-checkbox) {
                display: inline-flex;
                align-items: center;
                flex-shrink: 0;
            }

            .lotus-tree :global(.lotus-tree-node-content) {
                display: flex;
                align-items: center;
                gap: 6px;
                flex: 1;
                min-width: 0;
                cursor: pointer;
                padding: 2px 4px;
            }

            .lotus-tree :global(.lotus-tree-node-icon) {
                display: flex;
                align-items: center;
                flex-shrink: 0;
            }

            .lotus-tree :global(.lotus-tree-node-label) {
                min-width: 0;
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
            }

            .lotus-tree-show-line :global(.lotus-tree-node) {
                position: relative;
            }

            .lotus-tree-show-line :global(.lotus-tree-node::before) {
                content: '';
                position: absolute;
                left: 10px;
                top: -2px;
                bottom: 50%;
                width: 1px;
                background: var(--lotus-color-border);
            }

            .lotus-tree-show-line :global(.lotus-tree-node::after) {
                content: '';
                position: absolute;
                left: 10px;
                top: 50%;
                width: 10px;
                height: 1px;
                background: var(--lotus-color-border);
            }
        </style>
    </>
}
