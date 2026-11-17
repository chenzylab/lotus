import { track, untrack, effect, type Tracked } from 'ripple';
import {
    TransferFoundation,
    resolveValue,
    generateDataByType,
    calcSelectAllStatus,
    type TransferState,
    type ResolvedDataItem,
    type TransferDataSource,
    type TransferType,
    type TransferFilter,
} from '@lotus/foundation/input/transfer';
import { calcVirtualRange } from '@lotus/foundation/base/virtual-list';
import { calcTargetIndex, getDragOffset, type ItemRect, type SortableDragState } from '@lotus/foundation/base/sortable-drag';
import { Checkbox } from '../checkbox/index.tsrx';
import { Input, type InputProps } from '../input/index.tsrx';
import { Button } from '../../basic/button/index.tsrx';
import { Spin } from '../../feedback/spin/index.tsrx';
import { Empty } from '../../show/empty/index.tsrx';
import { Pagination } from '../../navigation/pagination/index.tsrx';
import { Tree, type TreeNodeData, type TreeProps } from '../../navigation/tree/index.tsrx';
import { IconSearch, IconClose, IconHandle } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { TransferType, TransferDataSource, TransferFilter };

export interface TransferEmptyContent {
    left?: any;
    right?: any;
    search?: any;
}

export interface TransferVirtualizeConfig {
    height?: number;
    itemSize: number;
}

export interface TransferPaginationConfig {
    currentPage?: number;
    defaultCurrentPage?: number;
    pageSize?: number;
    onPageChange?: (page: number) => void;
}

export interface TransferRenderSourceItem extends ResolvedDataItem {
    checked: boolean;
    onChange: () => void;
}

export interface TransferSourceHeaderInfo {
    num: number;
    showButton: boolean;
    allChecked: boolean;
    onAllClick: () => void;
}

export interface TransferSelectedHeaderInfo {
    length: number;
    onClear: () => void;
}

export interface TransferProps {
    dataSource?: MaybeTracked<TransferDataSource>;
    type?: TransferType;
    filter?: TransferFilter;
    value?: MaybeTracked<Array<string | number>>;
    defaultValue?: Array<string | number>;
    disabled?: MaybeTracked<boolean>;
    loading?: MaybeTracked<boolean>;
    draggable?: boolean;
    virtualize?: TransferVirtualizeConfig;
    pagination?: TransferPaginationConfig;
    showPath?: boolean;
    emptyContent?: TransferEmptyContent;
    /** 透传给左侧搜索框的 Input props（对齐 Semi inputProps），value/onChange/
     * placeholder/disabled 仍由 Transfer 自己控制，不接受外部覆盖。 */
    inputProps?: Omit<InputProps, 'value' | 'onChange' | 'placeholder' | 'disabled'>;
    /** 透传给 treeList 模式内部 Tree 组件的 props（对齐 Semi treeProps），
     * value/onChange/treeData/autoMergeValue 由 Transfer 自己控制，不接受
     * 外部覆盖——autoMergeValue 固定为 false，因为 Transfer 内部 selectedItems
     * 存储的是打平的叶子/节点 key 全集，若允许 Tree 折叠成"父节点代表全子树"
     * 会与这份状态的表示口径不一致，导致三态级联勾选后 selectedItems 缺失
     * 被折叠掉的子孙 key（真实 bug，已在 e2e 回归验证）。 */
    treeProps?: Omit<TreeProps, 'value' | 'onChange' | 'treeData' | 'autoMergeValue'>;
    onChange?: (values: Array<string | number>, items: ResolvedDataItem[]) => void;
    onSelect?: (item: ResolvedDataItem) => void;
    onDeselect?: (item: ResolvedDataItem) => void;
    onSearch?: (input: string) => void;
    renderSourceItem?: (item: TransferRenderSourceItem) => any;
    renderSelectedItem?: (item: TransferRenderSelectedItem) => any;
    /** 完全自定义左侧（源）面板渲染，替换整个面板（含头部/搜索框/列表），
     * 对齐 Semi renderSourcePanel。 */
    renderSourcePanel?: (props: {
        visibleData: ResolvedDataItem[];
        selectedItems: Map<string | number, ResolvedDataItem>;
        inputValue: string;
        onSearch: (input: string) => void;
        onAllClick: () => void;
        onSelectOrRemove: (item: ResolvedDataItem) => void;
        allChecked: boolean;
        loading: boolean;
    }) => any;
    /** 完全自定义右侧（已选）面板渲染，替换整个面板，对齐 Semi renderSelectedPanel。 */
    renderSelectedPanel?: (props: {
        selectedData: ResolvedDataItem[];
        onClear: () => void;
        onRemove: (item: ResolvedDataItem) => void;
    }) => any;
    /** 自定义左侧面板头部渲染，对齐 Semi renderSourceHeader。 */
    renderSourceHeader?: (info: TransferSourceHeaderInfo) => any;
    /** 自定义右侧面板头部渲染，对齐 Semi renderSelectedHeader。 */
    renderSelectedHeader?: (info: TransferSelectedHeaderInfo) => any;
    'aria-label'?: string;
    style?: Record<string, any>;
    class?: string;
}

