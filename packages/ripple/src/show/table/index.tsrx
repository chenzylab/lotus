import { track, effect, untrack, type Tracked } from 'ripple';
import {
    TableFoundation,
    flattenLeafColumns,
    getColumnKey,
    getCellValue,
    resolveRenderCell,
    getHeaderRowCount,
    sortData,
    filterData,
    flattenRows,
    calcAllSelectedStatus,
    calcFixedOffsets,
    hasFixedColumns,
    resolveRowSpans,
    groupDataSource,
    flattenGroupedRows,
    resolveRowKey,
    collectAllExpandableRowKeys,
    type ResolvedCell,
    type TableState,
    type ColumnDef,
    type SortOrder,
    type FlatRow,
    type ChangeInfo,
    type FixedOffsets,
    type FixedSide,
} from '@lotus/foundation/show/table';
import { calcVirtualRange, calcScrollToItemTop } from '@lotus/foundation/base/virtual-list';
import { buildPrefixHeights, calcVariableVirtualRange, calcVariableScrollToItemTop } from '@lotus/foundation/base/virtual-list-variable';
import { Checkbox } from '../../input/checkbox/index.tsrx';
import { Spin } from '../../feedback/spin/index.tsrx';
import { Empty } from '../empty/index.tsrx';
import { Pagination, type PaginationProps } from '../../navigation/pagination/index.tsrx';
import { Popover } from '../popover/index.tsrx';
import { IconCaretup, IconCaretdown, IconFilter, IconChevronRight } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { ColumnDef, SortOrder };

export interface TableRowSelection<T = any> {
    selectedRowKeys?: Array<string | number>;
    onChange?: (selectedRowKeys: Array<string | number>, selectedRows: T[]) => void;
    onSelect?: (record: T, selected: boolean, selectedRows: T[]) => void;
    onSelectAll?: (selected: boolean, selectedRows: T[]) => void;
    getCheckboxProps?: (record: T) => { disabled?: boolean };
    checkStrictly?: boolean;
    fixed?: FixedSide;
    className?: string;
    width?: number;
    /** 选择列表头的自定义内容（渲染在「全选」复选框的位置）。渲染处包了
     * `<>{...}</>`——控制流块首行的裸 {expr} 会被 tsrx 编译成 JS 语句而不渲染
     * （见 scan-bare-expr.mjs）。 */
    title?: any;
    disabled?: boolean;
    hidden?: boolean;
    clickRow?: boolean;
    /** 自定义渲染单元格内容：参数为 (checked, record, index, originNode)。
     * 调用处包了一层 `<>{...}</>`——控制流块首行的裸 {expr} 会被 tsrx 编译成
     * JS 语句：既不渲染，也会让 server 模式编译失败（esrap 打印不了未变换的
     * JSX），必须包 fragment（见 scan-bare-expr.mjs）。 */
    renderCell?: (checked: boolean, record: T, jixindex: number, originNode: any) => any;
}

export interface TableExpandable<T = any> {
    expandedRowRender?: (record: T, index: number) => any;
    expandedRowKeys?: Array<string | number>;
    defaultExpandedRowKeys?: Array<string | number>;
    onExpand?: (expanded: boolean, record: T) => void;
    onExpandedRowsChange?: (expandedRowKeys: Array<string | number>) => void;
    rowExpandable?: (record: T) => boolean;
}

export type TableSize = 'default' | 'middle' | 'small';

/** 分页配置：在 Pagination 的 props 基础上额外支持对齐 Semi 的 position。 */
export type TablePaginationOptions = Partial<PaginationProps> & { position?: 'top' | 'bottom' | 'both' };

/** 自定义 DOM 结构的替换点：字符串（原生标签名，如 'div'）或组件——用
 * Ripple 的 `<{expr}>` 动态标签语法渲染，对齐 Semi TableComponent<P>
 * （React.ComponentType | ForwardRefExoticComponent | keyof ReactHTML）
 * 的「标签名或组件」二选一语义。 */
export type TableComponent = string | ((props: any) => any);

/** 完整 DOM 结构替换点，对齐 Semi TableComponents 全部 15 个插槽。未声明
 * 的插槽保持 lotus 默认结构（原生 table/thead/tbody/tr/td 等）不变。 */
export interface TableComponents {
    table?: TableComponent;
    header?: {
        outer?: TableComponent;
        wrapper?: TableComponent;
        row?: TableComponent;
        cell?: TableComponent;
    };
    body?: {
        outer?: TableComponent;
        wrapper?: TableComponent;
        row?: TableComponent;
        cell?: TableComponent;
        colgroup?: {
            wrapper?: TableComponent;
            col?: TableComponent;
        };
    };
    footer?: {
        wrapper?: TableComponent;
        row?: TableComponent;
        cell?: TableComponent;
        outer?: TableComponent;
    };
}

export interface TableProps<T = any> {
    /** 最外层 wrapper 的原生 id（对齐 Semi）。 */
    id?: string;
    /** 表头单元格全局默认样式，与单列 onHeaderCell 返回的 style 合并（后者优先，对齐 Semi）。 */
    headerStyle?: Record<string, any>;
    /** 列定义：可传普通数组，也可传 `track()` 容器（容器形态下已挂载的 Table
     * 实例能跟着列变化更新——Ripple 的 props 只在挂载时求值一次）。 */
    columns: MaybeTracked<ColumnDef<T>[]>;
    /** 数据源：同上，可传普通数组或 Tracked 容器。 */
    dataSource?: MaybeTracked<T[]>;
    rowKey?: string | ((record: T, index: number) => string | number);
    childrenRecordName?: string;
    loading?: boolean;
    bordered?: boolean;
    size?: TableSize;
    scroll?: { x?: number | string; y?: number | string };
    pagination?: MaybeTracked<boolean | TablePaginationOptions>;
    /** 完全自定义分页区域渲染，替换默认的 Pagination（对齐 Semi），携带合并后的分页 props。 */
    renderPagination?: (paginationProps: Partial<PaginationProps> & { position?: 'top' | 'bottom' | 'both'; total: number; currentPage: number; pageSize: number }) => any;
    /** 完整 DOM 结构替换点（对齐 Semi Table.components），15 个插槽逐一
     * 可选替换 table/thead/tbody/tr/td 等默认渲染的元素/组件。 */
    components?: TableComponents;
    /** 行选择配置：可传普通对象，也可传 `track()` 容器（容器形态下选中态
     * 变化能驱动已挂载实例更新，见 docs 的 row-selection 示例）。 */
    rowSelection?: MaybeTracked<TableRowSelection<T>>;
    expandRowByClick?: boolean;
    hideExpandedColumn?: boolean;
    rowExpandable?: (record: T) => boolean;
    expandedRowRender?: (record: T, index: number) => any;
    /** 受控展开行 key：可传普通数组或 Tracked 容器。 */
    expandedRowKeys?: MaybeTracked<Array<string | number>>;
    defaultExpandedRowKeys?: Array<string | number>;
    /** 持续强制展开全部含子节点的行（非分组场景，区别于 expandAllGroupRows），
     * 每次渲染都生效，类似受控（对齐 Semi）。 */
    expandAllRows?: MaybeTracked<boolean>;
    /** 初始挂载时展开全部含子节点的行，之后允许用户自行收起（对齐 Semi）。 */
    defaultExpandAllRows?: boolean;
    /** 展开列固定在左侧/右侧（对齐 Semi）。 */
    expandCellFixed?: 'left' | 'right';
    onExpand?: (expanded: boolean, record: T) => void;
    onExpandedRowsChange?: (expandedRowKeys: Array<string | number>) => void;
    onChange?: (info: ChangeInfo & { pagination: { currentPage: number; pageSize: number } }) => void;
    onRow?: (record: T, index: number) => Record<string, any>;
    onHeaderRow?: (columns: ColumnDef<T>[], index: number) => Record<string, any>;
    empty?: any;
    title?: () => any;
    footer?: () => any;
    /** itemSize 为函数时按行查询实际高度（对齐 Semi VirtualizedItemSizeFn），
     * 走前缀和二分查找的可变行高虚拟滚动路径；为 number 时走定长路径
     * （性能更好，多数场景够用）。 */
    virtualize?: MaybeTracked<{
        itemSize: number | ((index: number, row: { sectionRow?: boolean; expandedRow?: boolean }) => number);
        onScroll?: (args: { scrollDirection?: 'forward' | 'backward'; scrollOffset?: number; scrollUpdateWasRequested?: boolean }) => void;
    }>;
    /** 虚拟滚动场景下暴露滚动控制句柄（对齐 Semi getVirtualizedListRef 的
     * scrollTo/scrollToItem 语义；lotus 虚拟滚动是自研的、没有 react-window
     * 那样的第三方 List 实例可透传，改为提供同语义的句柄）。仅在同时声明了
     * virtualize 时才会被调用。 */
    getVirtualizedListRef?: (ref: { scrollTo: (offset: number) => void; scrollToItem: (index: number, align?: 'auto' | 'smart' | 'center' | 'end' | 'start') => void }) => void;
    style?: Record<string, any>;
    class?: string;
    'aria-label'?: string;
    showHeader?: boolean;
    indentSize?: number;
    sticky?: boolean | { top?: number };
    resizable?: boolean | {
        onResize?: (column: ColumnDef<T>) => void;
        onResizeStart?: (column: ColumnDef<T>) => void;
        onResizeStop?: (column: ColumnDef<T>) => void;
    };
    /** hover 合并单元格（rowSpan > 1）时联动高亮所有被跨越的行。 */
    rowSpanHover?: boolean;
    /** 收起的子行/展开内容是否仍保留 DOM（视觉隐藏而非不渲染），避免反复挂载卸载丢状态。 */
    keepDOM?: boolean;
    groupBy?: MaybeTracked<string | ((record: T) => string | number)>;
    renderGroupSection?: (groupKey: string, group: string[]) => any | { children: any; [key: string]: any };
    onGroupedRow?: (record: T | undefined, index: number) => Record<string, any>;
    clickGroupedRowToExpand?: boolean;
    defaultExpandAllGroupRows?: boolean;
    expandAllGroupRows?: MaybeTracked<boolean>;
}

function toKeySet(v: Array<string | number> | undefined): Set<string> {
    const arr: string[] = (v ?? []).map(String);
    return new Set(arr);
}

/** onCell/onHeaderCell 返回值里 style/className/onClick 需要单独合并（对齐
 * Semi TableCell.tsx 的合并策略），其余属性（onDoubleClick、data-* 等）
 * 直接透传到 <td>/<th> 上，用这个函数剔除已经单独处理的三个 key 后 spread。 */
function omitStyleClassClick(props: Record<string, any> | undefined): Record<string, any> {
    if (!props) return {};
    const { style, className, onClick, ...rest } = props;
    return rest;
}

/** 同上，但只剔除 onClick（保留 style/className 参与外层 spread）——用于
 * <tr> 上需要与 clickRow 内置选中逻辑组合调用的场景。 */
function omitClick(props: Record<string, any> | undefined): Record<string, any> {
    if (!props) return {};
    const { onClick, ...rest } = props;
    return rest;
}

/** 表头网格：把多级 columns.children 铺成 行×格 的二维数组，叶子列的 rowSpan 补齐到总行数。 */
interface HeaderCell<T = any> {
    column: ColumnDef<T>;
    colSpan: number;
    rowSpan: number;
    isLeaf: boolean;
}

