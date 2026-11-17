import { track, effect, untrack, type Tracked } from 'ripple';

import {
    CollapsibleFoundation,
    shouldRenderCollapsibleChildren,
    calcTargetHeight,
    shouldFadeOut,
    type CollapsibleState,
} from '@lotus/foundation/show/collapsible';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface CollapsibleProps {
    /** 受控展开态。随外部状态变化时须传 `track()` 容器本身——Ripple 0.4.0 后普通 prop
     * 只在挂载时读一次，effect 无法订阅（见 feedback_ripple_tracked_prop_must_pass_container）。 */
    isOpen?: MaybeTracked<boolean>;
    children?: any;
    duration?: number;
    motion?: boolean;
    keepDOM?: boolean;
    lazyRender?: boolean;
    collapseHeight?: number;
    collapseHeightAdaptive?: boolean;
    reCalcKey?: MaybeTracked<number | string>;
    fade?: boolean;
    onMotionEnd?: () => void;
    style?: Record<string, any>;
    class?: string;
    id?: string;
    'aria-label'?: string;
}

/**
 * 无头（headless）展开/收起动画容器，对齐 Semi Design 的 Collapsible：
 * isOpen 完全受控，没有 header/itemKey/多面板状态机，触发器由使用方
 * 自己写（如一个普通 Button + 外部 track() 状态）。与 Collapse 的区别是
 * Collapse = "多个带 header 的 Panel + 手风琴/多选状态机"，Collapsible =
 * "单个裸的展开收起动画壳子，可包任意内容"。
 *
 * 用 ResizeObserver 实测 scrollHeight 驱动 CSS `height` 过渡，取代旧版
 * `max-height: 2000px` 的近似方案——max-height 动画按声明的常量差值算
 * 过渡进度而非内容真实高度，短内容展开时视觉上大半时间在过渡"看不见的
 * 空白"、后段才突然出现；内容超过 2000px 还会被直接截断，是真实功能性
 * 缺陷，不是可接受的近似。真实高度测量 + 状态机判断收纳进
 * CollapsibleFoundation 的纯函数，DOM 测量/事件绑定留在这里。
 */
export function Collapsible({
    isOpen = false,
    children,
    duration = 250,
    motion = true,
    keepDOM = false,
    lazyRender = false,
    collapseHeight = 0,
    collapseHeightAdaptive = false,
    reCalcKey,
    fade = false,
    onMotionEnd,
    style,
    class: className,
    id,
    'aria-label': ariaLabel,
}: CollapsibleProps) @{
    // open/recalc：把可能是 Tracked 的受控 prop 解成可订阅的派生值，下方所有读取
    // 都经由它们，effect 才能在外部 isOpen/reCalcKey 变化时重跑。
    const open = track<boolean>(() => !!resolveProp(isOpen));
    const recalc = track(() => resolveProp(reCalcKey));
    const state = track<CollapsibleState>({
        domHeight: 0,
        visible: untrack(() => open.value),
        isTransitioning: false,
        hasBeenRendered: false,
    });

    const foundation = new CollapsibleFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });

    let innerNode: HTMLElement | null = null;

    function remeasure() {
        if (innerNode) foundation.updateDOMHeight(innerNode.scrollHeight);
    }

    function handleInnerRef(node: HTMLElement | null) {
        innerNode = node;
        if (!node || typeof ResizeObserver === 'undefined') {
            if (node) remeasure();
            return;
        }
        remeasure();
        const observer = new ResizeObserver(() => remeasure());
        observer.observe(node);
        return () => observer.disconnect();
    }

    // isOpen 翻转时驱动 visible/isTransitioning 状态机（对齐 Semi
    // getDerivedStateFromProps）；reCalcKey 变化时强制重新测量（内容动态
    // 变化后外部主动通知）。两者都要跳过首次挂载（初始 state 已经在
    // track() 初值里对齐过 isOpen，不需要重复触发一次“翻转”）。
    let prevIsOpen = untrack(() => open.value);
    let prevReCalcKey = untrack(() => recalc.value);
    let hasMounted = false;
    effect(() => {
        const nextOpen = open.value;
        const nextReCalcKey = recalc.value;
        untrack(() => {
            if (!hasMounted) {
                hasMounted = true;
                return;
            }
            if (nextOpen !== prevIsOpen) {
                prevIsOpen = nextOpen;
                foundation.handleOpenChange(nextOpen, motion);
            }
            if (nextReCalcKey !== prevReCalcKey) {
                prevReCalcKey = nextReCalcKey;
                remeasure();
            }
        });
    });

    const shouldRenderChildren = track<boolean>(() =>
        shouldRenderCollapsibleChildren({
            isOpen: open.value,
            visible: state.value.visible,
            keepDOM,
            lazyRender,
            hasBeenRendered: state.value.hasBeenRendered,
            collapseHeight,
        }),
    );

    effect(() => {
        if (shouldRenderChildren.value) untrack(() => foundation.markRendered());
    });

    const targetHeight = track<number>(() =>
        calcTargetHeight({ isOpen: open.value, domHeight: state.value.domHeight, collapseHeight, collapseHeightAdaptive }),
    );

    const fadeOut = track<boolean>(() => shouldFadeOut({ isOpen: open.value, fade, collapseHeight }));

    function handleTransitionEnd() {
        untrack(() => foundation.handleTransitionEnd(open.value));
        if (onMotionEnd) onMotionEnd();
    }

    <>
        <div
            id={id}
            class={['lotus-collapsible', motion && state.value.isTransitioning ? 'lotus-collapsible-transitioning' : ''].filter(Boolean).join(' ')}
            style={{
                ...style,
                height: `${targetHeight.value}px`,
                opacity: fadeOut.value ? 0 : 1,
                transitionDuration: `${motion && state.value.isTransitioning ? duration : 0}ms`,
            }}
            aria-hidden={!open.value}
            aria-label={ariaLabel}
            onTransitionEnd={handleTransitionEnd}
        >
            <div class={['lotus-collapsible-inner', className ?? ''].filter(Boolean).join(' ')} ref={handleInnerRef}>
                @if (shouldRenderChildren.value) {
                    <>{children}</>
                }
            </div>
        </div>

        <style>
            .lotus-collapsible {
                overflow: hidden;
                transition-property: height, opacity;
                transition-timing-function: ease;
            }

            .lotus-collapsible-inner {
                overflow: hidden;
            }
        </style>
    </>
}
