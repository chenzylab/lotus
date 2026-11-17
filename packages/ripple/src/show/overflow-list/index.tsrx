import { track, effect, untrack } from 'ripple';
import {
    layoutOverflowList,
    estimateMaxRenderCount,
    computeScrollOverflow,
    type OverflowListCollapseFrom,
    type OverflowListRenderMode,
} from '@lotus/foundation/show/overflow-list';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { OverflowListCollapseFrom, OverflowListRenderMode };

export interface OverflowListProps<T = any> {
    items?: MaybeTracked<T[]>;
    /** 项的 key：字段名或函数，默认取 item.key（scroll 模式下 items 必须带 key）。 */
    itemKey?: string | ((item: T, index: number) => string | number);
    visibleItemRenderer?: (item: T, index: number) => any;
    /** collapse 模式收到溢出项数组；scroll 模式收到 `[开头溢出项, 末尾溢出项]`，返回 `[开头节点, 末尾节点]`。 */
    overflowRenderer?: (overflowItems: any) => any;
    /** 渲染模式：collapse 按宽度折叠，scroll 横向滚动并用 IntersectionObserver 计算两侧溢出。 */
    renderMode?: OverflowListRenderMode;
    /** scroll 模式下项可见比例达到多少算可见。 */
    threshold?: number;
    /** scroll 模式滚动容器的 class。 */
    wrapperClassName?: string;
    /** scroll 模式滚动容器的样式。 */
    wrapperStyle?: Record<string, any>;
    /** scroll 模式两侧溢出节点的位置：both 分列两侧，start 都在前，end 都在后。 */
    overflowRenderDirection?: 'both' | 'start' | 'end';
    /** scroll 模式下项可见性变化时的原始 IntersectionObserverEntry，按 key 索引。 */
    onIntersect?: (res: Record<string, IntersectionObserverEntry>) => void;
    /** scroll 模式下各项可见状态变化回调。 */
    onVisibleStateChange?: (visibleState: Map<string, boolean>) => void;
    onOverflow?: (overflowItems: T[]) => void;
    collapseFrom?: OverflowListCollapseFrom;
    minVisibleItems?: number;
    style?: Record<string, any>;
    class?: string;
    'aria-label'?: string;
}

function resolveKey(itemKey: OverflowListProps['itemKey'], item: any, index: number): string | number {
    if (typeof itemKey === 'function') return itemKey(item, index);
    return item?.[itemKey ?? 'key'] ?? index;
}