const DEFAULT_PAGE_SIZE = 10;

function itemLabel(item: ResolvedDataItem): string {
    return typeof item.label === 'string' ? item.label : String(item.key);
}

function pathLabel(item: ResolvedDataItem): string {
    if (!item.path) return itemLabel(item);
    return item.path.map((p) => (typeof p.label === 'string' ? p.label : String(p.key))).join(' > ');
}

function toTreeNodeData(items: ResolvedDataItem[]): TreeNodeData[] {
    // treeList 已在 Foundation 层打平，这里只需要按 key 建立父子关系还原树形结构，
    // 供内部 <Tree multiple> 组件渲染（Tree 组件本身接受嵌套 treeData，不接受打平数组）。
    const byKey = new Map<string | number, TreeNodeData & { _origKey: string | number }>();
    for (const item of items) {
        byKey.set(item.key, {
            key: String(item.key),
            label: item.label ?? String(item.key),
            disabled: item.disabled,
            children: [],
            _origKey: item.key,
        } as any);
    }
    const roots: TreeNodeData[] = [];
    for (const item of items) {
        const node = byKey.get(item.key)!;
        const parentPath = item.path;
        const parentKey = parentPath && parentPath.length > 1 ? parentPath[parentPath.length - 2]!.key : undefined;
        if (parentKey !== undefined && byKey.has(parentKey)) {
            const parent = byKey.get(parentKey)!;
            (parent.children as TreeNodeData[]).push(node);
        } else {
            roots.push(node);
        }
    }
    return roots;
}

interface SourceItemProps {
    item: ResolvedDataItem;
    /** 必须传 `Tracked<boolean>` 容器本身而非解出的 `.value`——SourceItem 是
     * `@for` 循环渲染的长期存活实例（带 key），`checked` 依赖父组件
     * `state.selectedItems` 后续持续变化，若传普通类型已挂载实例不会响应
     * 更新（同 `feedback_ripple_tracked_prop_must_pass_container` 记录的
     * TreeSelect 案例）。 */
    checked: Tracked<boolean>;
    disabled: MaybeTracked<boolean>;
    onToggle: (item: ResolvedDataItem) => void;
    renderSourceItem?: (item: ResolvedDataItem & { checked: boolean; onChange: () => void }) => any;
}

function SourceItem({ item, checked, disabled, onToggle, renderSourceItem }: SourceItemProps) @{
    <>
    <div class="lotus-transfer-source-item" role="listitem">
        {renderSourceItem ? renderSourceItem({ ...item, checked: checked.value, onChange: () => onToggle(item) }) : (
            <Checkbox
                checked={checked}
                disabled={disabled}
                onChange={() => onToggle(item)}
                aria-label={itemLabel(item)}
            >
                {itemLabel(item)}
            </Checkbox>
        )}
    </div>

    <style>
        .lotus-transfer-source-item {
            padding: 6px 12px;
            display: flex;
            align-items: center;
        }

        .lotus-transfer-source-item:hover {
            background: var(--lotus-color-fill-0);
        }
    </style>
    </>
}

