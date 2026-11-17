import { track, effect, untrack } from 'ripple';
import {
    computePageList,
    getTotalPageNumber,
    computeCurrentPageAfterPageSizeChange,
    clampCurrentPage,
    computeRestPageLists,
    type PageListItem,
} from '@lotus/foundation/navigation/pagination';
import { Select } from '../../input/select/index.tsrx';
import { Popover } from '../../show/popover/index.tsrx';
import { IconChevronLeft, IconChevronRight } from '@lotus/icons';
import type { FloatingPosition } from '@lotus/foundation/base/floating-position';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type PaginationSize = 'default' | 'small';

export interface PaginationProps {
    total: MaybeTracked<number>;
    pageSize?: MaybeTracked<number>;
    currentPage?: MaybeTracked<number>;
    defaultCurrentPage?: number;
    pageSizeOpts?: number[];
    showSizeChanger?: boolean;
    showQuickJumper?: boolean;
    showTotal?: boolean | ((total: number, range: [number, number]) => any);
    size?: PaginationSize;
    disabled?: MaybeTracked<boolean>;
    preventPageChangeOnPageSizeChange?: boolean;
    /** 自定义上一页按钮文案，替换默认图标。 */
    prevText?: any;
    /** 自定义下一页按钮文案，替换默认图标。 */
    nextText?: any;
    /** 只有一页时整个组件不渲染（与 showSizeChanger 同时使用时不生效，对齐 Semi）。 */
    hideOnSinglePage?: boolean;
    /** 省略号 hover 展开的完整页码列表 Popover 层级。 */
    popoverZIndex?: number;
    /** 省略号 hover 展开的完整页码列表 Popover 弹出方向。 */
    popoverPosition?: FloatingPosition;
    /** size="small" 模式下是否用"当前页/总页数"的紧凑文本替换数字按钮列表，
     * hover 时弹出 Popover 页码选择列表（对齐 Semi renderSmallPage）。 */
    hoverShowPageSelect?: boolean;
    onChange?: (currentPage: number, pageSize: number) => void;
    onPageChange?: (currentPage: number) => void;
    onPageSizeChange?: (pageSize: number) => void;
    style?: Record<string, any>;
    class?: string;
    'aria-label'?: string;
}

const DEFAULT_PAGE_SIZE_OPTS = [10, 20, 40, 100];

/**
 * Pagination：省略号截断算法（computePageList）纯函数自研，对齐 Semi
 * 的分支逻辑但重写实现。快速跳转用原生 input + keydown 监听（Input 组件
 * 无 onEnterPress 封装），pageSize 选择器复用已有的 Select 组件。
 */