function countLeaves<T = any>(col: ColumnDef<T>): number {
    if (!col.children || col.children.length === 0) return 1;
    return col.children.reduce((sum, c) => sum + countLeaves(c), 0);
}

function buildHeaderRows<T = any>(columns: ColumnDef<T>[], totalRows: number): HeaderCell<T>[][] {
    const rows: HeaderCell<T>[][] = Array.from({ length: totalRows }, () => []);
    function walk(cols: ColumnDef<T>[], depth: number) {
        for (const col of cols) {
            if (col.children && col.children.length > 0) {
                rows[depth]!.push({ column: col, colSpan: countLeaves(col), rowSpan: 1, isLeaf: false });
                walk(col.children, depth + 1);
            } else {
                rows[depth]!.push({ column: col, colSpan: 1, rowSpan: totalRows - depth, isLeaf: true });
            }
        }
    }
    walk(columns, 0);
    return rows;
}

/** 排序图标：升序/降序两个小三角，当前生效方向高亮。
 * `order` 既可能是普通值，也可能是 Tracked 容器（排序态会随 state 变化，
 * 调用方传容器才能让已挂载的图标实例跟着更新）——统一用 resolveProp 读取。
 *
 * 图标本体是 @lotus/icons 渲染的 <svg>：那是另一个包里的组件，元素拿不到本
 * 文件的作用域 hash，scoped 规则（`.lotus-table-sort-icon.tsrx-x`）永远匹配不
 * 到它。所以尺寸/颜色改为让 svg 继承外层 span 的 font-size / color（图标本身
 * 是 1em 尺寸 + currentColor 填充），排序高亮也落在 span 上。 */
function SortIcon({ order }: { order: MaybeTracked<SortOrder> }) @{
    const orderValue = track(() => resolveProp(order));

    <>
    <span class="lotus-table-sort-icons">
        <span class={['lotus-table-sort-icon', orderValue.value === 'ascend' ? 'lotus-table-sort-icon-active' : ''].filter(Boolean).join(' ')}>
            <IconCaretup />
        </span>
        <span class={['lotus-table-sort-icon', orderValue.value === 'descend' ? 'lotus-table-sort-icon-active' : ''].filter(Boolean).join(' ')}>
            <IconCaretdown />
        </span>
    </span>

    <style>
        .lotus-table-sort-icons {
            display: inline-flex;
            flex-direction: column;
            line-height: 0;
            margin-inline-start: 2px;
            font-size: 10px;
            color: var(--lotus-color-text-3);
        }

        .lotus-table-sort-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }

        .lotus-table-sort-icon-active {
            color: var(--lotus-color-primary);
        }
    </style>
    </>
}

interface TableRowProps<T = any> {
    /** 当前行数据：必须是容器而不是快照——Ripple 的子组件 props 只在挂载时
     * 求值一次，展开/筛选导致行数据变化时，已挂载的实例只能靠容器按 key
     * 反查拿到最新行内容（keepDOM 场景的 displayNone 变化就走这条链路）。 */
    flat: Tracked<FlatRow<T>>;
    /** 表格尺寸/边框变体：必须传进来而不是让单元格去匹配外层 wrapper 的
     * class——tsrx 的 scoped style 是按组件打作用域 hash 的，wrapper（Table
     * 组件）和单元格（TableRow 组件）hash 不同，「.lotus-table-size-small
     * .lotus-table-cell」这种后代选择器跨不过组件边界。改成把变体 class
     * 挂在行元素上，由 TableRow 自己的作用域规则命中。 */
    size: TableSize;
    bordered: boolean;
    /** components.body.row/body.cell 的标签/组件替换（对齐 Semi），默认
     * 'tr'/'td'。分组标题行/展开内容行沿用同一套替换（Semi 同样一视同仁，
     * BaseRow 内部不区分行类型分别取用不同插槽）。 */
    bodyRowEl: TableComponent;
    bodyCellEl: TableComponent;
    /** 可变行高虚拟滚动场景下的显式行高（px），撑起的真实 DOM 高度需要
     * 与 virtualize.itemSize(index) 的计算值吻合，否则虚拟滚动的
     * offsetY/totalHeight 会跟真实滚动条不匹配。非虚拟滚动/定长虚拟滚动
     * 场景为 undefined，行高完全由内容自然撑开（既有行为不变）。 */
    rowHeight: Tracked<number | undefined>;
    leafColumns: Tracked<ColumnDef<T>[]>;
    resolvedCells: Tracked<ResolvedCell[] | undefined>;
    /** 行选择配置：调用方可能传 Tracked 容器（选中态变化时整体替换对象），
     * 组件内用 resolveProp 读取。 */
    rowSelection: MaybeTracked<TableRowSelection<T> | undefined>;
    showSelectionColumn: Tracked<boolean>;
    selectionCellClass: Tracked<string>;
    selectionCellStyle: Tracked<Record<string, any> | undefined>;
    showExpandColumn: Tracked<boolean>;
    expandCellFixedSide: 'left' | 'right' | undefined;
    expandCellClass: Tracked<string>;
    expandCellStyle: Tracked<Record<string, any> | undefined>;
    hasExpandedRowRender: boolean;
    rowExpandable: ((record: T) => boolean) | undefined;
    expandedRowRender: ((record: T, index: number) => any) | undefined;
    expandRowByClick: boolean;
    selected: Tracked<boolean>;
    halfSelected: Tracked<boolean>;
    disabled: Tracked<boolean>;
    expanded: Tracked<boolean>;
    onRow: ((record: T, index: number) => Record<string, any>) | undefined;
    onRowToggle: (record: T, index: number, checked: boolean) => void;
    onExpandToggle: (key: string, record: T) => void;
    fixedCellStyle: (index: number) => Record<string, any> | undefined;
    fixedCellClass: (index: number) => string;
    indentSize: number;
    onRowHover: ((isHover: boolean, rowKey: string) => void) | undefined;
    renderGroupSection: ((groupKey: string, group: string[]) => any) | undefined;
    onGroupedRow: ((record: any, index: number) => Record<string, any>) | undefined;
    clickGroupedRowToExpand: boolean;
    groupExpanded: Tracked<boolean>;
    onGroupToggle: ((groupKey: string) => void) | undefined;
}

/** 单行 `<tr>` 的渲染抽成子组件，供虚拟化/非虚拟化两条渲染路径共用，避免
 * 重复维护 selection/expand/普通列三段拼装逻辑。 */