export interface TransferRenderSelectedItem extends ResolvedDataItem {
    onRemove: () => void;
    /** 拖拽手柄的 onMouseDown 处理函数，draggable=true 时非 undefined——
     * 绑到调用方渲染的任意元素上即可让该元素成为拖拽触发点（对齐 Semi
     * sortableHandle 语义，但用直接暴露事件处理函数而非"返回可渲染组件的
     * 工厂函数"这种 Ripple 不支持的 render-prop 模式）。 */
    dragHandleOnMouseDown?: (event: MouseEvent) => void;
    /** treeList 模式 + showPath 时的完整路径（对齐 Semi fullPath），
     * 其余场景为 undefined。与 item.path 同源，命名对齐 Semi。 */
    fullPath?: ResolvedDataItem['path'];
}

interface SelectedItemProps {
    item: ResolvedDataItem;
    showPath: boolean;
    draggable: boolean;
    /** 必须传 `Tracked<T>` 容器本身而非解出的 `.value`——SelectedItem 是
     * `@for` 循环渲染的长期存活实例（带 key），这两个字段依赖父组件
     * `dragState` 后续持续变化（拖拽过程中逐帧更新），若传普通类型已挂载
     * 实例不会响应更新（同 `feedback_ripple_tracked_prop_must_pass_container`
     * 记录的 TreeSelect 案例）。 */
    dragging: Tracked<boolean>;
    dragOffset: Tracked<number>;
    onRemove: (item: ResolvedDataItem) => void;
    onDragStart: (event: MouseEvent) => void;
    renderSelectedItem?: (item: TransferRenderSelectedItem) => any;
    itemRef?: (node: HTMLElement) => void;
}

function SelectedItem({
    item,
    showPath,
    draggable,
    dragging,
    dragOffset,
    onRemove,
    onDragStart,
    renderSelectedItem,
    itemRef,
}: SelectedItemProps) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    <>
    <div
        class={['lotus-transfer-selected-item', dragging.value ? 'lotus-transfer-selected-item-dragging' : ''].filter(Boolean).join(' ')}
        style={dragging.value ? { transform: `translateY(${dragOffset.value}px)` } : undefined}
        role="listitem"
        ref={(node: HTMLElement) => itemRef?.(node)}
    >
        {renderSelectedItem ? renderSelectedItem({
            ...item,
            onRemove: () => onRemove(item),
            dragHandleOnMouseDown: draggable ? onDragStart : undefined,
            fullPath: showPath ? item.path : undefined,
        }) : (
            <>
                @if (draggable) {
                    <span
                        class="lotus-transfer-drag-handle"
                        role="button"
                        aria-label={locale.value.Transfer.dragHandle}
                        onMouseDown={onDragStart}
                    >
                        <IconHandle />
                    </span>
                }
                <span class="lotus-transfer-selected-item-label">{showPath ? pathLabel(item) : itemLabel(item)}</span>
                <span
                    class="lotus-transfer-selected-item-remove"
                    role="button"
                    aria-label={locale.value.Transfer.remove(itemLabel(item))}
                    onClick={() => onRemove(item)}
                >
                    <IconClose />
                </span>
            </>
        )}
    </div>

    <style>
        .lotus-transfer-selected-item {
            padding: 6px 12px;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .lotus-transfer-selected-item:hover {
            background: var(--lotus-color-fill-0);
        }

        .lotus-transfer-selected-item-dragging {
            position: relative;
            z-index: 1;
            background: var(--lotus-color-bg-2);
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.15);
        }

        .lotus-transfer-drag-handle {
            display: flex;
            align-items: center;
            cursor: grab;
            color: var(--lotus-color-text-2);
            flex-shrink: 0;
        }

        .lotus-transfer-selected-item-label {
            flex: 1;
            min-width: 0;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .lotus-transfer-selected-item-remove {
            display: flex;
            align-items: center;
            cursor: pointer;
            color: var(--lotus-color-text-2);
            flex-shrink: 0;
        }

        .lotus-transfer-selected-item-remove:hover {
            color: var(--lotus-color-text-0);
        }
    </style>
    </>
}