export function OverflowList({
    items: itemsProp = [],
    itemKey: itemKeyProp,
    visibleItemRenderer,
    overflowRenderer,
    onOverflow,
    collapseFrom = 'end',
    minVisibleItems = 0,
    renderMode = 'collapse',
    threshold = 0.75,
    wrapperClassName,
    wrapperStyle,
    overflowRenderDirection = 'both',
    onIntersect,
    onVisibleStateChange,
    style,
    class: className,
    'aria-label': ariaLabel,
}: OverflowListProps) @{
    const items = track(() => resolveProp(itemsProp));
    const itemKey = (item: any, index: number) => resolveKey(itemKeyProp, item, index);
    const isScroll = renderMode === 'scroll';
    const containerWidth = track<number>(0);
    const overflowWidth = track<number>(0);
    const itemSizes = track<Map<string | number, number>>(new Map());

    const renderKeys = track<(string | number)[]>(() => {
        const maxCount = estimateMaxRenderCount(containerWidth.value, items.value.length);
        return items.value.slice(0, maxCount).map((item, i) => itemKey(item, i));
    });

    const allMeasured = track<boolean>(() => {
        if (renderKeys.value.length === 0) return items.value.length === 0;
        return renderKeys.value.every((key) => itemSizes.value.has(key));
    });

    const layout = track(() => {
        if (!allMeasured.value) return { visible: [] as any[], overflow: [] as any[] };
        const sizes = items.value.map((item, i) => itemSizes.value.get(itemKey(item, i)) ?? 0);
        const availableWidth = Math.max(containerWidth.value - overflowWidth.value, 0);
        return layoutOverflowList(items.value, sizes, availableWidth, collapseFrom, minVisibleItems);
    });

    const prevOverflowLength = track<number>(-1);
    effect(() => {
        if (isScroll || !allMeasured.value) return;
        const overflowItems = layout.value.overflow;
        if (overflowItems.length !== untrack(() => prevOverflowLength.value)) {
            untrack(() => { prevOverflowLength.value = overflowItems.length; });
            onOverflow?.(overflowItems);
        }
    });

    // scroll 模式：IntersectionObserver 观测滚动容器内的每一项，算出两侧溢出
    const visibleState = track<Map<string, boolean>>(new Map());
    const scrollOverflow = track<[any[], any[]]>([[], []]);
    const scroller = track<HTMLElement | null>(null);
    let scrollItemNodes = new Map<string, HTMLElement>();

    effect(() => {
        if (!isScroll) return;
        const root = scroller.value;
        const list = items.value;
        if (!root || typeof IntersectionObserver === 'undefined') return;
        const keys = list.map((item, i) => String(itemKey(item, i)));
        visibleState.value = new Map();
        const observer = new IntersectionObserver((entries) => {
            const next = new Map(untrack(() => visibleState.value));
            const res: Record<string, IntersectionObserverEntry> = {};
            for (const entry of entries) {
                const key = (entry.target as HTMLElement).dataset.scrollkey ?? '';
                res[key] = entry;
                next.set(key, entry.isIntersecting);
            }
            visibleState.value = next;
            const overflow = computeScrollOverflow(list, keys, next);
            // 没有可见项时结果不可靠，沿用上一次的溢出项
            if (overflow) scrollOverflow.value = overflow;
            if (onVisibleStateChange) onVisibleStateChange(next);
            if (onIntersect) onIntersect(res);
        }, { root, threshold });
        // 等本轮渲染把各项 ref 写进 scrollItemNodes 后再观测
        queueMicrotask(() => {
            for (const key of keys) {
                const node = scrollItemNodes.get(key);
                if (node) observer.observe(node);
            }
        });
        return () => observer.disconnect();
    });

    function handleScrollItemRef(key: string, node: HTMLElement | null) {
        if (!node) return;
        scrollItemNodes.set(key, node);
        return () => { if (scrollItemNodes.get(key) === node) scrollItemNodes.delete(key); };
    }

    const scrollEntries = track(() => items.value.map((item, index) => ({ item, index, key: String(itemKey(item, index)) })));

    const scrollOverflowNodes = track<any[]>(() => {
        if (!isScroll || !overflowRenderer) return [];
        const nodes = overflowRenderer(scrollOverflow.value);
        return Array.isArray(nodes) ? nodes : [nodes];
    });

    function handleContainerRef(node: HTMLElement | null) {
        if (!node || typeof ResizeObserver === 'undefined') return;
        const observer = new ResizeObserver((entries) => {
            const entry = entries[0];
            if (!entry) return;
            const width = entry.contentRect.width;
            if (width !== untrack(() => containerWidth.value)) containerWidth.value = width;
        });
        observer.observe(node);
        return () => observer.disconnect();
    }

    function handleOverflowRef(node: HTMLElement | null) {
        if (!node || typeof ResizeObserver === 'undefined') return;
        const observer = new ResizeObserver((entries) => {
            const entry = entries[0];
            if (!entry) return;
            const width = entry.contentRect.width;
            if (width !== untrack(() => overflowWidth.value)) overflowWidth.value = width;
        });
        observer.observe(node);
        return () => observer.disconnect();
    }

    function handleItemRef(key: string | number, node: HTMLElement | null) {
        if (!node || typeof ResizeObserver === 'undefined') return;
        const observer = new ResizeObserver((entries) => {
            const entry = entries[0];
            if (!entry) return;
            const width = entry.contentRect.width;
            const current = untrack(() => itemSizes.value);
            if (current.get(key) === width) return;
            const nextSizes = new Map(current);
            nextSizes.set(key, width);
            itemSizes.value = nextSizes;
        });
        observer.observe(node);
        return () => observer.disconnect();
    }

    const visibleClasses = track<string>(() =>
        ['lotus-overflow-list', className ?? ''].filter(Boolean).join(' '),
    );


    <>
        @if (isScroll) {
            <div class={[visibleClasses.value, 'lotus-overflow-list-scroll'].join(' ')} style={style} aria-label={ariaLabel} role={ariaLabel ? 'group' : undefined}>
                @if (overflowRenderDirection !== 'end') {
                    <>{scrollOverflowNodes.value[0]}</>
                }
                @if (overflowRenderDirection === 'start') {
                    <>{scrollOverflowNodes.value[1]}</>
                }
                <div
                    class={['lotus-overflow-list-scroll-wrapper', wrapperClassName ?? ''].filter(Boolean).join(' ')}
                    style={wrapperStyle}
                    role="list"
                    tabIndex={0}
                    ref={(node: HTMLElement) => { scroller.value = node; }}
                >
                    @for (const entry of scrollEntries.value; key entry.key) {
                        <div
                            class="lotus-overflow-list-item"
                            role="listitem"
                            data-scrollkey={entry.key}
                            ref={(node: HTMLElement | null) => handleScrollItemRef(entry.key, node)}
                        >
                            {visibleItemRenderer ? visibleItemRenderer(entry.item, entry.index) : null}
                        </div>
                    }
                </div>
                @if (overflowRenderDirection === 'both') {
                    <>{scrollOverflowNodes.value[1]}</>
                }
                @if (overflowRenderDirection === 'end') {
                    <>{scrollOverflowNodes.value[0]}{scrollOverflowNodes.value[1]}</>
                }
            </div>
        } @else {
        <div class={visibleClasses.value} style={{ ...style, ...(allMeasured.value ? {} : { visibility: 'hidden' }) }} role="list" aria-label={ariaLabel} ref={handleContainerRef}>
            @if (!allMeasured.value) {
                @for (const item of items.value.slice(0, renderKeys.value.length); index i) {
                    <div class="lotus-overflow-list-measure" ref={(node: HTMLElement | null) => { return handleItemRef(renderKeys.value[i] as string | number, node); }}>
                        {visibleItemRenderer ? visibleItemRenderer(item, i) : null}
                    </div>
                }
            }
            @if (allMeasured.value) {
                <>
                    @if (collapseFrom === 'start' && layout.value.overflow.length > 0) {
                        <div class="lotus-overflow-list-overflow" ref={handleOverflowRef}>
                            {overflowRenderer ? overflowRenderer(layout.value.overflow) : null}
                        </div>
                    }
                    @for (const item of layout.value.visible; index i) {
                        <div class="lotus-overflow-list-item" role="listitem">
                            {visibleItemRenderer ? visibleItemRenderer(item, i) : null}
                        </div>
                    }
                    @if (collapseFrom !== 'start' && layout.value.overflow.length > 0) {
                        <div class="lotus-overflow-list-overflow" ref={handleOverflowRef}>
                            {overflowRenderer ? overflowRenderer(layout.value.overflow) : null}
                        </div>
                    }
                </>
            }
        </div>
        }

        <style>
            .lotus-overflow-list {
                display: flex;
                align-items: center;
                width: 100%;
                min-width: 0;
                overflow: hidden;
            }

            .lotus-overflow-list-scroll {
                overflow: visible;
            }

            .lotus-overflow-list-scroll-wrapper {
                display: flex;
                flex: 1;
                min-width: 0;
                overflow-x: scroll;
            }

            .lotus-overflow-list-measure {
                flex-shrink: 0;
                white-space: nowrap;
            }

            .lotus-overflow-list-item {
                flex-shrink: 0;
                white-space: nowrap;
            }

            .lotus-overflow-list-overflow {
                flex-shrink: 0;
                white-space: nowrap;
            }
        </style>
    </>
}
