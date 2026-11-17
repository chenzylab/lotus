import { track, effect, untrack } from 'ripple';
import {
    findNearestIndex,
    getScrollTopForIndex,
    calcCycledListLayout,
    normalizeIndex,
    type ScrollListItemData,
} from '@lotus/foundation/show/scroll-list';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { ScrollListItemData };
export type ScrollItemMode = 'normal' | 'wheel';

export interface ScrollItemProps<T = any> {
    list?: MaybeTracked<ScrollListItemData<T>[]>;
    mode?: ScrollItemMode;
    cycled?: boolean;
    selectedIndex?: MaybeTracked<number>;
    onSelect?: (data: ScrollListItemData<T> & { index: number }) => void;
    type?: string | number;
    itemHeight?: number;
    /** 选中项的文本变换（对齐 Semi transform），列表项数据里的 transform 优先。 */
    transform?: (value: T, text?: string) => string;
    /** 选中/键盘切换时是否平滑滚动到目标项。 */
    motion?: boolean;
    style?: Record<string, any>;
    class?: string;
    'aria-label'?: string;
}

const DEFAULT_ITEM_HEIGHT = 36;
const SELECT_DEBOUNCE_MS = 34;

export function ScrollItem({
    list: listProp = [],
    mode = 'wheel',
    cycled = false,
    selectedIndex: selectedIndexProp = 0,
    onSelect,
    itemHeight = DEFAULT_ITEM_HEIGHT,
    transform,
    motion = true,
    style,
    class: className,
    'aria-label': ariaLabel,
}: ScrollItemProps) @{
    // 父级常按选中值重算出内容相同的新数组；结构相等时复用旧引用，避免列表重渲染打断平滑滚动
    let prevList: ScrollListItemData[] = [];
    const list = track(() => {
        const next = resolveProp(listProp) ?? [];
        const same = next.length === prevList.length
            && next.every((item, i) => item.value === prevList[i]!.value && item.text === prevList[i]!.text && !!item.disabled === !!prevList[i]!.disabled);
        if (!same) prevList = next;
        return prevList;
    });
    const selectedIndex = track(() => resolveProp(selectedIndexProp));
    const containerHeight = track<number>(0);
    const cycledLayout = track(() => cycled ? calcCycledListLayout(list.value.length, itemHeight, containerHeight.value) : { prependCount: 0, appendCount: 0 });

    const renderedItems = track<ScrollListItemData[]>(() => {
        if (!cycled || list.value.length === 0) return list.value;
        const { prependCount, appendCount } = cycledLayout.value;
        const copies: ScrollListItemData[] = [];
        for (let c = -prependCount; c <= appendCount; c++) {
            copies.push(...list.value);
        }
        return copies;
    });

    const baseOffset = track<number>(() => {
        if (!cycled || list.value.length === 0) return 0;
        return cycledLayout.value.prependCount * list.value.length;
    });

    let containerNode: HTMLElement | null = null;
    let selectTimer: ReturnType<typeof setTimeout> | null = null;
    // 程序化平滑滚动的目标 scrollTop：滚动途中末段事件稀疏会让防抖误提交中间项，抵达目标前忽略
    let programmaticTop: number | null = null;
    const lastSelectedIndex = track<number>(untrack(() => selectedIndex.value));

    /**
     * ResizeObserver 必须绑定在"尺寸不受自身渲染内容影响"的稳定外层容器上
     * （高度由父级 flex 布局决定），不能绑定在滚动列表 <ul> 本身——cycled 模式
     * 下 <ul> 的内容（item 数量）由 containerHeight 算出的 cycledLayout 决定，
     * 若 ResizeObserver 也观察 <ul>，会形成
     * containerHeight → cycledLayout → renderedItems（DOM 变化）→ ResizeObserver
     * 触发 → containerHeight → ... 的响应式死循环，页面卡死。
     */
    function handleWrapperRef(node: HTMLElement | null) {
        if (!node || typeof ResizeObserver === 'undefined') return;
        const observer = new ResizeObserver((entries) => {
            const entry = entries[0];
            if (!entry) return;
            const height = Math.round(entry.contentRect.height);
            if (height !== untrack(() => containerHeight.value)) containerHeight.value = height;
        });
        observer.observe(node);
        return () => observer.disconnect();
    }

    function handleListRef(node: HTMLElement | null) {
        if (!node) return;
        containerNode = node;
        return () => { containerNode = null; };
    }

    function commitSelection(renderedIndex: number) {
        const dataIndex = normalizeIndex(renderedIndex - untrack(() => baseOffset.value), list.value.length);
        if (dataIndex < 0) return;
        const item = list.value[dataIndex];
        if (!item || item.disabled) return;
        if (dataIndex !== untrack(() => lastSelectedIndex.value)) {
            untrack(() => { lastSelectedIndex.value = dataIndex; });
            onSelect?.({ ...item, index: dataIndex });
        }
    }

    function itemText(item: ScrollListItemData | undefined, selected: boolean): string {
        const text = item?.text ?? String(item?.value ?? '');
        if (!item || !selected) return text;
        const fn = typeof item.transform === 'function' ? item.transform : transform;
        return fn ? fn(item.value, item.text) : text;
    }

    function scrollToRenderedIndex(renderedIndex: number, smooth: boolean = true) {
        const node = containerNode;
        if (!node) return;
        const height = untrack(() => containerHeight.value);
        // <ul> 首尾各有 (height-itemHeight)/2 的 padding（见 CSS），让首/尾项也能真正
        // 滚到视觉中心；scrollTop 坐标系相应整体偏移了这个 padding 量。
        const padding = Math.max((height - itemHeight) / 2, 0);
        const targetTop = getScrollTopForIndex(renderedIndex, itemHeight, height) + padding;
        if (smooth && motion && typeof node.scrollTo === 'function') {
            // 已在目标位置不会产生 scroll 事件，无需标记
            const maxTop = node.scrollHeight - node.clientHeight;
            programmaticTop = Math.abs(node.scrollTop - Math.min(targetTop, maxTop)) > 1 ? targetTop : null;
            node.scrollTo({ top: targetTop, behavior: 'smooth' });
        } else {
            node.scrollTop = targetTop;
        }
    }

    function handleScroll() {
        const node = containerNode;
        const height = untrack(() => containerHeight.value);
        if (!node || height === 0) return;
        if (selectTimer) clearTimeout(selectTimer);
        if (programmaticTop !== null) {
            const maxTop = node.scrollHeight - node.clientHeight;
            if (Math.abs(node.scrollTop - Math.min(programmaticTop, maxTop)) > 1) return;
            programmaticTop = null;
            return;
        }
        selectTimer = setTimeout(() => {
            const padding = Math.max((height - itemHeight) / 2, 0);
            const nearest = findNearestIndex(untrack(() => renderedItems.value), itemHeight, node.scrollTop - padding, height);
            if (nearest < 0) return;
            commitSelection(nearest);
        }, SELECT_DEBOUNCE_MS);
    }

    // 用户中途接管滚动（滚轮/触摸/按下滚动条）时放弃程序化滚动标记，恢复正常防抖选择
    function releaseProgrammatic() {
        programmaticTop = null;
    }

    function handleScrollEnd() {
        if (programmaticTop === null) return;
        programmaticTop = null;
        handleScroll();
    }

    function handleItemClick(renderedIndex: number) {
        const item = untrack(() => renderedItems.value)[renderedIndex];
        if (!item || item.disabled) return;
        scrollToRenderedIndex(renderedIndex);
        commitSelection(renderedIndex);
    }

    // 键盘：上下方向键选上/下一个可用项（cycled 时首尾相接），Home/End 跳到首/尾可用项
    function handleKeyDown(event: KeyboardEvent) {
        const items = list.value;
        const n = items.length;
        if (n === 0) return;
        const current = untrack(() => lastSelectedIndex.value);
        const find = (start: number, step: number) => {
            for (let k = 0, i = start; k < n; k++, i += step) {
                const idx = cycled ? normalizeIndex(i, n) : i;
                if (idx < 0 || idx >= n) return -1;
                if (!items[idx]!.disabled) return idx;
            }
            return -1;
        };
        let next = -1;
        if (event.key === 'ArrowDown') next = find(current + 1, 1);
        else if (event.key === 'ArrowUp') next = find(current - 1, -1);
        else if (event.key === 'Home') next = find(0, 1);
        else if (event.key === 'End') next = find(n - 1, -1);
        else return;
        event.preventDefault();
        if (next < 0 || next === current) return;
        const renderedIndex = untrack(() => baseOffset.value) + next;
        scrollToRenderedIndex(renderedIndex);
        commitSelection(renderedIndex);
    }

    const hasPositioned = track<boolean>(false);
    effect(() => {
        if (containerHeight.value === 0 || !containerNode) return;
        const targetRenderedIndex = baseOffset.value + selectedIndex.value;
        if (!untrack(() => hasPositioned.value)) {
            untrack(() => { hasPositioned.value = true; lastSelectedIndex.value = selectedIndex.value; });
            scrollToRenderedIndex(targetRenderedIndex, false);
        } else if (selectedIndex.value !== untrack(() => lastSelectedIndex.value)) {
            untrack(() => { lastSelectedIndex.value = selectedIndex.value; });
            scrollToRenderedIndex(targetRenderedIndex, false);
        }
    });

    const classes = track<string>(() =>
        ['lotus-scroll-item', `lotus-scroll-item-${mode}`, className ?? ''].filter(Boolean).join(' '),
    );

    // 首尾各留白 (containerHeight-itemHeight)/2，让首/尾项也能真正滚到视觉中心
    // （对齐 Semi 的 ::before 留白手法，这里用 padding 直接实现）。
    const listPadding = track<number>(() => Math.max((containerHeight.value - itemHeight) / 2, 0));

    <>
        <div class={classes.value} style={style} ref={handleWrapperRef}>
            @if (mode === 'wheel') {
                <div class="lotus-scroll-item-selector" style={{ height: `${itemHeight}px` }} />
            }
            <ul
                class="lotus-scroll-item-list"
                role="listbox"
                aria-multiselectable="false"
                aria-label={ariaLabel}
                tabIndex={0}
                onKeyDown={handleKeyDown}
                style={{ height: `${Math.max(containerHeight.value - listPadding.value * 2, 0)}px`, paddingTop: `${listPadding.value}px`, paddingBottom: `${listPadding.value}px` }}
                onScroll={handleScroll}
                onScrollEnd={handleScrollEnd}
                onWheel={releaseProgrammatic}
                onTouchStart={releaseProgrammatic}
                onPointerDown={releaseProgrammatic}
                ref={handleListRef}
            >
                @for (const item of renderedItems.value; index i) {
                    <li
                        class={[
                            'lotus-scroll-item-option',
                            normalizeIndex(i - baseOffset.value, list.value.length) === lastSelectedIndex.value ? 'lotus-scroll-item-option-selected' : '',
                            item?.disabled ? 'lotus-scroll-item-option-disabled' : '',
                        ].filter(Boolean).join(' ')}
                        role="option"
                        aria-selected={normalizeIndex(i - baseOffset.value, list.value.length) === lastSelectedIndex.value}
                        aria-disabled={item?.disabled}
                        style={{ height: `${itemHeight}px` }}
                        onClick={() => handleItemClick(i)}
                    >
                        {itemText(item, normalizeIndex(i - baseOffset.value, list.value.length) === lastSelectedIndex.value)}
                    </li>
                }
            </ul>
        </div>

        <style>
            .lotus-scroll-item {
                position: relative;
                flex: 1;
                min-width: 0;
                min-height: 0;
                height: 100%;
                overflow: hidden;
            }

            .lotus-scroll-item-selector {
                position: absolute;
                inset-inline: 0;
                top: 50%;
                transform: translateY(-50%);
                border-top: 1px solid var(--lotus-color-border);
                border-bottom: 1px solid var(--lotus-color-border);
                pointer-events: none;
                z-index: 1;
            }

            .lotus-scroll-item-list:focus {
                outline: none;
            }

            .lotus-scroll-item-list:focus-visible {
                outline: 2px solid var(--lotus-color-primary);
                outline-offset: -2px;
            }

            .lotus-scroll-item-list {
                height: 100%;
                margin: 0;
                padding: 0;
                list-style: none;
                overflow-y: auto;
            }

            /**
             * 故意不用 CSS scroll-snap：浏览器原生吸附行为会和 JS 驱动的
             * findNearestIndex + scrollTop/scrollTo 程序化定位互相竞争
             * （两套独立的"吸附到哪一项"计算逻辑，坐标系细节不完全一致，
             * 会导致 JS 刚设置的目标位置被浏览器 snap 行为悄悄纠偏），
             * 吸附完全交给 JS 侧的 scroll 事件防抖判定实现（对齐调研到
             * 的 Semi 原始实现思路：没有使用 CSS scroll-snap）。
             */

            .lotus-scroll-item-option {
                display: flex;
                align-items: center;
                justify-content: center;
                box-sizing: border-box;
                cursor: pointer;
                color: var(--lotus-color-text-1);
                font-size: var(--lotus-font-body-size);
            }

            .lotus-scroll-item-option-selected {
                color: var(--lotus-color-primary);
                font-weight: 600;
            }

            .lotus-scroll-item-option-disabled {
                color: var(--lotus-color-text-3);
                cursor: not-allowed;
            }
        </style>
    </>
}