export function Pagination({
    total: totalProp,
    pageSize: pageSizeProp,
    currentPage: currentPageProp,
    defaultCurrentPage = 1,
    pageSizeOpts = DEFAULT_PAGE_SIZE_OPTS,
    showSizeChanger = false,
    showQuickJumper = false,
    showTotal = false,
    size = 'default',
    disabled: disabledProp = false,
    preventPageChangeOnPageSizeChange = false,
    prevText,
    nextText,
    hideOnSinglePage = false,
    popoverZIndex,
    popoverPosition,
    hoverShowPageSelect = false,
    onChange,
    onPageChange,
    onPageSizeChange,
    style,
    class: className,
    'aria-label': ariaLabel,
}: PaginationProps) @{
    const total = track(() => resolveProp(totalProp));
    const disabled = track(() => !!resolveProp(disabledProp));
    const currentPageExt = track(() => resolveProp(currentPageProp));
    const pageSizeExt = track(() => resolveProp(pageSizeProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const isControlled = currentPageProp !== undefined;
    const pageSize = track<number>(untrack(() => pageSizeExt.value) ?? pageSizeOpts[0] ?? 10);
    const state = track<number>(defaultCurrentPage);
    const jumpInputValue = track<string>('');

    effect(() => {
        const ext = pageSizeExt.value;
        if (ext === undefined) return;
        if (untrack(() => pageSize.value) === ext) return;
        untrack(() => { pageSize.value = ext; });
    });

    const displayCurrentPage = track<number>(() => {
        const raw = isControlled ? currentPageExt.value! : state.value;
        return clampCurrentPage(raw, getTotalPageNumber(total.value, pageSize.value));
    });

    const totalPageNum = track<number>(() => getTotalPageNumber(total.value, pageSize.value));
    const pageList = track<PageListItem[]>(() => computePageList(displayCurrentPage.value, totalPageNum.value).pageList);
    const restPageLists = track(() => computeRestPageLists(displayCurrentPage.value, totalPageNum.value));
    // pageList 内最多出现两个 '...'——第一个对应左侧省略号（restLeftPageList），
    // 第二个对应右侧省略号（restRightPageList），用首次出现的索引区分两者。
    const firstEllipsisIndex = track<number>(() => pageList.value.indexOf('...'));

    // 上一页/下一页箭头是方向性图标——图标库只有 LTR 默认朝向一套，RTL 下
    // "下一页"在阅读顺序上应该指向左边，需要水平镜像（对齐 Semi 一手来源
    // semi-foundation/pagination/rtl.scss 的 transform: scaleX(-1) 方案）。
    const rtlIconStyle = track<Record<string, any> | undefined>(() => (locale.value.dir === 'rtl' ? { transform: 'scaleX(-1)' } : undefined));

    function updatePage(target: number) {
        const clamped = clampCurrentPage(target, untrack(() => totalPageNum.value));
        if (clamped === untrack(() => displayCurrentPage.value)) return;
        if (!isControlled) state.value = clamped;
        onPageChange?.(clamped);
        onChange?.(clamped, untrack(() => pageSize.value));
    }

    function goPage(item: PageListItem) {
        if (item === '...') return;
        updatePage(item);
    }

    function goPrev() {
        updatePage(untrack(() => displayCurrentPage.value) - 1);
    }

    function goNext() {
        updatePage(untrack(() => displayCurrentPage.value) + 1);
    }

    function handlePageSizeChange(value: any) {
        const newPageSize = Number(value);
        const oldPageSize = untrack(() => pageSize.value);
        pageSize.value = newPageSize;
        onPageSizeChange?.(newPageSize);

        const current = untrack(() => displayCurrentPage.value);
        const newCurrentPage = preventPageChangeOnPageSizeChange
            ? current
            : clampCurrentPage(computeCurrentPageAfterPageSizeChange(current, oldPageSize, newPageSize), getTotalPageNumber(total.value, newPageSize));

        if (!isControlled) state.value = newCurrentPage;
        if (newCurrentPage !== current) onPageChange?.(newCurrentPage);
        onChange?.(newCurrentPage, newPageSize);
    }

    function handleJumpKeyDown(event: KeyboardEvent) {
        if (event.key !== 'Enter') return;
        const target = untrack(() => jumpInputValue.value);
        const parsed = parseInt(target, 10);
        if (!Number.isNaN(parsed)) {
            updatePage(parsed);
        }
        jumpInputValue.value = '';
    }

    const classes = track<string>(() =>
        [
            'lotus-pagination',
            `lotus-pagination-size-${size}`,
            disabled.value ? 'lotus-pagination-disabled' : '',
            className ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    const rangeText = track<any>(() => {
        if (!showTotal) return null;
        const start = (displayCurrentPage.value - 1) * pageSize.value + 1;
        const end = Math.min(displayCurrentPage.value * pageSize.value, total.value);
        if (typeof showTotal === 'function') return showTotal(total.value, [start, end]);
        return locale.value.Pagination.total(total.value);
    });

    // 只有一页时整个组件不渲染；与 showSizeChanger 同时使用时不生效（对齐 Semi：
    // 否则用户没有入口切换 pageSize 把总页数变多）。
    const shouldRender = track<boolean>(() => !(hideOnSinglePage && totalPageNum.value < 2 && !showSizeChanger));

    // hoverShowPageSelect：size="small" 专属的紧凑布局，用"当前页/总页数"文本
    // 替换数字按钮列表，hover 弹出全部页码的 Popover 选择列表（对齐 Semi
    // renderSmallPage/renderSmallPageSelect）。
    const useSmallLayout = track<boolean>(() => size === 'small' && hoverShowPageSelect && !disabled.value);
    const allPageNumbers = track<number[]>(() => Array.from({ length: totalPageNum.value }, (_, i) => i + 1));

    <>
        @if (shouldRender.value) {
        <div class={classes.value} style={style} aria-label={ariaLabel} role="navigation">
            @if (rangeText.value) {
                <div class="lotus-pagination-total">{rangeText.value}</div>
            }

            <button
                type="button"
                class="lotus-pagination-item lotus-pagination-prev"
                disabled={disabled.value || displayCurrentPage.value <= 1}
                aria-label={locale.value.Pagination.prevPage}
                onClick={goPrev}
            >
                @if (prevText != null) {
                    <span style="display:contents">{prevText}</span>
                } @else {
                    <IconChevronLeft style={rtlIconStyle} />
                }
            </button>

            @if (size === 'small' && hoverShowPageSelect) {
                @if (useSmallLayout.value) {
                    <Popover
                        trigger="hover"
                        position={popoverPosition ?? 'top'}
                        zIndex={popoverZIndex}
                        content={
                            <div class="lotus-pagination-rest-list" role="list">
                                @for (const pageNum of allPageNumbers.value; key pageNum) {
                                    <div role="listitem" class="lotus-pagination-rest-item" aria-label={String(pageNum)} onClick={() => updatePage(pageNum)}>{pageNum}</div>
                                }
                            </div>
                        }
                    >
                        <div class="lotus-pagination-item lotus-pagination-item-small">{displayCurrentPage.value}/{totalPageNum.value}</div>
                    </Popover>
                } @else {
                    <div class="lotus-pagination-item lotus-pagination-item-small">{displayCurrentPage.value}/{totalPageNum.value}</div>
                }
            } @else {
            @for (const item of pageList.value; index i) {
                <>
                    @if (item === '...') {
                        <Popover
                            trigger="hover"
                            position={popoverPosition ?? 'top'}
                            zIndex={popoverZIndex}
                            condition={track(() => !disabled.value)}
                            content={
                                <div class="lotus-pagination-rest-list" role="list">
                                    @for (const restPage of (i === firstEllipsisIndex.value ? restPageLists.value.restLeftPageList : restPageLists.value.restRightPageList); key restPage) {
                                        <div role="listitem" class="lotus-pagination-rest-item" aria-label={String(restPage)} onClick={() => updatePage(restPage)}>{restPage}</div>
                                    }
                                </div>
                            }
                        >
                            <span class="lotus-pagination-item lotus-pagination-ellipsis">...</span>
                        </Popover>
                    } @if (item !== '...') {
                        <button
                            type="button"
                            class={item === displayCurrentPage.value ? 'lotus-pagination-item lotus-pagination-item-active' : 'lotus-pagination-item'}
                            disabled={disabled.value}
                            aria-current={item === displayCurrentPage.value ? 'page' : undefined}
                            aria-label={locale.value.Pagination.pageLabel(item)}
                            onClick={() => goPage(item)}
                        >
                            {item}
                        </button>
                    }
                </>
            }
            }

            <button
                type="button"
                class="lotus-pagination-item lotus-pagination-next"
                disabled={disabled.value || displayCurrentPage.value >= totalPageNum.value}
                aria-label={locale.value.Pagination.nextPage}
                onClick={goNext}
            >
                @if (nextText != null) {
                    <span style="display:contents">{nextText}</span>
                } @else {
                    <IconChevronRight style={rtlIconStyle} />
                }
            </button>

            @if (showSizeChanger) {
                <Select
                    class="lotus-pagination-size-changer"
                    size={size === 'small' ? 'small' : 'default'}
                    value={pageSize}
                    disabled={disabled}
                    optionList={pageSizeOpts.map((opt) => ({ value: opt, label: locale.value.Pagination.perPage(opt) }))}
                    onChange={handlePageSizeChange}
                    aria-label={locale.value.Pagination.pageSizeLabel}
                />
            }

            @if (showQuickJumper) {
                <div class="lotus-pagination-quick-jumper">
                    <span>{locale.value.Pagination.jumpTo}</span>
                    <input
                        type="text"
                        inputmode="numeric"
                        class="lotus-pagination-quick-jumper-input"
                        disabled={disabled.value}
                        value={jumpInputValue.value}
                        aria-label={locale.value.Pagination.jumpToPageLabel}
                        onInput={(event: Event) => { jumpInputValue.value = (event.target as HTMLInputElement).value; }}
                        onKeyDown={handleJumpKeyDown}
                    />
                    <span>{locale.value.Pagination.page}</span>
                </div>
            }
        </div>
        }

        <style>
            .lotus-pagination {
                display: flex;
                align-items: center;
                gap: var(--lotus-spacing-tight);
                flex-wrap: wrap;
            }

            .lotus-pagination-disabled {
                opacity: 0.5;
                pointer-events: none;
            }

            .lotus-pagination-total {
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-1);
                margin-inline-end: var(--lotus-spacing-tight);
            }

            .lotus-pagination-item {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                min-width: var(--lotus-height-control-small);
                height: var(--lotus-height-control-small);
                padding: 0 6px;
                border: none;
                border-radius: var(--lotus-border-radius-small);
                background: transparent;
                color: var(--lotus-color-text-0);
                font-size: var(--lotus-font-body-size);
                cursor: pointer;
            }

            .lotus-pagination-size-small .lotus-pagination-item {
                min-width: 22px;
                height: 22px;
                font-size: var(--lotus-font-label-size);
            }

            .lotus-pagination-item-small {
                min-width: 40px;
                padding: 0 8px;
                cursor: default;
            }

            .lotus-pagination-item:hover:not(:disabled) {
                background: var(--lotus-color-fill-0);
            }

            .lotus-pagination-item:disabled {
                color: var(--lotus-color-disabled-text);
                cursor: not-allowed;
            }

            .lotus-pagination-item-active {
                background: var(--lotus-color-primary);
                color: #ffffff;
            }

            .lotus-pagination-item-active:hover:not(:disabled) {
                background: var(--lotus-color-primary-hover);
            }

            .lotus-pagination-ellipsis {
                cursor: default;
            }

            .lotus-pagination-rest-list {
                display: flex;
                flex-direction: column;
                gap: 2px;
                max-height: 160px;
                overflow-y: auto;
                min-width: 78px;
            }

            .lotus-pagination-rest-item {
                display: flex;
                align-items: center;
                justify-content: center;
                height: 32px;
                padding: 0 8px;
                border-radius: var(--lotus-border-radius-small);
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-0);
                cursor: pointer;
            }

            .lotus-pagination-rest-item:hover {
                background: var(--lotus-color-fill-0);
            }

            .lotus-pagination :global(.lotus-pagination-size-changer) {
                width: 110px;
                flex-shrink: 0;
            }

            .lotus-pagination-quick-jumper {
                display: flex;
                align-items: center;
                gap: 6px;
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-1);
                flex-shrink: 0;
            }

            .lotus-pagination-quick-jumper-input {
                width: 40px;
                height: var(--lotus-height-control-small);
                padding: 0 6px;
                border: var(--lotus-border-width-control) solid var(--lotus-color-border);
                border-radius: var(--lotus-border-radius-small);
                text-align: center;
                font-family: var(--lotus-font-family);
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-0);
                background: var(--lotus-color-bg-1);
            }

            .lotus-pagination-quick-jumper-input:focus {
                outline: none;
                border-color: var(--lotus-color-primary);
            }
        </style>
    </>
}