function TableRow<T = any>({
    flat,
    size,
    bordered,
    rowHeight,
    bodyRowEl,
    bodyCellEl,
    leafColumns,
    resolvedCells,
    rowSelection,
    showSelectionColumn,
    selectionCellClass,
    selectionCellStyle,
    showExpandColumn,
    expandCellFixedSide,
    expandCellClass,
    expandCellStyle,
    hasExpandedRowRender,
    rowExpandable,
    expandedRowRender,
    expandRowByClick,
    selected,
    halfSelected,
    disabled,
    expanded,
    onRow,
    onRowToggle,
    onExpandToggle,
    fixedCellStyle,
    fixedCellClass,
    indentSize,
    onRowHover,
    renderGroupSection,
    onGroupedRow,
    clickGroupedRowToExpand,
    groupExpanded,
    onGroupToggle,
}: TableRowProps<T>) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    /** 行选择配置可能是 Tracked 容器（调用方整体替换对象），统一 resolveProp 读取。 */
    const rowSelectionValue = track(() => resolveProp(rowSelection));

    <>
    @if (flat.value.isGroupSection) {
        <tr
            class={['lotus-table-row-section', groupExpanded.value ? 'lotus-table-row-section-open' : '', size !== 'default' ? `lotus-table-size-${size}` : '', bordered ? 'lotus-table-bordered' : ''].filter(Boolean).join(' ')}
            role="row"
            aria-expanded={groupExpanded.value}
            style={rowHeight.value !== undefined ? { height: `${rowHeight.value}px` } : undefined}
            {...(onGroupedRow ? onGroupedRow(undefined, 0) : {})}
            onClick={(e: MouseEvent) => { if (clickGroupedRowToExpand) onGroupToggle?.(flat.value.groupKey!); }}
        >
            <td
                class="lotus-table-cell lotus-table-section-cell"
                colSpan={leafColumns.value.length + (showSelectionColumn.value ? 1 : 0) + (showExpandColumn.value ? 1 : 0)}
            >
                <span class="lotus-table-section-inner">
                    <span
                        class={['lotus-table-expand-btn', groupExpanded.value ? 'lotus-table-expand-btn-open' : ''].filter(Boolean).join(' ')}
                        tabIndex={0}
                        role="button"
                        aria-label={groupExpanded.value ? locale.value.Table.collapseRow : locale.value.Table.expandRow}
                        onClick={(e: MouseEvent) => { e.stopPropagation(); onGroupToggle?.(flat.value.groupKey!); }}
                        onKeyDown={(e: KeyboardEvent) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); e.stopPropagation(); onGroupToggle?.(flat.value.groupKey!); } }}
                    >
                        <IconChevronRight />
                    </span>
                    {renderGroupSection ? resolveRenderCell(renderGroupSection(flat.value.groupKey!, [])).content : flat.value.groupKey}
                </span>
            </td>
        </tr>
    } @else {
        @if (flat.value.isExpandedContent) {
            <tr
                class={['lotus-table-expanded-row', size !== 'default' ? `lotus-table-size-${size}` : '', bordered ? 'lotus-table-bordered' : ''].filter(Boolean).join(' ')}
                role="row"
                style={{
                    ...(flat.value.displayNone ? { display: 'none' } : {}),
                    ...(rowHeight.value !== undefined ? { height: `${rowHeight.value}px` } : {}),
                }}
            >
                <td
                    class="lotus-table-cell lotus-table-expanded-cell"
                    colSpan={leafColumns.value.length + (showSelectionColumn.value ? 1 : 0) + (showExpandColumn.value ? 1 : 0)}
                >
                    {expandedRowRender?.(flat.value.record, 0)}
                </td>
            </tr>
        } @else {
            <tr
                class={['lotus-table-row', flat.value.level > 0 ? 'lotus-table-row-child' : '', size !== 'default' ? `lotus-table-size-${size}` : '', bordered ? 'lotus-table-bordered' : ''].filter(Boolean).join(' ')}
                role="row"
                data-row-key={flat.value.key}
                aria-expanded={(flat.value.hasChildren || (hasExpandedRowRender && (!rowExpandable || rowExpandable(flat.value.record)))) ? expanded.value : undefined}
                style={{
                    ...(flat.value.displayNone ? { display: 'none' } : {}),
                    ...(rowHeight.value !== undefined ? { height: `${rowHeight.value}px` } : {}),
                }}
                onMouseEnter={() => onRowHover?.(true, flat.value.key)}
                onMouseLeave={() => onRowHover?.(false, flat.value.key)}
                {...(onRow ? omitClick(onRow(flat.value.record, 0)) : {})}
                onClick={(e: MouseEvent) => {
                    if (rowSelectionValue.value?.clickRow && !disabled.value) onRowToggle(flat.value.record, 0, !selected.value);
                    onRow?.(flat.value.record, 0)?.onClick?.(e);
                }}
            >
                @if (showSelectionColumn.value) {
                    <td
                        class={['lotus-table-cell', 'lotus-table-selection-cell', selectionCellClass.value, rowSelectionValue.value?.className ?? ''].filter(Boolean).join(' ')}
                        style={{
                            ...(rowSelectionValue.value?.width !== undefined ? { width: `${rowSelectionValue.value.width}px` } : {}),
                            ...selectionCellStyle.value,
                        }}
                    >
                        @if (!disabled.value && !rowSelectionValue.value?.renderCell) {
                            <Checkbox
                                checked={selected}
                                indeterminate={halfSelected}
                                onChange={(checked: boolean) => onRowToggle(flat.value.record, 0, checked)}
                                aria-label={locale.value.Table.selectRow}
                            />
                        }
                        @if (!disabled.value && rowSelectionValue.value?.renderCell) {
                            <>{rowSelectionValue.value.renderCell(selected.value, flat.value.record, 0, (
                                <Checkbox
                                    checked={selected}
                                    indeterminate={halfSelected}
                                    onChange={(checked: boolean) => onRowToggle(flat.value.record, 0, checked)}
                                    aria-label={locale.value.Table.selectRow}
                                />
                            ))}</>
                        }
                    </td>
                }
                @if (showExpandColumn.value && expandCellFixedSide !== 'right') {
                    <td
                        class={['lotus-table-cell', 'lotus-table-expand-cell', expandCellClass.value].filter(Boolean).join(' ')}
                        style={{
                            ...(flat.value.level > 0 ? { paddingLeft: `${flat.value.level * indentSize}px` } : {}),
                            ...expandCellStyle.value,
                        }}
                    >
                        @if (flat.value.hasChildren || (hasExpandedRowRender && (!rowExpandable || rowExpandable(flat.value.record)))) {
                            <span
                                class={['lotus-table-expand-btn', expanded.value ? 'lotus-table-expand-btn-open' : ''].filter(Boolean).join(' ')}
                                tabIndex={0}
                                role="button"
                                aria-label={expanded.value ? locale.value.Table.collapseRow : locale.value.Table.expandRow}
                                onClick={() => onExpandToggle(flat.value.key, flat.value.record)}
                                onKeyDown={(e: KeyboardEvent) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); onExpandToggle(flat.value.key, flat.value.record); } }}
                            >
                                <IconChevronRight />
                            </span>
                        }
                    </td>
                }
                @for (const col of leafColumns.value; index colIndex) {
                    @if (!resolvedCells.value || !resolvedCells.value[colIndex]?.skip) {
                        <td
                            {...omitStyleClassClick(col.onCell?.(flat.value.record, 0))}
                            class={['lotus-table-cell', col.align ? `lotus-table-align-${col.align}` : '', col.className ?? '', fixedCellClass(colIndex), col.onCell?.(flat.value.record, 0)?.className ?? ''].filter(Boolean).join(' ')}
                            role="gridcell"
                            style={{ ...fixedCellStyle(colIndex), ...col.onCell?.(flat.value.record, 0)?.style }}
                            rowSpan={resolvedCells.value && resolvedCells.value[colIndex]!.rowSpan > 1 ? resolvedCells.value[colIndex]!.rowSpan : undefined}
                            colSpan={resolvedCells.value && resolvedCells.value[colIndex]!.colSpan > 1 ? resolvedCells.value[colIndex]!.colSpan : undefined}
                            onClick={(e: MouseEvent) => {
                                if (expandRowByClick && (flat.value.hasChildren || hasExpandedRowRender)) onExpandToggle(flat.value.key, flat.value.record);
                                col.onCell?.(flat.value.record, 0)?.onClick?.(e);
                            }}
                        >
                            {resolvedCells.value ? resolvedCells.value[colIndex]!.content : (col.render ? col.render(getCellValue(flat.value.record, col.dataIndex), flat.value.record, 0, { expandIcon: undefined, isHovering: false }) : getCellValue(flat.value.record, col.dataIndex))}
                        </td>
                    }
                }
                @if (showExpandColumn.value && expandCellFixedSide === 'right') {
                    <td
                        class={['lotus-table-cell', 'lotus-table-expand-cell', expandCellClass.value].filter(Boolean).join(' ')}
                        style={{
                            ...(flat.value.level > 0 ? { paddingLeft: `${flat.value.level * indentSize}px` } : {}),
                            ...expandCellStyle.value,
                        }}
                    >
                        @if (flat.value.hasChildren || (hasExpandedRowRender && (!rowExpandable || rowExpandable(flat.value.record)))) {
                            <span
                                class={['lotus-table-expand-btn', expanded.value ? 'lotus-table-expand-btn-open' : ''].filter(Boolean).join(' ')}
                                tabIndex={0}
                                role="button"
                                aria-label={expanded.value ? locale.value.Table.collapseRow : locale.value.Table.expandRow}
                                onClick={() => onExpandToggle(flat.value.key, flat.value.record)}
                                onKeyDown={(e: KeyboardEvent) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); onExpandToggle(flat.value.key, flat.value.record); } }}
                            >
                                <IconChevronRight />
                            </span>
                        }
                    </td>
                }
            </tr>
        }
    }

    <style>
        .lotus-table-cell {
            padding: 12px 16px;
            text-align: start;
            border-bottom: 1px solid var(--lotus-color-border);
            box-sizing: border-box;
        }

        .lotus-table-size-middle .lotus-table-cell {
            padding: 8px 16px;
        }

        .lotus-table-size-small .lotus-table-cell {
            padding: 4px 12px;
        }

        .lotus-table-bordered .lotus-table-cell {
            border-inline-end: 1px solid var(--lotus-color-border);
        }

        .lotus-table-bordered .lotus-table-cell:last-child {
            border-inline-end: none;
        }

        .lotus-table-align-left { text-align: left; }
        .lotus-table-align-center { text-align: center; }
        .lotus-table-align-right { text-align: right; }

        .lotus-table-row:hover .lotus-table-cell,
        .lotus-table-row-hovered .lotus-table-cell {
            background: var(--lotus-color-fill-0);
        }

        .lotus-table-selection-cell,
        .lotus-table-expand-cell {
            width: 1%;
            white-space: nowrap;
        }

        .lotus-table-expand-btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 16px;
            height: 16px;
            cursor: pointer;
            transition: transform 0.2s ease;
            color: var(--lotus-color-text-2);
        }

        .lotus-table-expand-btn-open {
            transform: rotate(90deg);
        }

        .lotus-table-row-child .lotus-table-cell:first-of-type {
            color: var(--lotus-color-text-1);
        }

        .lotus-table-expanded-row .lotus-table-expanded-cell {
            background: var(--lotus-color-fill-0);
        }

        .lotus-table-row-section {
            cursor: pointer;
        }

        .lotus-table-row-section .lotus-table-section-cell {
            background: var(--lotus-color-fill-0);
            font-weight: 600;
        }

        .lotus-table-section-inner {
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }

        .lotus-table-cell-fixed {
            background: var(--lotus-color-bg-1);
        }

        .lotus-table-row:hover .lotus-table-cell-fixed {
            background: var(--lotus-color-fill-0);
        }

        .lotus-table-cell-fixed-left-last {
            box-shadow: 4px 0 8px -4px rgba(0, 0, 0, 0.12);
        }

        .lotus-table-cell-fixed-right-first {
            box-shadow: -4px 0 8px -4px rgba(0, 0, 0, 0.12);
        }
    </style>
    </>
}

/**
 * Table：单 table 架构（本期不含固定表头/固定列的双 table 架构、列宽
 * 调整——这些在后续迭代中叠加）。数据管线（排序 → 筛选 → 分页）与行
 * 选择/展开/树形三态级联全部委托给 TableFoundation，组件层只做 DOM
 * 渲染与事件转发。多级表头用 buildHeaderRows 摊平成行×格网格再渲染，
 * 叶子列的 rowSpan 补齐到表头总行数（对齐 Semi 的分组表头渲染）。
 * 全面验收审计后补充：新增 `virtualize?: { itemSize }` prop，仅在同时声明
 * `scroll.y`（固定容器高度）且没有 `expandedRowRender`（展开行内容任意
 * 高度，与固定行高假设冲突）时生效——`flatRows` 已经是 Foundation 层把
 * 树形展开态摊平好的定长数组（与 TreeSelect 的 flatNodes 同一模式），直接
 * 复用 `base/virtual-list.ts` 做区间截取；HTML `<table>` 不能像 Select/
 * TreeSelect 那样在容器内嵌一层 `translateY` 的 div 包裹可见区间（`<tbody>`
 * 只能直接包含 `<tr>`），改用两个高度分别为 offsetY / 剩余总高度的占位
 * `<tr>` 撑开滚动条长度，模拟"可见区间之外的行仍占据布局空间"的效果；
 * 调研 Semi 源码确认其虚拟滚动用 react-window 的 VariableSizeList 整体
 * 替换 tbody，固定列（若声明）靠 CSS position:sticky 与滚动内容同属
 * 一行 `<tr>` 天然对齐、不需要独立同步机制——但 lotus 当前 Table 的
 * `fixed` 列配置本身也是从未实现的死 prop，本次不需要处理固定列共存。
 */