/**
 * Transfer：穿梭框。单一数据源 + selectedItems Map 的"勾选即迁移"模型
 * （对齐 Semi 的真实设计——左侧渲染全量数据，右侧渲染选中子集，没有中间
 * 移动箭头按钮，左侧勾选/右侧点击移除是同一个"翻转选中态"动作）。
 * type='list'/'groupList' 走自绘列表，type='treeList' 左侧改用内部
 * `<Tree multiple>` 组件渲染（三态级联复用 Tree 已验证的算法）。draggable
 * 拖拽排序（仅右侧）和 virtualize 虚拟化（仅右侧）互斥，与 Semi/参考实现
 * chenzy.design 两方验证过的产品规则一致。拖拽用 document 级
 * mousemove/mouseup + pointer 位移换算（复用 lotus Slider 已验证的监听
 * 模式，注意 onMouseDown 不用 onPointerDown，对齐踩坑 #81）。
 */
export function Transfer({
    dataSource: dataSourceProp = [],
    type = 'list',
    filter,
    value: valueProp,
    defaultValue = [],
    disabled: disabledProp = false,
    loading: loadingProp = false,
    draggable = false,
    virtualize,
    pagination,
    showPath = false,
    emptyContent = {},
    inputProps,
    treeProps,
    onChange,
    onSelect,
    onDeselect,
    onSearch,
    renderSourceItem,
    renderSelectedItem,
    renderSourcePanel,
    renderSelectedPanel,
    renderSourceHeader,
    renderSelectedHeader,
    'aria-label': ariaLabel,
    style,
    class: className,
}: TransferProps) @{
    const dataSource = track(() => resolveProp(dataSourceProp));
    const value = track(() => resolveProp(valueProp));
    const disabled = track(() => !!resolveProp(disabledProp));
    const loading = track(() => !!resolveProp(loadingProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const isControlled = valueProp !== undefined;
    const effectiveDraggable = draggable && !virtualize;
    const effectiveVirtualize = virtualize && !draggable;

    function computeInitialState(): TransferState {
        const data = generateDataByType(dataSource.value, type);
        const initialValues = isControlled ? value.value! : defaultValue;
        const selectedItems = new Map<string | number, ResolvedDataItem>();
        for (const val of initialValues) {
            const item = data.find((d) => resolveValue(d) === val);
            if (item) selectedItems.set(item.key, item);
        }
        return {
            data,
            selectedItems,
            searchResult: new Set(data.map((d) => d.key)),
            inputValue: '',
            leftCurrentPage: 1,
        };
    }

    const state = track<TransferState>(computeInitialState());

    const foundation = new TransferFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<TransferState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });

    effect(() => {
        if (value.value === undefined) return;
        untrack(() => foundation.syncSelectedItems(value.value!));
    });

    effect(() => {
        const ds = dataSource.value;
        const t = type;
        untrack(() => foundation.syncData(ds, t));
    });

    function emitChange(result: { values: Array<string | number>; items: ResolvedDataItem[] }) {
        onChange?.(result.values, result.items);
    }

    function handleToggle(item: ResolvedDataItem) {
        const result = foundation.handleSelectOrRemove(item, isControlled);
        if (!result) return;
        if (result.direction === 'select') onSelect?.(item);
        else onDeselect?.(item);
        emitChange(result);
    }

    function handleAllClick() {
        const status = foundation.getSelectAllStatus();
        const result = foundation.handleAll(!status.allChecked, isControlled);
        emitChange(result);
    }

    function handleSearchInput(inputVal: string) {
        foundation.handleInputChange(inputVal, filter);
        onSearch?.(inputVal);
    }

    function handleTreeChange(keys: string[]) {
        const { data } = untrack(() => state.value);
        const selectedItems = untrack(() => state.value).selectedItems;
        const next = new Map<string | number, ResolvedDataItem>();
        const keySet = new Set(keys);
        for (const item of data) {
            if (keySet.has(String(item.key))) next.set(item.key, item);
        }
        if (!isControlled) untrack(() => { state.value = { ...state.value, selectedItems: next }; });
        const values = [...next.values()].map((item) => resolveValue(item));
        onChange?.(values, [...next.values()]);
    }

    // ===================== 拖拽排序（仅右侧） =====================

    const dragState = track<SortableDragState>({ draggingIndex: null, startPos: 0, currentPos: 0 });
    let selectedItemNodes: Array<HTMLElement | null> = [];

    function handleDragStart(index: number, event: MouseEvent) {
        if (!effectiveDraggable) return;
        untrack(() => { dragState.value = { draggingIndex: index, startPos: event.clientY, currentPos: event.clientY }; });
    }

    effect(() => {
        const handleMove = (event: MouseEvent) => {
            const current = untrack(() => dragState.value);
            if (current.draggingIndex === null) return;
            untrack(() => { dragState.value = { ...current, currentPos: event.clientY }; });
        };
        const handleUp = () => {
            const current = untrack(() => dragState.value);
            if (current.draggingIndex === null) return;
            const rects: ItemRect[] = selectedItemNodes.map((node, index) => {
                if (!node) return { index, center: 0 };
                const rect = node.getBoundingClientRect();
                return { index, center: rect.top + rect.height / 2 };
            });
            const draggingRect = rects[current.draggingIndex];
            const draggingCenter = draggingRect ? draggingRect.center + getDragOffset(current) : current.currentPos;
            const targetIndex = calcTargetIndex(current.draggingIndex, draggingCenter, rects);
            untrack(() => { dragState.value = { draggingIndex: null, startPos: 0, currentPos: 0 }; });
            if (targetIndex !== current.draggingIndex) {
                const result = foundation.handleSortEnd(current.draggingIndex, targetIndex, isControlled);
                emitChange(result);
            }
        };
        document.addEventListener('mousemove', handleMove);
        document.addEventListener('mouseup', handleUp);
        return () => {
            document.removeEventListener('mousemove', handleMove);
            document.removeEventListener('mouseup', handleUp);
        };
    });

    // ===================== 虚拟化（仅右侧） =====================

    const scrollTop = track<number>(0);
    let virtualContainerNode: HTMLElement | null = null;

    function handleVirtualScroll(event: Event) {
        untrack(() => { scrollTop.value = (event.target as HTMLElement).scrollTop; });
    }

    // ===================== 分页（左侧，仅 list/groupList） =====================

    const currentPage = track<number>(pagination?.defaultCurrentPage ?? pagination?.currentPage ?? 1);
    const pageSizeState = track<number>(pagination?.pageSize ?? DEFAULT_PAGE_SIZE);

    effect(() => {
        if (pagination?.currentPage === undefined) return;
        const p = pagination.currentPage;
        untrack(() => { currentPage.value = p; });
    });

    function handlePageChange(page: number) {
        untrack(() => { currentPage.value = page; });
        pagination?.onPageChange?.(page);
    }

    // ===================== 派生展示值 =====================

    const visibleData = track<ResolvedDataItem[]>(() =>
        state.value.inputValue ? state.value.data.filter((item) => state.value.searchResult.has(item.key)) : state.value.data,
    );
    const selectAllStatus = track(() => calcSelectAllStatus(visibleData.value, state.value.selectedItems));
    const selectedList = track<ResolvedDataItem[]>(() => [...state.value.selectedItems.values()]);

    const pagedVisibleData = track<ResolvedDataItem[]>(() => {
        if (!pagination || type === 'treeList') return visibleData.value;
        const start = (currentPage.value - 1) * pageSizeState.value;
        return visibleData.value.slice(start, start + pageSizeState.value);
    });

    const groupedRows = track<Array<{ kind: 'group'; title: string } | { kind: 'item'; item: ResolvedDataItem }>>(() => {
        if (type !== 'groupList') return pagedVisibleData.value.map((item) => ({ kind: 'item' as const, item }));
        const rows: Array<{ kind: 'group'; title: string } | { kind: 'item'; item: ResolvedDataItem }> = [];
        const seenGroups = new Set<string>();
        for (const item of pagedVisibleData.value) {
            const title = item._parent?.title;
            if (title && !seenGroups.has(title)) {
                seenGroups.add(title);
                rows.push({ kind: 'group', title });
            }
            rows.push({ kind: 'item', item });
        }
        return rows;
    });

    const treeNodes = track<TreeNodeData[]>(() => (type === 'treeList' ? toTreeNodeData(state.value.data) : []));
    const treeCheckedKeys = track<string[]>(() => [...state.value.selectedItems.keys()].map(String));

    const virtualRange = track(() => {
        if (!effectiveVirtualize) return null;
        return calcVirtualRange({
            itemCount: selectedList.value.length,
            itemHeight: virtualize!.itemSize,
            containerHeight: virtualize!.height ?? 280,
            scrollTop: scrollTop.value,
        });
    });

    const virtualVisibleItems = track<Array<{ item: ResolvedDataItem; index: number }>>(() => {
        if (!virtualRange.value) return [];
        const result: Array<{ item: ResolvedDataItem; index: number }> = [];
        const list = selectedList.value;
        for (let i = virtualRange.value.startIndex; i <= virtualRange.value.endIndex; i++) {
            const item = list[i];
            if (item) result.push({ item, index: i });
        }
        return result;
    });

    const classes = track<string>(() =>
        ['lotus-transfer', disabled.value ? 'lotus-transfer-disabled' : '', className ?? ''].filter(Boolean).join(' '),
    );

    // 供虚拟化路径的 SelectedItem 传递静态“非拖拽”状态——虚拟化与拖拽互斥
    // （见顶部设计说明），这两个字段在虚拟化分支永远不变，但 SelectedItem
    // 的 props 类型是 Tracked<T>（同一组件两条渲染路径共用签名），故仍需
    // 包一层 track() 而非传裸字面量。
    const staticFalse = track<boolean>(false);
    const staticZero = track<number>(0);

    <>
        <div class={classes.value} style={style} aria-label={ariaLabel}>
            <div class="lotus-transfer-panel lotus-transfer-panel-left">
                {renderSourcePanel ? renderSourcePanel({
                    visibleData: visibleData.value,
                    selectedItems: state.value.selectedItems,
                    inputValue: state.value.inputValue,
                    onSearch: handleSearchInput,
                    onAllClick: handleAllClick,
                    onSelectOrRemove: handleToggle,
                    allChecked: selectAllStatus.value.allChecked,
                    loading: loading.value,
                }) : (
                <>
                {renderSourceHeader ? renderSourceHeader({
                    num: visibleData.value.length,
                    showButton: selectAllStatus.value.showButton && type !== 'treeList',
                    allChecked: selectAllStatus.value.allChecked,
                    onAllClick: handleAllClick,
                }) : (
                    <div class="lotus-transfer-header">
                        <span class="lotus-transfer-header-title">{locale.value.Transfer.itemCount(visibleData.value.length)}</span>
                        @if (selectAllStatus.value.showButton && type !== 'treeList') {
                            <Button theme="borderless" type="tertiary" size="small" onClick={handleAllClick} disabled={disabled}>
                                {selectAllStatus.value.allChecked ? locale.value.Transfer.clearAll : locale.value.Transfer.selectAll}
                            </Button>
                        }
                    </div>
                )}
                @if (filter !== false && type !== 'treeList') {
                    <div class="lotus-transfer-search" role="search" aria-label={locale.value.Transfer.filterLabel}>
                        <Input
                            prefix={<IconSearch />}
                            showClear
                            {...(inputProps ?? {})}
                            placeholder={locale.value.Transfer.searchPlaceholder}
                            value={track(() => state.value.inputValue)}
                            disabled={disabled}
                            onChange={handleSearchInput}
                        />
                    </div>
                }
                <div class="lotus-transfer-body">
                    @if (loading.value) {
                        <div class="lotus-transfer-loading"><Spin /></div>
                    } @else if (type === 'treeList') {
                        @if (treeNodes.value.length === 0) {
                            <Empty description={emptyContent.left ?? locale.value.Transfer.emptyLeft} />
                        } @else {
                            <Tree
                                {...(treeProps ?? {})}
                                treeData={treeNodes}
                                multiple
                                autoMergeValue={false}
                                value={treeCheckedKeys}
                                onChange={(v: any) => handleTreeChange(Array.isArray(v) ? v : v ? [v] : [])}
                                filterTreeNode={filter !== false ? ((input: string, label: string) => label.includes(input)) : false}
                                disabled={disabled}
                            />
                        }
                    } @else if (pagedVisibleData.value.length === 0) {
                        <Empty description={state.value.inputValue ? (emptyContent.search ?? locale.value.Transfer.emptySearch) : (emptyContent.left ?? locale.value.Transfer.emptyLeft)} />
                    } @else {
                        <div class="lotus-transfer-list" role="list" aria-label={locale.value.Transfer.optionListLabel}>
                            @for (const row of groupedRows.value; index ri) {
                                @if (row.kind === 'group') {
                                    <div class="lotus-transfer-group-title">{row.title}</div>
                                } @else {
                                    <SourceItem
                                        item={row.item}
                                        checked={track(() => state.value.selectedItems.has(row.item.key))}
                                        disabled={track(() => disabled.value || !!row.item.disabled)}
                                        onToggle={handleToggle}
                                        renderSourceItem={renderSourceItem}
                                    />
                                }
                            }
                        </div>
                    }
                </div>
                @if (pagination && type !== 'treeList' && visibleData.value.length > pageSizeState.value) {
                    <div class="lotus-transfer-pagination">
                        <Pagination
                            total={track(() => visibleData.value.length)}
                            currentPage={currentPage}
                            pageSize={pageSizeState}
                            onPageChange={handlePageChange}
                            size="small"
                        />
                    </div>
                }
                </>
                )}
            </div>

            <div class="lotus-transfer-panel lotus-transfer-panel-right">
                {renderSelectedPanel ? renderSelectedPanel({
                    selectedData: selectedList.value,
                    onClear: () => { const result = foundation.handleAll(false, isControlled); emitChange(result); },
                    onRemove: handleToggle,
                }) : (
                <>
                {renderSelectedHeader ? renderSelectedHeader({
                    length: selectedList.value.length,
                    onClear: () => { const result = foundation.handleAll(false, isControlled); emitChange(result); },
                }) : (
                    <div class="lotus-transfer-header">
                        <span class="lotus-transfer-header-title">{locale.value.Transfer.itemCountSelected(selectedList.value.length)}</span>
                        @if (selectedList.value.length > 0) {
                            <Button theme="borderless" type="tertiary" size="small" disabled={disabled} onClick={() => { const result = foundation.handleAll(false, isControlled); emitChange(result); }}>
                                {locale.value.Transfer.clear}
                            </Button>
                        }
                    </div>
                )}
                <div class="lotus-transfer-body">
                    @if (selectedList.value.length === 0) {
                        <Empty description={emptyContent.right ?? locale.value.Transfer.emptyRight} />
                    } @else if (effectiveVirtualize) {
                        <div
                            class="lotus-transfer-list lotus-transfer-list-virtual"
                            role="list"
                            aria-label={locale.value.Transfer.selectedListLabel}
                            style={{ height: `${virtualize!.height ?? 280}px` }}
                            onScroll={handleVirtualScroll}
                            ref={(node: HTMLElement) => { virtualContainerNode = node; }}
                        >
                            <div class="lotus-transfer-virtual-spacer" style={{ height: `${virtualRange.value?.totalHeight ?? 0}px` }}>
                                <div style={{ transform: `translateY(${virtualRange.value?.offsetY ?? 0}px)` }}>
                                    @for (const entry of virtualVisibleItems.value; index vi; key entry.item.key) {
                                        <div style={{ height: `${virtualize!.itemSize}px` }}>
                                            <SelectedItem
                                                item={entry.item}
                                                showPath={showPath}
                                                draggable={false}
                                                dragging={staticFalse}
                                                dragOffset={staticZero}
                                                onRemove={handleToggle}
                                                onDragStart={() => {}}
                                                renderSelectedItem={renderSelectedItem}
                                            />
                                        </div>
                                    }
                                </div>
                            </div>
                        </div>
                    } @else {
                        <div class="lotus-transfer-list" role="list" aria-label={locale.value.Transfer.selectedListLabel}>
                            @for (const item of selectedList.value; index si; key item.key) {
                                <SelectedItem
                                    item={item}
                                    showPath={showPath}
                                    draggable={effectiveDraggable}
                                    dragging={track(() => dragState.value.draggingIndex === si)}
                                    dragOffset={track(() => getDragOffset(dragState.value))}
                                    onRemove={handleToggle}
                                    onDragStart={(e: MouseEvent) => handleDragStart(si, e)}
                                    renderSelectedItem={renderSelectedItem}
                                    itemRef={(node: HTMLElement) => { selectedItemNodes[si] = node; }}
                                />
                            }
                        </div>
                    }
                </div>
                </>
                )}
            </div>
        </div>

        <style>
            .lotus-transfer {
                display: flex;
                gap: 8px;
            }

            .lotus-transfer-panel {
                display: flex;
                flex-direction: column;
                width: 240px;
                border: 1px solid var(--lotus-color-border);
                border-radius: var(--lotus-border-radius-small, 4px);
                background: var(--lotus-color-bg-1);
            }

            .lotus-transfer-header {
                display: flex;
                align-items: center;
                justify-content: space-between;
                padding: 8px 12px;
                border-bottom: 1px solid var(--lotus-color-border);
                font-size: var(--lotus-font-caption-size);
                color: var(--lotus-color-text-1);
            }

            .lotus-transfer-search {
                padding: 8px 12px;
            }

            .lotus-transfer-body {
                flex: 1;
                min-height: 200px;
                max-height: 320px;
                overflow-y: auto;
            }

            .lotus-transfer-loading {
                display: flex;
                align-items: center;
                justify-content: center;
                height: 100%;
                padding: 24px 0;
            }

            .lotus-transfer-list {
                display: flex;
                flex-direction: column;
            }

            .lotus-transfer-list-virtual {
                overflow-y: auto;
                position: relative;
            }

            .lotus-transfer-virtual-spacer {
                position: relative;
                /* .lotus-transfer-list-virtual 同时带有 .lotus-transfer-list 的
                   display:flex/flex-direction:column，flex 子项默认 min-height:auto
                   会导致 height 内联样式被压缩到不超过父容器可用空间——即使 height
                   显式设成了内容总高度也不生效，必须 flex-shrink:0 关闭压缩。 */
                flex-shrink: 0;
            }

            .lotus-transfer-group-title {
                padding: 6px 12px;
                font-size: var(--lotus-font-caption-size);
                color: var(--lotus-color-text-2);
                background: var(--lotus-color-fill-0);
            }

            .lotus-transfer-pagination {
                padding: 8px;
                border-top: 1px solid var(--lotus-color-border);
                display: flex;
                justify-content: center;
            }

            .lotus-transfer-disabled {
                opacity: 0.6;
                pointer-events: none;
            }
        </style>
    </>
}