export function Table<T = any>({
    id,
    headerStyle,
    columns,
    dataSource = [],
    rowKey = 'key',
    childrenRecordName = 'children',
    loading = false,
    bordered = false,
    size = 'default',
    scroll,
    pagination = true,
    renderPagination,
    components,
    rowSelection,
    expandRowByClick = false,
    hideExpandedColumn = false,
    rowExpandable,
    expandedRowRender,
    expandedRowKeys: expandedRowKeysProp,
    defaultExpandedRowKeys,
    expandAllRows = false,
    defaultExpandAllRows = false,
    expandCellFixed,
    onExpand,
    onExpandedRowsChange,
    onChange,
    onRow,
    onHeaderRow,
    empty,
    title,
    footer,
    virtualize,
    getVirtualizedListRef,
    style,
    class: className,
    'aria-label': ariaLabel,
    showHeader = true,
    indentSize = 20,
    sticky,
    resizable,
    rowSpanHover = false,
    keepDOM = false,
    groupBy,
    renderGroupSection,
    onGroupedRow,
    clickGroupedRowToExpand = false,
    defaultExpandAllGroupRows = false,
    expandAllGroupRows,
}: TableProps<T>) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    // Ripple 的 props 只在挂载时求值一次，子组件不会因为父组件重渲染就拿到
    // 新值——需要驱动「已挂载实例」更新的 prop 必须传 Tracked 容器本身（详见
    // memory: feedback_ripple_tracked_prop_must_pass_container）。这里把「可能
    // 是容器」的 prop 统一 resolveProp 读出实际值，再包成派生值（Derived）供
    // 内部各处按 `.value` 读取：传普通值时行为与之前一致（静态快照），传容器
    // 时内部派生链能跟着外部变化重算。
    const columnsProp = track(() => resolveProp(columns));
    const dataSourceProp = track(() => resolveProp(dataSource) ?? []);
    const rowSelectionProp = track(() => resolveProp<TableRowSelection<T> | undefined>(rowSelection));
    const expandedKeysProp = track(() => resolveProp<Array<string | number> | undefined>(expandedRowKeysProp));
    const groupByProp = track(() => resolveProp<string | ((record: T) => string | number) | undefined>(groupBy));
    const expandAllRowsProp = track(() => !!resolveProp(expandAllRows));
    const expandAllGroupRowsProp = track(() => resolveProp<boolean | undefined>(expandAllGroupRows));
    const virtualizeProp = track(() => resolveProp(virtualize));

    // 完整 DOM 结构替换点：各插槽退化为 lotus 默认标签名，用 Ripple 的
    // `<{expr}>` 动态标签语法渲染——用户传入组件时接收与默认标签完全一致
    // 的 props（className/style/事件/children），对齐 Semi 的「标签替换，
    // 不改变 props 契约」语义（核对 Semi TableHeaderRow.tsx 的 HeaderRow/
    // HeaderCell 用法确认）。深入核对 Semi 源码发现 components.table 和
    // components.footer.{wrapper,row,cell,outer} 这 5 个插槽在 Semi 自己的
    // render 函数里从未被真正读取消费（类型接口声明了字段，但没有任何
    // `get(components, 'table'/'footer.xxx', ...)` 调用点）——是 Semi 自己
    // 的死配置，这里保留类型声明（TableComponents 接口对齐）但不接线渲染
    // 逻辑，不臆造 Semi 自己都没有的语义。header.outer/body.outer 在 Semi
    // 里是「存在固定列时表头/表体独立渲染成一张 <table>」（双 table 架构）
    // 的那个独立表格容器，lotus 固定列走单 table + position:sticky 架构，
    // 没有对应的独立 DOM 位置，同样只保留类型不接线。
    const HeaderWrapperEl = components?.header?.wrapper ?? 'thead';
    const HeaderRowEl = components?.header?.row ?? 'tr';
    const HeaderCellEl = components?.header?.cell ?? 'th';
    const BodyWrapperEl = components?.body?.wrapper ?? 'tbody';
    const BodyRowEl = components?.body?.row ?? 'tr';
    const BodyCellEl = components?.body?.cell ?? 'td';
    const ColgroupWrapperEl = components?.body?.colgroup?.wrapper ?? 'colgroup';
    const ColgroupColEl = components?.body?.colgroup?.col ?? 'col';

    const showSelectionColumn = track<boolean>(() => !!rowSelectionProp.value && !rowSelectionProp.value.hidden);
    const showExpandColumnComputed = track<boolean>(() => !!((expandedRowRender || rowExpandable) && !hideExpandedColumn));

    const isSelectionControlled = track<boolean>(() => rowSelectionProp.value?.selectedRowKeys !== undefined);
    const isExpandControlled = track<boolean>(() => expandedKeysProp.value !== undefined);
    const hasExpandedRowRender = expandedRowRender !== undefined;

    const paginationOpts = track<TablePaginationOptions | null>(() => {
        const p = resolveProp(pagination) as boolean | TablePaginationOptions | undefined;
        if (p === false) return null;
        if (p === undefined || p === true) return {} as TablePaginationOptions;
        return p;
    });
    const initialPageSize = resolveProp<number | undefined>(paginationOpts.value?.pageSize) ?? 10;
    const initialPage = resolveProp<number | undefined>(paginationOpts.value?.currentPage) ?? paginationOpts.value?.defaultCurrentPage ?? 1;

    const isGroupExpandControlled = track<boolean>(() => expandAllGroupRowsProp.value !== undefined);

    function computeInitialGroupKeys(): string[] {
        const groupBy = groupByProp.value;
        if (!groupBy) return [];
        const grouped = groupDataSource(dataSourceProp.value, groupBy, (r, i) => resolveRowKey(r, i, rowKey as any) as any as string);
        return grouped.groupKeys;
    }

    // expandAllRows/defaultExpandAllRows 优先级最高，覆盖 expandedRowKeys/
    // defaultExpandedRowKeys（对齐 Semi initExpandedRowKeys 的 if/else if 链，
    // expandAllRows 分支在最前）。expandAllRows 是持续生效的（下面单独用一个
    // effect 在 dataSource 变化时重新计算），defaultExpandAllRows 只影响这里
    // 的初始值，之后允许用户自行收起。
    const initialExpandedRowKeys = (expandAllRowsProp.value || defaultExpandAllRows)
        ? new Set(collectAllExpandableRowKeys(dataSourceProp.value, (r, i) => resolveRowKey(r, i, rowKey as any) as any as string, childrenRecordName))
        : new Set(toKeySet(expandedKeysProp.value ?? defaultExpandedRowKeys));
    if (groupByProp.value && (expandAllGroupRowsProp.value ?? defaultExpandAllGroupRows)) {
        computeInitialGroupKeys().forEach((k) => initialExpandedRowKeys.add(k));
    }

    const state = track<TableState<T>>({
        sortState: {},
        filterState: {},
        selectedRowKeys: toKeySet(rowSelectionProp.value?.selectedRowKeys),
        halfSelectedRowKeys: new Set<string>(),
        expandedRowKeys: initialExpandedRowKeys,
        currentPage: initialPage,
        pageSize: initialPageSize,
        columnWidths: {},
    });

    const foundation = new TableFoundation<T>(
        {
            getState: () => untrack(() => state.value),
            setState: (patch) => { state.value = { ...untrack(() => state.value), ...patch }; },
        },
        {
            rowKey,
            childrenKey: childrenRecordName,
            checkRelation: rowSelectionProp.value?.checkStrictly ? 'unRelated' : 'related',
            hasExpandedRowRender,
        },
    );

    effect(() => {
        const selectedRowKeys = rowSelectionProp.value?.selectedRowKeys;
        if (selectedRowKeys !== undefined) {
            untrack(() => foundation.syncSelectedRowKeys(selectedRowKeys, dataSourceProp.value));
        }
    });

    effect(() => {
        const expandedKeys = expandedKeysProp.value;
        if (expandedKeys !== undefined) {
            untrack(() => foundation.syncExpandedRowKeys(expandedKeys.map(String)));
        }
    });

    effect(() => {
        const wantExpanded = expandAllGroupRowsProp.value;
        if (!groupByProp.value || wantExpanded === undefined) return;
        const groupKeys = computeInitialGroupKeys();
        const next = new Set(untrack(() => state.value).expandedRowKeys);
        if (wantExpanded) {
            groupKeys.forEach((k) => next.add(k));
        } else {
            groupKeys.forEach((k) => next.delete(k));
        }
        untrack(() => { state.value = { ...untrack(() => state.value), expandedRowKeys: next }; });
    });

    // expandAllRows 持续生效（对齐 Semi：非受控风格但每次渲染都强制全展开），
    // dataSource 变化时重新收集全部含子节点的行 key 并写回展开集合。
    effect(() => {
        if (!expandAllRowsProp.value) return;
        const allKeys = collectAllExpandableRowKeys(dataSourceProp.value, (r, i) => resolveRowKey(r, i, rowKey as any) as any as string, childrenRecordName);
        untrack(() => { state.value = { ...untrack(() => state.value), expandedRowKeys: new Set(allKeys) }; });
    });

    const openFilterKey = track<string | null>(null);
    const draftFilterValues = track<Array<string | number | boolean>>([]);

    // rowSpanHover：hover 时纯 DOM 查询计算需要联动高亮的行 key 集合（跨行合并
    // 单元格靠 <td rowspan> 声明，同一 rowspan 覆盖的所有 <tr> 都要高亮），不
    // 走响应式 state——这是 hover 期间的高频瞬态交互，直接操作 DOM class 比
    // 触发整棵响应式树重算更轻量（对齐 Semi rowSpanHover 的纯 DOM 实现）。
    let tbodyNode: HTMLElement | null = null;
    let hoveredRowKeys: Set<string> = new Set();

    function updateRowHoverClass(nextKeys: string[]) {
        const tbody = tbodyNode;
        if (!tbody) { hoveredRowKeys.clear(); return; }
        const nextSet = new Set(nextKeys);
        for (const key of hoveredRowKeys) {
            if (!nextSet.has(key)) {
                tbody.querySelectorAll(`tr[data-row-key="${CSS.escape(key)}"]`).forEach((r) => r.classList.remove('lotus-table-row-hovered'));
            }
        }
        for (const key of nextSet) {
            if (!hoveredRowKeys.has(key)) {
                tbody.querySelectorAll(`tr[data-row-key="${CSS.escape(key)}"]`).forEach((r) => r.classList.add('lotus-table-row-hovered'));
            }
        }
        hoveredRowKeys = nextSet;
    }

    function getHoveredRowKeysFromDOM(currentRowKey: string): string[] {
        const keys = new Set<string>([currentRowKey]);
        const tbody = tbodyNode;
        if (!tbody) return Array.from(keys);
        const currentRow = tbody.querySelector(`tr[data-row-key="${CSS.escape(currentRowKey)}"]`);
        if (!currentRow) return Array.from(keys);
        const allRows = Array.from(tbody.querySelectorAll('tr[data-row-key]'));
        const currentIndex = allRows.indexOf(currentRow);
        if (currentIndex === -1) return Array.from(keys);
        allRows.forEach((row, rowIndex) => {
            row.querySelectorAll('td[rowspan]').forEach((cell) => {
                const span = parseInt(cell.getAttribute('rowspan') || '1', 10);
                if (span <= 1) return;
                const endIndex = rowIndex + span - 1;
                if (currentIndex < rowIndex || currentIndex > endIndex) return;
                allRows.slice(rowIndex, endIndex + 1).forEach((spannedRow) => {
                    const spannedKey = spannedRow.getAttribute('data-row-key');
                    if (spannedKey) keys.add(spannedKey);
                });
            });
        });
        return Array.from(keys);
    }

    function handleRowHover(isHover: boolean, rowKey: string) {
        if (!rowSpanHover) return;
        if (isHover) {
            updateRowHoverClass(getHoveredRowKeysFromDOM(rowKey));
        } else {
            updateRowHoverClass([]);
        }
    }

    const leafColumns = track<ColumnDef<T>[]>(() => flattenLeafColumns(columnsProp.value));
    const headerRowCount = track<number>(() => getHeaderRowCount(columnsProp.value));
    const headerRows = track<HeaderCell<T>[][]>(() => buildHeaderRows(columnsProp.value, headerRowCount.value));

    // 选择列/展开列的固定定位对齐 Semi normalizeSelectionColumn/
    // normalizeExpandColumn：两者都被包装成普通 column 对象（带 fixed 字段），
    // 参与与数据列统一的 offset 累加计算，而不是单独一套逻辑——在 DOM 里
    // 它们确实渲染在独立的 <td>/<th>（不在 leafColumns 数组里），所以这里
    // 用一个「计算专用」的扩展列数组模拟它们的真实 DOM 位置，供
    // calcFixedOffsets 统一计算。忠实对齐 Semi getMergeColumns 的插入顺序：
    // 先处理 expand（fixed:'right' 则 push 到数组末尾，否则 unshift 到开头），
    // 再处理 selection（同样规则，但晚于 expand）——所以两者都在左侧时最终
    // 顺序是 [selection, expand, ...leaf]，都在右侧时是 [...leaf, expand,
    // selection]；真实渲染时用 selectionColumnCalcIndex/expandColumnCalcIndex/
    // leafColumnCalcOffset 三个派生下标取用结果，不依赖固定的数组结构假设。
    const fixedCalcColumns = track<ColumnDef<T>[]>(() => {
        let result = [...leafColumns.value];
        if (showExpandColumnComputed.value) {
            const col: ColumnDef<T> = { key: '__expand__', fixed: expandCellFixed };
            result = expandCellFixed === 'right' ? [...result, col] : [col, ...result];
        }
        if (showSelectionColumn.value) {
            const col: ColumnDef<T> = { key: '__selection__', fixed: rowSelectionProp.value?.fixed };
            result = rowSelectionProp.value?.fixed === 'right' ? [...result, col] : [col, ...result];
        }
        return result;
    });
    const selectionColumnCalcIndex = track<number>(() => {
        if (!showSelectionColumn.value) return -1;
        return rowSelectionProp.value?.fixed === 'right' ? fixedCalcColumns.value.length - 1 : 0;
    });
    const expandColumnCalcIndex = track<number>(() => {
        if (!showExpandColumnComputed.value) return -1;
        if (expandCellFixed === 'right') {
            return showSelectionColumn.value && rowSelectionProp.value?.fixed === 'right' ? fixedCalcColumns.value.length - 2 : fixedCalcColumns.value.length - 1;
        }
        return showSelectionColumn.value && rowSelectionProp.value?.fixed !== 'right' ? 1 : 0;
    });
    /** leafColumns 下标 → fixedCalcColumns 下标的换算偏移，仅在选择列/展开列
     * 都不是 right 固定（即都插在数组开头）时有意义——right 固定场景下
     * leafColumns 本身就是 fixedCalcColumns 的前缀，偏移量为 0。 */
    const leafColumnCalcOffset = track<number>(() => {
        let offset = 0;
        if (showExpandColumnComputed.value && expandCellFixed !== 'right') offset += 1;
        if (showSelectionColumn.value && rowSelectionProp.value?.fixed !== 'right') offset += 1;
        return offset;
    });

    // 固定列偏移量计算：Semi 的做法是给固定列单元格手动写 style.left/right
    // （不是纯 CSS position:sticky 一步到位），偏移量是"同侧固定列的实测宽度
    // 累加"——不能用声明的 column.width，因为实际渲染宽度可能因 padding/
    // 内容溢出/用户拖拽调整过而与声明值不同。用 <th> 的 ref 收集真实测量值，
    // 在 leafColumns 结构变化或列宽调整后重新测量一次；不用 ResizeObserver
    // 逐列监听（管理成本高，且列宽变化本身不改变 <th> 尺寸只改变 left/right，
    // 观察 <th> 尺寸不会形成响应式循环，但没有必要为此维护 N 个 observer 实例）。
    // 选择列/展开列的 <th> 也标记 lotus-table-header-cell 纳入同一次测量，
    // 保证下标与 fixedCalcColumns 一致（DOM 渲染顺序：选择列 → 展开列 →
    // 各叶子列，和 fixedCalcColumns 拼接顺序一致）。
    let theadNode: HTMLElement | null = null;
    // 实测列宽是「写进去」的量（不是纯派生），必须用可写的 Tracked 容器承载；
    // 读取方（fixedOffsets）读它的 .value 即可建立依赖。
    const measuredWidths = track<number[]>([]);

    function remeasureColumnWidths() {
        const thead = untrack(() => theadNode);
        if (!thead) return;
        const cells = thead.querySelectorAll<HTMLElement>('th.lotus-table-header-cell');
        const widths = Array.from(cells).map((cell) => cell.offsetWidth);
        measuredWidths.value = widths;
    }

    effect(() => {
        void leafColumns.value;
        void state.value.columnWidths;
        queueMicrotask(remeasureColumnWidths);
    });

    const fixedOffsets = track<FixedOffsets>(() => calcFixedOffsets(fixedCalcColumns.value, measuredWidths.value));
    const tableHasFixedColumns = track<boolean>(() => hasFixedColumns(fixedCalcColumns.value));

    /** index 是 leafColumns 下标（真实数据列），内部自动加上选择列/展开列
     * 占用的偏移量换算成 fixedCalcColumns 下标。 */
    function fixedCellStyle(index: number): Record<string, any> | undefined {
        if (!tableHasFixedColumns.value) return undefined;
        const calcIndex = index + leafColumnCalcOffset.value;
        const left = fixedOffsets.value.left[calcIndex];
        const right = fixedOffsets.value.right[calcIndex];
        if (left !== null && left !== undefined) return { position: 'sticky', left: `${left}px`, zIndex: 2 };
        if (right !== null && right !== undefined) return { position: 'sticky', right: `${right}px`, zIndex: 2 };
        return undefined;
    }

    /** 选择列/展开列自身的固定定位样式，直接用各自在 fixedCalcColumns 里的
     * 固定下标（selectionColumnCalcIndex/expandColumnCalcIndex）。 */
    function specialFixedCellStyle(calcIndex: number): Record<string, any> | undefined {
        if (!tableHasFixedColumns.value || calcIndex < 0) return undefined;
        const left = fixedOffsets.value.left[calcIndex];
        const right = fixedOffsets.value.right[calcIndex];
        if (left !== null && left !== undefined) return { position: 'sticky', left: `${left}px`, zIndex: 2 };
        if (right !== null && right !== undefined) return { position: 'sticky', right: `${right}px`, zIndex: 2 };
        return undefined;
    }

    function specialFixedCellClass(calcIndex: number): string {
        if (!tableHasFixedColumns.value || calcIndex < 0) return '';
        const col = fixedCalcColumns.value[calcIndex];
        if (!col) return '';
        const isLastLeftFixed = (col.fixed === 'left' || col.fixed === true)
            && fixedCalcColumns.value[calcIndex + 1]?.fixed !== 'left' && fixedCalcColumns.value[calcIndex + 1]?.fixed !== true;
        const isFirstRightFixed = col.fixed === 'right'
            && fixedCalcColumns.value[calcIndex - 1]?.fixed !== 'right';
        return [
            (col.fixed === 'left' || col.fixed === true || col.fixed === 'right') ? 'lotus-table-cell-fixed' : '',
            isLastLeftFixed ? 'lotus-table-cell-fixed-left-last' : '',
            isFirstRightFixed ? 'lotus-table-cell-fixed-right-first' : '',
        ].filter(Boolean).join(' ');
    }

    // 列宽调整：拖拽手柄在最后一个叶子列单元格右边界注入，pointer 事件序列
    // 里只在 pointerdown 时读取起始宽度快照，move 阶段用 deltaX 换算（不逐帧
    // 重新测量 DOM），松开时触发用户的 onResizeStop 回调——对齐 Semi
    // ResizableProps 的三段回调时机（Start/中途多次 onResize/Stop 各一次）。
    let resizingColumnKey: string | null = null;
    let resizingStartX = 0;
    let resizingStartWidth = 0;

    function columnWidth(col: ColumnDef<T>, index: number): number | undefined {
        const key = getColumnKey(col, index);
        return state.value.columnWidths[key] ?? col.width;
    }

    function canResizeColumn(col: ColumnDef<T>): boolean {
        return !!resizable && col.resize !== false && typeof (col.width ?? columnWidth(col, leafColumns.value.indexOf(col))) === 'number';
    }

    function handleResizeStart(e: PointerEvent, col: ColumnDef<T>, index: number) {
        e.preventDefault();
        e.stopPropagation();
        const key = getColumnKey(col, index);
        const startWidth = columnWidth(col, index) ?? 100;
        resizingColumnKey = key;
        resizingStartX = e.clientX;
        resizingStartWidth = startWidth;
        (e.target as HTMLElement).setPointerCapture(e.pointerId);
        const resizeOpts = typeof resizable === 'object' ? resizable : undefined;
        resizeOpts?.onResizeStart?.({ ...col, width: startWidth });
    }

    function handleResizeMove(e: PointerEvent, col: ColumnDef<T>, index: number) {
        if (resizingColumnKey === null) return;
        const key = getColumnKey(col, index);
        const deltaX = e.clientX - resizingStartX;
        const width = foundation.resizeColumn(key, resizingStartWidth, deltaX, col.minWidth, col.maxWidth);
        const resizeOpts = typeof resizable === 'object' ? resizable : undefined;
        resizeOpts?.onResize?.({ ...col, width });
    }

    function handleResizeEnd(e: PointerEvent, col: ColumnDef<T>, index: number) {
        if (resizingColumnKey === null) return;
        resizingColumnKey = null;
        const key = getColumnKey(col, index);
        const width = untrack(() => state.value).columnWidths[key] ?? col.width;
        const resizeOpts = typeof resizable === 'object' ? resizable : undefined;
        resizeOpts?.onResizeStop?.({ ...col, width });
    }

    function fixedCellClass(index: number): string {
        return specialFixedCellClass(index + leafColumnCalcOffset.value);
    }

    const processed = track<T[]>(() => {
        const filtered = filterData(dataSourceProp.value, leafColumns.value, state.value.filterState);
        return sortData(filtered, leafColumns.value, state.value.sortState);
    });
    // groupBy 只重排数据（同组聚在一起），分页按重排后的整体顺序切——一页内
    // 可能只含某个组的一部分，忠实对齐 Semi getCurrentPageData 的真实行为
    // （分组不改变分页粒度，是打平后再切页，不是"每组独立占若干整页"）。
    const groupedResult = track(() => groupDataSource(processed.value, groupByProp.value, (r, i) => foundation.resolveKey(r, i)));
    const pageResult = track<{ pageData: T[]; total: number }>(() => {
        const source = groupedResult.value.dataSource;
        if (!paginationOpts.value) return { pageData: source, total: source.length };
        const start = (state.value.currentPage - 1) * state.value.pageSize;
        return { pageData: source.slice(start, start + state.value.pageSize), total: source.length };
    });
    const flatRows = track<FlatRow<T>[]>(() => {
        const flattenMembers = (members: T[]) =>
            flattenRows(members, {
                rowKey: (r, i) => foundation.resolveKey(r, i),
                childrenKey: childrenRecordName,
                expandedRowKeys: state.value.expandedRowKeys,
                hasExpandedRowRender,
                keepDOM,
            });
        if (!groupByProp.value) return flattenMembers(pageResult.value.pageData);
        // 分页只切了本页的数据，但分组信息（groups 里存的是全量成员 key）来自
        // groupedResult——按本页出现过的 key 交集限定每组成员，保证「组标题只
        // 在该组至少有一条数据落在本页时才出现」。
        const pageKeys = new Set(pageResult.value.pageData.map((r, i) => foundation.resolveKey(r, i)));
        const limitedGroups = new Map<string, Set<string>>();
        groupedResult.value.groups.forEach((memberKeys, groupKey) => {
            const limited = new Set([...memberKeys].filter((k) => pageKeys.has(k)));
            if (limited.size > 0) limitedGroups.set(groupKey, limited);
        });
        const limitedGroupKeys = groupedResult.value.groupKeys.filter((k) => limitedGroups.has(k));
        return flattenGroupedRows(
            { groupKeys: limitedGroupKeys, groups: limitedGroups, dataSource: pageResult.value.pageData },
            (r, i) => foundation.resolveKey(r, i),
            { expandedRowKeys: state.value.expandedRowKeys, flattenMembers },
        );
    });

    // 虚拟滚动仅在声明了固定高度（scroll.y）时生效，对齐 Semi 用 scroll.y 驱动
    // 虚拟滚动容器高度的设计。itemSize 为函数（可变行高）时不再要求「没有
    // expandedRowRender」——每行高度本就按需查询，展开内容行可以声明自己
    // 的真实高度（对齐 Semi VirtualizeItemSizeRow.expandedRow 语义）；
    // itemSize 为定长 number 时继续保留原先的限制（固定行高假设与任意
    // 高度的展开内容冲突）。
    const isVirtualized = track<boolean>(() => {
        const v = virtualizeProp.value;
        return !!v && scroll?.y !== undefined && (typeof v.itemSize === 'function' || !hasExpandedRowRender);
    });
    const isVariableVirtualized = track<boolean>(() => isVirtualized.value && typeof virtualizeProp.value!.itemSize === 'function');
    const virtualScrollTop = track<number>(0);
    let lastVirtualScrollTop = 0;
    let scrollNode: HTMLElement | null = null;
    function handleVirtualScroll(event: Event) {
        const scrollTop = (event.target as HTMLElement).scrollTop;
        const scrollDirection = scrollTop >= lastVirtualScrollTop ? 'forward' : 'backward';
        lastVirtualScrollTop = scrollTop;
        virtualizeProp.value?.onScroll?.({ scrollDirection, scrollOffset: scrollTop, scrollUpdateWasRequested: false });
        untrack(() => { virtualScrollTop.value = scrollTop; });
    }

    /** 对齐 Semi itemSize(index, row) 签名：把 FlatRow 的 isGroupSection/
     * isExpandedContent 映射成 sectionRow/expandedRow 上下文。 */
    function getVariableItemHeight(index: number): number {
        const row = flatRows.value[index];
        const fn = virtualizeProp.value!.itemSize as (index: number, row: { sectionRow?: boolean; expandedRow?: boolean }) => number;
        return fn(index, { sectionRow: row?.isGroupSection, expandedRow: row?.isExpandedContent });
    }

    const variablePrefixHeights = track<number[]>(() => {
        if (!isVariableVirtualized.value) return [0];
        return buildPrefixHeights(flatRows.value.length, getVariableItemHeight);
    });

    // getVirtualizedListRef：lotus 虚拟滚动是自研的，没有 react-window 那样
    // 的第三方 List 实例可以透传给用户，改为提供同语义（scrollTo/scrollToItem）
    // 的句柄——scrollToItem 用固定行高纯计算换算目标 scrollTop，不需要 DOM
    // 测量（对齐 calcVirtualRange 本身"容器高度/滚动位置由调用方采样传入"
    // 的设计，calcScrollToItemTop 同样只依赖传入的数值，不碰 DOM）。
    effect(() => {
        if (!isVirtualized.value || !getVirtualizedListRef) return;
        const containerHeight = typeof scroll!.y === 'number' ? scroll!.y : parseFloat(String(scroll!.y));
        const prefixHeights = variablePrefixHeights.value;
        untrack(() => getVirtualizedListRef({
            scrollTo: (offset: number) => {
                if (scrollNode) scrollNode.scrollTop = offset;
            },
            scrollToItem: (index: number, align: 'auto' | 'smart' | 'center' | 'end' | 'start' = 'auto') => {
                if (!scrollNode) return;
                const target = isVariableVirtualized.value
                    ? calcVariableScrollToItemTop(index, prefixHeights, { containerHeight, scrollTop: scrollNode.scrollTop, align })
                    : calcScrollToItemTop(index, {
                        itemCount: flatRows.value.length,
                        itemHeight: virtualizeProp.value!.itemSize as number,
                        containerHeight,
                        scrollTop: scrollNode.scrollTop,
                        align,
                    });
                scrollNode.scrollTop = target;
            },
        }));
    });
    const virtualRange = track(() => {
        if (!isVirtualized.value) return null;
        const containerHeight = typeof scroll!.y === 'number' ? scroll!.y : parseFloat(String(scroll!.y));
        if (isVariableVirtualized.value) {
            return calcVariableVirtualRange(variablePrefixHeights.value, {
                itemCount: flatRows.value.length,
                containerHeight,
                scrollTop: virtualScrollTop.value,
            });
        }
        return calcVirtualRange({
            itemCount: flatRows.value.length,
            itemHeight: virtualizeProp.value!.itemSize as number,
            containerHeight,
            scrollTop: virtualScrollTop.value,
        });
    });
    const visibleFlatRows = track<FlatRow<T>[]>(() => {
        if (!virtualRange.value) return flatRows.value;
        return flatRows.value.slice(virtualRange.value.startIndex, virtualRange.value.endIndex + 1);
    });
    /** 末尾占位行高度：总高度减去「已渲染区间结束位置」的像素偏移，可变
     * 行高场景直接查前缀和（不依赖等高假设），定长场景退化为原先的乘法。 */
    const virtualTrailingSpacerHeight = track<number>(() => {
        if (!virtualRange.value) return 0;
        const renderedEnd = isVariableVirtualized.value
            ? variablePrefixHeights.value[virtualRange.value.endIndex + 1] ?? virtualRange.value.totalHeight
            : virtualRange.value.offsetY + (virtualRange.value.endIndex - virtualRange.value.startIndex + 1) * (virtualizeProp.value!.itemSize as number);
        return Math.max(0, virtualRange.value.totalHeight - renderedEnd);
    });

    const disabledKeys = track<Set<string>>(() => {
        const rowSelection = rowSelectionProp.value;
        if (!rowSelection?.getCheckboxProps) return new Set<string>();
        const set = new Set<string>();
        const source = dataSourceProp.value;
        for (let i = 0; i < source.length; i++) {
            const r = source[i]!;
            if (rowSelection.getCheckboxProps(r)?.disabled) set.add(foundation.resolveKey(r, i));
        }
        return set;
    });

    // useFullRender 场景下 render 第 4 参数携带的 selection/indentText（对齐
    // Semi RenderOptions）：lotus rowSelection/展开缩进默认渲染在各自独立的
    // 列上，这里额外提供等价节点供想把它们嵌入某个数据列内部的自定义 render
    // 使用。
    function renderSelectionNodeFor(record: T, key: string): any {
        const rowSelection = rowSelectionProp.value;
        if (!rowSelection || disabledKeys.value.has(key)) return null;
        const checked = state.value.selectedRowKeys.has(key);
        // 注意：这里不能写成 `track(() => ...)`——本函数是在 resolvedCellsByRow
        // 这个派生值的计算过程中被调用的，在派生计算内部再创建派生值会挂到
        // 错误的 owner block 上（且每次重算都会泄漏一个新派生值）。节点本身
        // 随 resolvedCellsByRow 重算而重新生成，静态勾选态即可。
        const originNode = (
            <Checkbox
                checked={checked}
                indeterminate={state.value.halfSelectedRowKeys.has(key)}
                onChange={(checked: boolean) => handleRowToggle(record, 0, checked)}
                aria-label={locale.value.Table.selectRow}
            />
        );
        return rowSelection.renderCell ? rowSelection.renderCell(checked, record, 0, originNode) : originNode;
    }

    function renderIndentTextNodeFor(level: number): any {
        if (level <= 0) return null;
        return <span style={{ display: 'inline-block', width: `${level * indentSize}px` }} />;
    }

    // rowSpan 只在「相邻的真实数据行」之间生效，展开内容行（isExpandedContent）
    // 不参与列结构，用 null 占位保持下标与 visibleFlatRows 对齐，resolveRowSpans
    // 只喂真实数据行进去、按原下标写回结果矩阵。
    const resolvedCellsByRow = track<(ResolvedCell[] | undefined)[]>(() => {
        const dataFlatRows: T[] = [];
        const dataFlatIndexes: number[] = [];
        const dataFlatLevels: number[] = [];
        visibleFlatRows.value.forEach((flat, i) => {
            if (!flat.isExpandedContent && !flat.isGroupSection) {
                dataFlatRows.push(flat.record);
                dataFlatIndexes.push(i);
                dataFlatLevels.push(flat.level);
            }
        });
        const resolved = resolveRowSpans(dataFlatRows, leafColumns.value, (record: T, col: ColumnDef<T>, rowIndex: number) => {
            if (!col.render) return getCellValue(record, col.dataIndex);
            const key = foundation.resolveKey(record, rowIndex);
            const level = dataFlatLevels[rowIndex] ?? 0;
            const options = col.useFullRender
                ? { expandIcon: undefined, isHovering: false, selection: renderSelectionNodeFor(record, key), indentText: renderIndentTextNodeFor(level) }
                : { expandIcon: undefined, isHovering: false };
            return col.render(getCellValue(record, col.dataIndex), record, 0, options);
        });
        const byRow: (ResolvedCell[] | undefined)[] = new Array(visibleFlatRows.value.length).fill(undefined);
        dataFlatIndexes.forEach((rowIndex, i) => { byRow[rowIndex] = resolved[i]; });
        return byRow;
    });

    /** 行 key → 当前行渲染数据（行数据 + 已解析单元格）的派生映射。
     * Ripple 的子组件 props 只在挂载时求值一次，keyed @for 复用同一 key 的
     * 实例时不会拿到新的行数据——子组件必须按 key 反查这张表，才能在展开
     * （keepDOM 的 displayNone 变化）、筛选、数据源变化后拿到最新行内容。 */
    const rowDataByKey = track(() => {
        const map = new Map<string, { flat: FlatRow<T>; cells: ResolvedCell[] | undefined }>();
        const cells = resolvedCellsByRow.value;
        visibleFlatRows.value.forEach((flat, i) => {
            map.set(flat.key, { flat, cells: cells[i] });
        });
        return map;
    });

    const allSelectedStatus = track<{ allChecked: boolean; hasSelectable: boolean }>(() => {
        const visibleKeys = pageResult.value.pageData.map((r, i) => foundation.resolveKey(r, i));
        return calcAllSelectedStatus(visibleKeys, disabledKeys.value, state.value.selectedRowKeys);
    });

    function fireChange() {
        onChange?.({ ...foundation.getChangeInfo(), pagination: { currentPage: untrack(() => state.value).currentPage, pageSize: untrack(() => state.value).pageSize } });
    }

    function handleSortClick(col: ColumnDef<T>, index: number) {
        if (!col.sorter) return;
        foundation.handleSortClick(getColumnKey(col, index));
        fireChange();
    }

    function collectSelectedRows(keys: Set<string>): T[] {
        const rows: T[] = [];
        function walk(list: T[]) {
            for (let i = 0; i < list.length; i++) {
                const r = list[i]!;
                if (keys.has(foundation.resolveKey(r, i))) rows.push(r);
                const children = (r as any)[childrenRecordName];
                if (children) walk(children);
            }
        }
        walk(dataSourceProp.value);
        return rows;
    }

    function handleRowToggle(record: T, index: number, checked: boolean) {
        const result = foundation.toggleRow(record, index, checked, dataSourceProp.value, isSelectionControlled.value);
        const rows = collectSelectedRows(result.selectedRowKeys);
        rowSelectionProp.value?.onSelect?.(record, checked, rows);
        rowSelectionProp.value?.onChange?.(Array.from(result.selectedRowKeys), rows);
    }

    function handleToggleAll(checked: boolean) {
        const next = foundation.toggleAllRows(pageResult.value.pageData, checked, isSelectionControlled.value, disabledKeys.value);
        const rows = collectSelectedRows(next);
        rowSelectionProp.value?.onSelectAll?.(checked, rows);
        rowSelectionProp.value?.onChange?.(Array.from(next), rows);
    }

    function handleExpandToggle(key: string, record: T) {
        const next = foundation.toggleExpand(key, isExpandControlled.value);
        const expanded = next.has(key);
        onExpand?.(expanded, record);
        onExpandedRowsChange?.(Array.from(next));
    }

    function handleGroupToggle(groupKey: string) {
        const next = foundation.toggleExpand(groupKey, isExpandControlled.value || isGroupExpandControlled.value);
        const expanded = next.has(groupKey);
        onExpand?.(expanded, { groupKey } as any);
        onExpandedRowsChange?.(Array.from(next));
    }

    function openFilter(columnKey: string, col: ColumnDef<T>) {
        openFilterKey.value = columnKey;
        draftFilterValues.value = untrack(() => state.value).filterState[columnKey] ?? [];
    }

    function toggleFilterDraft(value: string | number | boolean) {
        const multiple = true;
        if (draftFilterValues.value.includes(value)) {
            draftFilterValues.value = draftFilterValues.value.filter((v) => v !== value);
        } else {
            draftFilterValues.value = multiple ? [...draftFilterValues.value, value] : [value];
        }
    }

    function confirmFilter(columnKey: string) {
        const current = untrack(() => state.value).filterState;
        const nextFilterState = { ...current, [columnKey]: draftFilterValues.value };
        state.value = { ...untrack(() => state.value), filterState: nextFilterState, currentPage: 1 };
        openFilterKey.value = null;
        fireChange();
    }

    function resetFilter(columnKey: string) {
        draftFilterValues.value = [];
        const current = untrack(() => state.value).filterState;
        const nextFilterState = { ...current, [columnKey]: [] };
        state.value = { ...untrack(() => state.value), filterState: nextFilterState, currentPage: 1 };
        openFilterKey.value = null;
        fireChange();
    }

    function handlePageChange(page: number) {
        foundation.setCurrentPage(page);
        fireChange();
    }

    function handlePageSizeChange(size: number) {
        foundation.setPageSize(size);
        fireChange();
    }

    const classes = track<string>(() =>
        [
            'lotus-table-wrapper',
            bordered ? 'lotus-table-bordered' : '',
            `lotus-table-size-${size}`,
            className ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    const showPaginationBottom = track<boolean>(() => !!paginationOpts.value && (paginationOpts.value.position ?? 'bottom') !== 'top');
    const showPaginationTop = track<boolean>(() => !!paginationOpts.value && (paginationOpts.value.position === 'top' || paginationOpts.value.position === 'both'));

    // `<style>` 必须是根元素的兄弟节点（而不是嵌在根元素内部）：tsrx 的 scoped
    // style 是「兄弟作用域」语义——style 块只给它所在层级的其它子树打上作用域
    // hash，嵌在根元素里的话根元素自己拿不到 hash，于是 .lotus-table-wrapper /
    // .lotus-table-bordered / .lotus-table-size-* 这些「根元素身上的 class」
    // 规则会静默失效。对齐 Switch/Pagination/Select 的写法。
    <>
    <div id={id} class={classes.value} style={style} aria-label={ariaLabel}>
        @if (title) {
            <div class="lotus-table-title">{title()}</div>
        }

        @if (showPaginationTop.value) {
            <div class="lotus-table-pagination lotus-table-pagination-top">
                @if (renderPagination) {
                    <span style="display:contents">{renderPagination({ ...(paginationOpts.value ?? {}), position: 'top', total: pageResult.value.total, currentPage: state.value.currentPage, pageSize: state.value.pageSize })}</span>
                } @else {
                    <Pagination
                        {...(paginationOpts.value ?? {})}
                        total={track(() => pageResult.value.total)}
                        currentPage={track(() => state.value.currentPage)}
                        pageSize={track(() => state.value.pageSize)}
                        onPageChange={handlePageChange}
                        onPageSizeChange={handlePageSizeChange}
                    />
                }
            </div>
        }

        <div
            class="lotus-table-scroll"
            style={{
                ...(scroll?.x ? { overflowX: 'auto' } : {}),
                ...(scroll?.y !== undefined
                    ? { overflowY: 'auto', maxHeight: typeof scroll.y === 'number' ? `${scroll.y}px` : scroll.y }
                    : {}),
            }}
            onScroll={isVirtualized.value ? handleVirtualScroll : undefined}
            ref={(node: HTMLElement | null) => { scrollNode = node; }}
        >
            <table class={['lotus-table', resizable ? 'lotus-table-resizable' : ''].filter(Boolean).join(' ')} role="treegrid" style={scroll?.x ? { minWidth: typeof scroll.x === 'number' ? `${scroll.x}px` : scroll.x } : undefined}>
                <thead
                    role="rowgroup"
                    class={['lotus-table-thead', sticky ? 'lotus-table-thead-sticky' : '', !showHeader ? 'lotus-table-thead-hidden' : ''].filter(Boolean).join(' ')}
                    style={
                        scroll?.y !== undefined
                            ? { position: 'sticky', top: 0, zIndex: 1 }
                            : sticky ? { position: 'sticky', top: `${typeof sticky === 'object' ? (sticky.top ?? 0) : 0}px`, zIndex: 2 } : undefined
                    }
                    ref={(node: HTMLElement | null) => { theadNode = node; if (node) queueMicrotask(remeasureColumnWidths); }}
                >
                    @for (const row of headerRows.value; index rowIndex) {
                        <tr role="row" {...(onHeaderRow ? onHeaderRow(leafColumns.value, rowIndex) : {})}>
                            @if (showSelectionColumn.value && row === headerRows.value[0]) {
                                <th
                                    class={['lotus-table-cell', 'lotus-table-header-cell', 'lotus-table-selection-cell', specialFixedCellClass(selectionColumnCalcIndex.value), rowSelectionProp.value?.className ?? ''].filter(Boolean).join(' ')}
                                    rowSpan={headerRowCount.value}
                                    style={{
                                        ...(rowSelectionProp.value?.width !== undefined ? { width: `${rowSelectionProp.value.width}px` } : {}),
                                        ...specialFixedCellStyle(selectionColumnCalcIndex.value),
                                    }}
                                >
                                    @if (rowSelectionProp.value?.title !== undefined) {
                                        <>{rowSelectionProp.value.title}</>
                                    } @else if (allSelectedStatus.value.hasSelectable && !rowSelectionProp.value?.renderCell) {
                                        <Checkbox
                                            checked={track(() => allSelectedStatus.value.allChecked)}
                                            indeterminate={track(() => !allSelectedStatus.value.allChecked && state.value.selectedRowKeys.size > 0)}
                                            disabled={track(() => !!rowSelectionProp.value?.disabled)}
                                            onChange={handleToggleAll}
                                            aria-label={locale.value.Table.selectAll}
                                        />
                                    } @else if (allSelectedStatus.value.hasSelectable && rowSelectionProp.value?.renderCell) {
                                        <>{rowSelectionProp.value.renderCell(allSelectedStatus.value.allChecked, undefined as any, -1, (
                                            <Checkbox
                                                checked={track(() => allSelectedStatus.value.allChecked)}
                                                indeterminate={track(() => !allSelectedStatus.value.allChecked && state.value.selectedRowKeys.size > 0)}
                                                disabled={track(() => !!rowSelectionProp.value?.disabled)}
                                                onChange={handleToggleAll}
                                                aria-label={locale.value.Table.selectAll}
                                            />
                                        ))}</>
                                    }
                                </th>
                            }
                            @if (showExpandColumnComputed.value && expandCellFixed !== 'right' && row === headerRows.value[0]) {
                                <th
                                    class={['lotus-table-cell', 'lotus-table-header-cell', 'lotus-table-expand-cell', specialFixedCellClass(expandColumnCalcIndex.value)].filter(Boolean).join(' ')}
                                    rowSpan={headerRowCount.value}
                                    style={specialFixedCellStyle(expandColumnCalcIndex.value)}
                                ></th>
                            }
                            @for (const cell of row) {
                                <th
                                    {...omitStyleClassClick(cell.column.onHeaderCell?.(leafColumns.value.indexOf(cell.column)))}
                                    class={['lotus-table-cell', 'lotus-table-header-cell', cell.column.align ? `lotus-table-align-${cell.column.align}` : '', cell.column.className ?? '', cell.isLeaf ? fixedCellClass(leafColumns.value.indexOf(cell.column)) : '', cell.column.onHeaderCell?.(leafColumns.value.indexOf(cell.column))?.className ?? ''].filter(Boolean).join(' ')}
                                    role="columnheader"
                                    colSpan={cell.colSpan > 1 ? cell.colSpan : undefined}
                                    rowSpan={cell.rowSpan > 1 ? cell.rowSpan : undefined}
                                    style={{
                                        ...headerStyle,
                                        ...(cell.isLeaf ? columnWidth(cell.column, leafColumns.value.indexOf(cell.column)) : cell.column.width) !== undefined
                                            ? { width: `${cell.isLeaf ? columnWidth(cell.column, leafColumns.value.indexOf(cell.column)) : cell.column.width}px` }
                                            : {},
                                        ...(cell.isLeaf ? fixedCellStyle(leafColumns.value.indexOf(cell.column)) : {}),
                                        ...cell.column.onHeaderCell?.(leafColumns.value.indexOf(cell.column))?.style,
                                    }}
                                    onClick={(e: MouseEvent) => cell.column.onHeaderCell?.(leafColumns.value.indexOf(cell.column))?.onClick?.(e)}
                                >
                                    @if (cell.isLeaf && cell.column.sorter) {
                                        <span
                                            class="lotus-table-header-sortable"
                                            tabIndex={0}
                                            role="button"
                                            onClick={() => handleSortClick(cell.column, leafColumns.value.indexOf(cell.column))}
                                            onKeyDown={(e: KeyboardEvent) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); handleSortClick(cell.column, leafColumns.value.indexOf(cell.column)); } }}
                                        >
                                            <span>{cell.column.title}</span>
                                            <SortIcon order={track(() => state.value.sortState[getColumnKey(cell.column, leafColumns.value.indexOf(cell.column))] ?? false)} />
                                        </span>
                                    } @else {
                                        <span>{cell.column.title}</span>
                                    }
                                    @if (cell.isLeaf && cell.column.filters) {
                                        <Popover
                                            trigger="custom"
                                            visible={track(() => openFilterKey.value === getColumnKey(cell.column, leafColumns.value.indexOf(cell.column)))}
                                            onVisibleChange={(v: boolean) => { if (!v) openFilterKey.value = null; }}
                                            content={
                                                <div class="lotus-table-filter-menu">
                                                    <ul class="lotus-table-filter-list">
                                                        @for (const opt of cell.column.filters ?? []; key String(opt.value)) {
                                                            <li class="lotus-table-filter-item">
                                                                <Checkbox checked={track(() => draftFilterValues.value.includes(opt.value))} onChange={() => toggleFilterDraft(opt.value)}>
                                                                    {opt.text}
                                                                </Checkbox>
                                                            </li>
                                                        }
                                                    </ul>
                                                    <div class="lotus-table-filter-footer">
                                                        <button type="button" class="lotus-table-filter-btn" onClick={() => resetFilter(getColumnKey(cell.column, leafColumns.value.indexOf(cell.column)))}>{locale.value.Table.filterReset}</button>
                                                        <button type="button" class="lotus-table-filter-btn lotus-table-filter-btn-primary" onClick={() => confirmFilter(getColumnKey(cell.column, leafColumns.value.indexOf(cell.column)))}>{locale.value.Table.filterConfirm}</button>
                                                    </div>
                                                </div>
                                            }
                                        >
                                            <span
                                                class="lotus-table-filter-trigger"
                                                tabIndex={0}
                                                role="button"
                                                aria-label={locale.value.Table.filterLabel}
                                                onClick={() => openFilter(getColumnKey(cell.column, leafColumns.value.indexOf(cell.column)), cell.column)}
                                            >
                                                <IconFilter />
                                            </span>
                                        </Popover>
                                    }
                                    @if (cell.isLeaf && canResizeColumn(cell.column)) {
                                        <span
                                            class="lotus-table-resize-handle"
                                            onPointerDown={(e: PointerEvent) => handleResizeStart(e, cell.column, leafColumns.value.indexOf(cell.column))}
                                            onPointerMove={(e: PointerEvent) => handleResizeMove(e, cell.column, leafColumns.value.indexOf(cell.column))}
                                            onPointerUp={(e: PointerEvent) => handleResizeEnd(e, cell.column, leafColumns.value.indexOf(cell.column))}
                                        ></span>
                                    }
                                </th>
                            }
                            @if (showExpandColumnComputed.value && expandCellFixed === 'right' && row === headerRows.value[0]) {
                                <th
                                    class={['lotus-table-cell', 'lotus-table-header-cell', 'lotus-table-expand-cell', specialFixedCellClass(expandColumnCalcIndex.value)].filter(Boolean).join(' ')}
                                    rowSpan={headerRowCount.value}
                                    style={specialFixedCellStyle(expandColumnCalcIndex.value)}
                                ></th>
                            }
                        </tr>
                    }
                </thead>
                <tbody role="rowgroup" class="lotus-table-tbody" ref={(node: HTMLElement | null) => { tbodyNode = node; }}>
                    @if (loading) {
                        <tr>
                            <td class="lotus-table-loading-cell" colSpan={leafColumns.value.length + (showSelectionColumn.value ? 1 : 0) + (showExpandColumnComputed.value ? 1 : 0)}>
                                <Spin spinning={true} />
                            </td>
                        </tr>
                    } @else {
                        <>
                        @if (flatRows.value.length === 0) {
                            <tr>
                                <td class="lotus-table-empty-cell" colSpan={leafColumns.value.length + (showSelectionColumn.value ? 1 : 0) + (showExpandColumnComputed.value ? 1 : 0)}>
                                    {empty ?? <Empty title={locale.value.Table.emptyTitle} />}
                                </td>
                            </tr>
                        }
                        @if (virtualRange.value && virtualRange.value.offsetY > 0) {
                            <tr class="lotus-table-virtual-spacer" aria-hidden="true" style={{ height: `${virtualRange.value.offsetY}px` }}><td colSpan={leafColumns.value.length + (showSelectionColumn.value ? 1 : 0) + (showExpandColumnComputed.value ? 1 : 0)} /></tr>
                        }
                        @for (const flat of visibleFlatRows.value; index rowIdx; key flat.key) {
                            <TableRow
                                flat={track(() => rowDataByKey.value.get(flat.key)?.flat ?? flat)}
                                size={size}
                                bordered={bordered}
                                rowHeight={track(() => (isVariableVirtualized.value ? getVariableItemHeight((virtualRange.value?.startIndex ?? 0) + rowIdx) : undefined))}
                                bodyRowEl={BodyRowEl}
                                bodyCellEl={BodyCellEl}
                                leafColumns={leafColumns}
                                resolvedCells={track(() => rowDataByKey.value.get(flat.key)?.cells)}
                                rowSelection={rowSelectionProp}
                                showSelectionColumn={showSelectionColumn}
                                selectionCellClass={track(() => specialFixedCellClass(selectionColumnCalcIndex.value))}
                                selectionCellStyle={track(() => specialFixedCellStyle(selectionColumnCalcIndex.value))}
                                showExpandColumn={showExpandColumnComputed}
                                expandCellFixedSide={expandCellFixed}
                                expandCellClass={track(() => specialFixedCellClass(expandColumnCalcIndex.value))}
                                expandCellStyle={track(() => specialFixedCellStyle(expandColumnCalcIndex.value))}
                                hasExpandedRowRender={hasExpandedRowRender}
                                rowExpandable={rowExpandable}
                                expandedRowRender={expandedRowRender}
                                expandRowByClick={expandRowByClick}
                                selected={track(() => state.value.selectedRowKeys.has(flat.key))}
                                halfSelected={track(() => state.value.halfSelectedRowKeys.has(flat.key))}
                                disabled={track(() => disabledKeys.value.has(flat.key))}
                                expanded={track(() => state.value.expandedRowKeys.has(flat.key))}
                                onRow={onRow}
                                onRowToggle={handleRowToggle}
                                onExpandToggle={handleExpandToggle}
                                fixedCellStyle={fixedCellStyle}
                                fixedCellClass={fixedCellClass}
                                indentSize={indentSize}
                                onRowHover={rowSpanHover ? handleRowHover : undefined}
                                renderGroupSection={renderGroupSection}
                                onGroupedRow={onGroupedRow as any}
                                clickGroupedRowToExpand={clickGroupedRowToExpand}
                                groupExpanded={track(() => flat.groupKey !== undefined && state.value.expandedRowKeys.has(flat.groupKey))}
                                onGroupToggle={handleGroupToggle}
                            />
                        }
                        @if (virtualTrailingSpacerHeight.value > 0) {
                            <tr
                                class="lotus-table-virtual-spacer"
                                aria-hidden="true"
                                style={{ height: `${virtualTrailingSpacerHeight.value}px` }}
                            ><td colSpan={leafColumns.value.length + (showSelectionColumn.value ? 1 : 0) + (showExpandColumnComputed.value ? 1 : 0)} /></tr>
                        }
                        </>
                    }
                </tbody>
            </table>
        </div>

        @if (footer) {
            <div class="lotus-table-footer">{footer()}</div>
        }

        @if (showPaginationBottom.value) {
            <div class="lotus-table-pagination lotus-table-pagination-bottom">
                @if (renderPagination) {
                    <span style="display:contents">{renderPagination({ ...(paginationOpts.value ?? {}), position: 'bottom', total: pageResult.value.total, currentPage: state.value.currentPage, pageSize: state.value.pageSize })}</span>
                } @else {
                    <Pagination
                        {...(paginationOpts.value ?? {})}
                        total={track(() => pageResult.value.total)}
                        currentPage={track(() => state.value.currentPage)}
                        pageSize={track(() => state.value.pageSize)}
                        onPageChange={handlePageChange}
                        onPageSizeChange={handlePageSizeChange}
                    />
                }
            </div>
        }
    </div>

    <style>
        .lotus-table-wrapper {
            display: flex;
            flex-direction: column;
            gap: 12px;
            color: var(--lotus-color-text-0);
            font-size: var(--lotus-font-body-size);
        }

        .lotus-table-title {
            font-weight: 600;
        }

        .lotus-table-scroll {
            width: 100%;
        }

        .lotus-table {
            width: 100%;
            border-collapse: collapse;
            table-layout: auto;
        }

        .lotus-table-resizable {
            table-layout: fixed;
        }

        .lotus-table-cell {
            padding: 12px 16px;
            text-align: start;
            border-bottom: 1px solid var(--lotus-color-border);
            box-sizing: border-box;
        }

        .lotus-table-size-middle .lotus-table-cell {
            padding: 8px 16px;
        }

        .lotus-table-size-small .lotus-table-cell {
            padding: 4px 12px;
        }

        .lotus-table-bordered .lotus-table-cell {
            border-inline-end: 1px solid var(--lotus-color-border);
        }

        .lotus-table-bordered .lotus-table-cell:last-child {
            border-inline-end: none;
        }

        .lotus-table-header-cell {
            position: relative;
            background: var(--lotus-color-fill-0);
            font-weight: 600;
            color: var(--lotus-color-text-1);
            white-space: nowrap;
        }

        .lotus-table-resize-handle {
            position: absolute;
            top: 0;
            right: -4px;
            bottom: 0;
            width: 8px;
            cursor: col-resize;
            touch-action: none;
            z-index: 1;
        }

        .lotus-table-resize-handle:hover,
        .lotus-table-resize-handle:active {
            background: var(--lotus-color-primary);
            opacity: 0.4;
        }

        .lotus-table-thead-hidden {
            display: none;
        }

        .lotus-table-thead-sticky {
            z-index: 2;
        }

        .lotus-table-thead-sticky .lotus-table-header-cell {
            background: var(--lotus-color-bg-1);
        }

        .lotus-table-align-left { text-align: left; }
        .lotus-table-align-center { text-align: center; }
        .lotus-table-align-right { text-align: right; }

        .lotus-table-header-sortable {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            cursor: pointer;
            user-select: none;
        }

        .lotus-table-filter-trigger {
            display: inline-flex;
            align-items: center;
            margin-inline-start: 6px;
            cursor: pointer;
            color: var(--lotus-color-text-3);
        }

        .lotus-table-filter-trigger:hover {
            color: var(--lotus-color-primary);
        }

        .lotus-table-virtual-spacer > td {
            padding: 0;
            border: none;
        }

        .lotus-table-selection-cell,
        .lotus-table-expand-cell {
            width: 1%;
            white-space: nowrap;
        }

        .lotus-table-loading-cell,
        .lotus-table-empty-cell {
            text-align: center;
            padding: 40px 16px;
        }

        .lotus-table-pagination {
            display: flex;
            justify-content: flex-end;
        }

        .lotus-table-footer {
            padding: 12px 16px;
            border-top: 1px solid var(--lotus-color-border);
        }

        .lotus-table-filter-menu {
            display: flex;
            flex-direction: column;
            min-width: 160px;
        }

        .lotus-table-filter-list {
            list-style: none;
            margin: 0;
            padding: 8px;
            max-height: 200px;
            overflow-y: auto;
        }

        .lotus-table-filter-item {
            padding: 4px 8px;
            border-radius: var(--lotus-border-radius-small);
            cursor: pointer;
        }

        .lotus-table-filter-item:hover {
            background: var(--lotus-color-fill-0);
        }

        .lotus-table-filter-footer {
            display: flex;
            justify-content: flex-end;
            gap: 8px;
            padding: 8px;
            border-top: 1px solid var(--lotus-color-border);
        }

        .lotus-table-filter-btn {
            padding: 4px 12px;
            border: 1px solid var(--lotus-color-border);
            border-radius: var(--lotus-border-radius-small);
            background: var(--lotus-color-bg-1);
            cursor: pointer;
            font-size: var(--lotus-font-label-size);
        }

        .lotus-table-filter-btn-primary {
            background: var(--lotus-color-primary);
            border-color: var(--lotus-color-primary);
            color: #ffffff;
        }

        .lotus-table-cell-fixed {
            background: var(--lotus-color-bg-1);
        }

        .lotus-table-header-cell.lotus-table-cell-fixed {
            background: var(--lotus-color-fill-0);
        }

        .lotus-table-cell-fixed-left-last {
            box-shadow: 4px 0 8px -4px rgba(0, 0, 0, 0.12);
        }

        .lotus-table-cell-fixed-right-first {
            box-shadow: -4px 0 8px -4px rgba(0, 0, 0, 0.12);
        }
    </style>
    </>
}
