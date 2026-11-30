import { track, effect, untrack, Portal, type Tracked } from 'ripple';
import { TooltipFoundation, type TooltipState, type TooltipTrigger } from '@lotus/foundation/show/tooltip';
import { calcFloatingStyle, calcTransformOrigin, type FloatingPosition, type FloatingMargin } from '@lotus/foundation/base/floating-position';
import { getFocusableElements, resolveTabWrapTarget } from '@lotus/foundation/base/focus-trap';
import { ConfigContext } from '../../other/config-provider/config-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';
import { followFloatingPosition } from '../../_shared/floating-follow.js';

export type { FloatingPosition } from '@lotus/foundation/base/floating-position';

export interface TooltipProps {
    children?: any;
    content?: any;
    position?: FloatingPosition;
    trigger?: TooltipTrigger;
    /** `trigger="custom"` 时完全受控，由此 prop 决定显隐；其余 trigger 模式下作为非受控初始值不适用，仅 custom 生效。
     * 传入 `track()` 返回的 Tracked 容器本身（而非 `.value` 解出的静态值）才能让 Tooltip
     * 持续响应外部状态变化——普通类型的 prop 只在挂载时捕获一次值。 */
    visible?: MaybeTracked<boolean>;
    /** Tooltip 是否允许响应 hover/click/focus 等触发行为，为 false 时不响应（`trigger="custom"` 不受影响）。 */
    condition?: MaybeTracked<boolean>;
    mouseEnterDelay?: number;
    mouseLeaveDelay?: number;
    autoAdjustOverflow?: boolean;
    spacing?: number;
    /** 溢出判断时视口四边预留的距离，只影响是否翻转方向。 */
    margin?: FloatingMargin;
    /** 是否显示小三角；传入节点时替换默认三角。 */
    showArrow?: boolean | any;
    /** 小三角是否指向触发元素中心；仅 position 为 top/bottom/left/right 时有意义。 */
    arrowPointAtCenter?: boolean;
    /** 缩放动画是否从触发元素中心展开（影响角对齐方向的 transform-origin）。 */
    transformFromCenter?: boolean;
    /** 浮层的 role，默认 `tooltip`；为 tooltip 时触发元素挂 aria-describedby。 */
    role?: string;
    /** 浮层 id，默认自动生成。 */
    wrapperId?: string;
    /** 包裹触发元素的 span 的 class。 */
    wrapperClassName?: string;
    /** 触发元素处于 disabled/loading 时，给它关闭指针事件，由包裹 span 接收鼠标事件。 */
    wrapWhenSpecial?: boolean;
    /** 按 Esc 是否关闭浮层；受控模式下只触发 onEscKeyDown。 */
    closeOnEsc?: boolean;
    /** 焦点在浮层内时，Tab/Shift+Tab 是否在浮层内循环。 */
    guardFocus?: boolean;
    /** 关闭后焦点是否回到触发元素（trigger 为 custom 时不生效）。 */
    returnFocusOnClose?: boolean;
    /** 移动焦点时是否传 preventScroll。 */
    preventScroll?: boolean;
    /** trigger 为 hover 时，不响应键盘聚焦。 */
    disableFocusListener?: boolean;
    /** 关闭触发元素上 ArrowUp/ArrowDown 把焦点移入浮层的行为。 */
    disableArrowKeyDown?: boolean;
    /** 点击浮层内任意位置时关闭。 */
    clickToHide?: boolean;
    /** 浮层打开时再次点击触发元素是否关闭。 */
    clickTriggerToHide?: boolean;
    /** 阻止浮层上的点击事件冒泡。 */
    stopPropagation?: boolean;
    /** 关闭后保留浮层 DOM。 */
    keepDOM?: boolean;
    /** 更新该值可手动触发重新定位。 */
    rePosKey?: string | number;
    /** 返回浮层挂载的目标 DOM，默认 `document.body`。 */
    getPopupContainer?: () => HTMLElement | null;
    zIndex?: number;
    style?: Record<string, any>;
    class?: string;
    /**
     * children 本身是块级元素（撑满宽度）时需要显式声明——对齐 Semi `wrapSpan` 的
     * `block || blockDisplays.includes(display)` 检测，但 Ripple 的 `children` 在组件
     * 逻辑代码里是编译期特殊包装的渲染句柄，无法像 React 那样反射读取子元素的
     * `props.style.display`/`props.block`，只能由调用方显式声明（同 Avatar 的 `isText`
     * 处理方式）。为 true 时 trigger 容器改用 `width:100%`，否则维持 `inline-block`
     * 的 shrink-to-fit（默认，兼容多数场景）。
     */
    block?: boolean;
    /** 展开/收起是否带 fade+scale 过渡动画（对齐 Semi motion，默认开启）。 */
    motion?: boolean;
    onVisibleChange?: (visible: boolean) => void;
    /** 浮层展示时点击触发元素与浮层以外区域的回调（trigger 为 click/contextMenu/custom 时有效）。 */
    onClickOutSide?: (event: MouseEvent) => void;
    /** 触发元素或浮层内按 Esc 时调用，不受 closeOnEsc 影响。 */
    onEscKeyDown?: (event: KeyboardEvent) => void;
    /** 浮层完全关闭（离场动画结束）后调用。 */
    afterClose?: () => void;
}

let tooltipIdCounter = 0;

export function Tooltip({
    children,
    content,
    position = 'top',
    trigger = 'hover',
    visible: visibleProp,
    condition: conditionProp = true,
    mouseEnterDelay = 50,
    mouseLeaveDelay = 50,
    autoAdjustOverflow = true,
    spacing = 8,
    margin = 0,
    showArrow = true,
    arrowPointAtCenter = true,
    transformFromCenter = true,
    role = 'tooltip',
    wrapperId,
    wrapperClassName,
    wrapWhenSpecial = true,
    closeOnEsc = false,
    guardFocus = false,
    returnFocusOnClose = false,
    preventScroll,
    disableFocusListener = false,
    disableArrowKeyDown = false,
    clickToHide = false,
    clickTriggerToHide = false,
    stopPropagation = false,
    keepDOM = false,
    rePosKey,
    getPopupContainer,
    zIndex = 1060,
    style,
    class: className,
    block = false,
    motion = true,
    onVisibleChange,
    onClickOutSide,
    onEscKeyDown,
    afterClose,
}: TooltipProps) @{
    const condition = track(() => !!resolveProp(conditionProp));
    const isControlled = trigger === 'custom';
    const state = track<TooltipState>({ visible: isControlled ? !!resolveProp(visibleProp) : false });
    const triggerNode = track<HTMLElement | null>(null);
    const floatingNode = track<HTMLElement | null>(null);
    const floatingStyle = track<{ position: FloatingPosition; left: number; top: number; transform: string; arrowOffsetX?: string; arrowOffsetY?: string } | null>(null);
    const transformOrigin = track<string | undefined>(undefined);
    const hasRenderedOnce = track<boolean>(false);
    const contentId = wrapperId ?? `lotus-tooltip-${++tooltipIdCounter}`;
    // clickToHide 点击浮层关闭后，鼠标仍停在浮层上，不能因 mouseenter 再次打开，直到重新移入触发元素
    let hiddenByClick = false;
    let prevFocusElement: HTMLElement | null = null;

    const foundation = new TooltipFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<TooltipState>) => { state.value = { ...state.value, ...patch }; },
    });

    // 受控模式（trigger="custom"）下，展示状态直接跟随外部传入的 visible，
    // 不依赖内部 state.visible（同 Switch/Tag 已验证的受控范式）。
    const displayVisible = track<boolean>(() => (isControlled ? !!resolveProp(visibleProp) : state.value.visible));

    // motion 动画状态机，同 Popover：mounted 控制 DOM 是否存在，leaving 标记离场
    // 动画期间的过渡态，动画结束（固定 100ms，对齐 Semi zoomOut 时长）后才真正卸载。
    const mounted = track<boolean>(false);
    const leaving = track<boolean>(false);
    let leaveTimer: ReturnType<typeof setTimeout> | null = null;

    effect(() => {
        if (displayVisible.value) {
            if (leaveTimer) { clearTimeout(leaveTimer); leaveTimer = null; }
            untrack(() => { mounted.value = true; leaving.value = false; });
        } else if (untrack(() => mounted.value)) {
            if (!motion) {
                untrack(() => { mounted.value = false; leaving.value = false; });
                if (afterClose) afterClose(); // tsrx 0.2.4 会把这里的无参可选调用（问号点加空括号）编译成直接调用，未传时报错
            } else {
                untrack(() => { leaving.value = true; });
                leaveTimer = setTimeout(() => {
                    untrack(() => { mounted.value = false; leaving.value = false; });
                    leaveTimer = null;
                    if (afterClose) afterClose(); // tsrx 0.2.4 会把这里的无参可选调用（问号点加空括号）编译成直接调用，未传时报错
                }, 100);
            }
        }
    });

    effect(() => () => { if (leaveTimer) clearTimeout(leaveTimer); foundation.destroy(); });

    // 打开时记下当前焦点，关闭后按 returnFocusOnClose 归还
    effect(() => {
        if (displayVisible.value) {
            hasRenderedOnce.value = true;
            prevFocusElement = untrack(() => (document.activeElement instanceof HTMLElement ? document.activeElement : null));
        } else if (returnFocusOnClose && trigger !== 'custom' && prevFocusElement) {
            prevFocusElement.focus({ preventScroll });
            prevFocusElement = null;
        }
    });

    // 仅在可见期间测量并跟随相关滚动与窗口变化；隐藏/卸载时清理监听和待执行帧。
    effect(() => {
        if (!mounted.value) {
            floatingStyle.value = null;
            return;
        }
        if (!displayVisible.value || content == null) return;
        const trigger = triggerNode.value;
        if (!trigger) return;
        // rePosKey 只用来让 effect 重新执行
        void rePosKey;
        const place = (floating: HTMLElement | null) => {
            const rect = trigger.getBoundingClientRect();
            const triggerRect = { top: rect.top, left: rect.left, right: rect.right, bottom: rect.bottom, width: rect.width, height: rect.height };
            const floatingSize = floating
                ? { width: floating.offsetWidth, height: floating.offsetHeight }
                : { width: 0, height: 0 };
            const next = calcFloatingStyle({
                position,
                triggerRect,
                floatingSize,
                spacing,
                margin,
                autoAdjustOverflow,
                showArrow: !!showArrow,
                arrowPointAtCenter,
            });
            floatingStyle.value = next;
            transformOrigin.value = calcTransformOrigin(next.position, triggerRect, transformFromCenter);
        };
        const current = untrack(() => floatingNode.value);
        // ref 在浮层卸载后仍指向旧节点，只认仍在文档中的节点
        const floating = current && current.isConnected ? current : null;
        place(floating);
        return followFloatingPosition(trigger, () => {
            const node = untrack(() => floatingNode.value);
            if (trigger.isConnected && node?.isConnected && untrack(() => displayVisible.value)) place(node);
        });
    });

    // 对齐 Semi Tooltip 的 cloneElement：aria-describedby 挂在真实触发元素上（读屏聚焦的是它而非包裹 span）；
    // 子元素自己声明过 aria-describedby 时不覆盖。子元素是纯文本时退回挂在 span 上
    let ariaTarget: HTMLElement | null = null;
    let ownsDescribedBy = false;
    effect(() => {
        const wrap = triggerNode.value;
        const visible = displayVisible.value;
        if (!wrap || role !== 'tooltip') return;
        const el = (wrap.firstElementChild as HTMLElement | null) ?? wrap;
        untrack(() => {
            if (el !== ariaTarget) {
                ariaTarget = el;
                ownsDescribedBy = el.hasAttribute('aria-describedby');
            }
            if (ownsDescribedBy) return;
            if (visible) el.setAttribute('aria-describedby', contentId); else el.removeAttribute('aria-describedby');
        });
    });

    // 对齐 Semi：hover/focus 的事件同时绑在触发元素和浮层上，鼠标/焦点移进浮层时浮层保持打开
    const handleMouseEnter = () => {
        if (trigger !== 'hover') return;
        hiddenByClick = false;
        if (!condition.value) return;
        foundation.scheduleShow(mouseEnterDelay, isControlled, onVisibleChange);
    };
    const handleMouseLeave = () => {
        if (trigger !== 'hover') return;
        foundation.scheduleHide(mouseLeaveDelay, isControlled, onVisibleChange);
    };
    const handleFloatingMouseEnter = () => {
        if (trigger !== 'hover' || hiddenByClick || !condition.value) return;
        foundation.scheduleShow(mouseEnterDelay, isControlled, onVisibleChange);
    };
    const handleClick = () => {
        if (!condition.value || trigger !== 'click') return;
        // 对齐 Semi：点击触发元素只负责打开，clickTriggerToHide 时打开状态下再点才关闭
        if (clickTriggerToHide) foundation.toggle(isControlled, onVisibleChange);
        else if (!untrack(() => state.value.visible)) foundation.show(isControlled, onVisibleChange);
    };
    const handleFocus = () => {
        if (trigger === 'focus' || (trigger === 'hover' && !disableFocusListener)) {
            if (!condition.value) return;
            foundation.scheduleShow(mouseEnterDelay, isControlled, onVisibleChange);
        }
    };
    const handleBlur = () => {
        if (trigger === 'focus' || (trigger === 'hover' && !disableFocusListener)) {
            foundation.scheduleHide(mouseLeaveDelay, isControlled, onVisibleChange);
        }
    };
    const handleFloatingFocus = () => { if (trigger === 'focus') handleFocus(); };
    const handleFloatingBlur = () => { if (trigger === 'focus') handleBlur(); };
    const focusInto = (pick: 'first' | 'last') => {
        const floating = untrack(() => floatingNode.value);
        if (!floating) return false;
        const focusable = getFocusableElements(floating);
        const target = pick === 'first' ? focusable[0] : focusable[focusable.length - 1];
        if (!target) return false;
        target.focus({ preventScroll });
        return true;
    };
    const handleKeyDown = (event: KeyboardEvent) => {
        if (!untrack(() => displayVisible.value)) return;
        if (event.key === 'Escape') {
            onEscKeyDown?.(event);
            if (closeOnEsc && !isControlled) {
                event.preventDefault();
                foundation.hide(isControlled, onVisibleChange);
                const trig = untrack(() => triggerNode.value);
                ((trig?.firstElementChild as HTMLElement | null) ?? trig)?.focus({ preventScroll });
            }
            return;
        }
        const inFloating = untrack(() => floatingNode.value)?.contains(document.activeElement) ?? false;
        if (!inFloating && !disableArrowKeyDown && (event.key === 'ArrowDown' || event.key === 'ArrowUp')) {
            if (focusInto(event.key === 'ArrowDown' ? 'first' : 'last')) event.preventDefault();
            return;
        }
        if (inFloating && guardFocus && event.key === 'Tab') {
            const floating = untrack(() => floatingNode.value)!;
            const target = resolveTabWrapTarget(getFocusableElements(floating), document.activeElement, event.shiftKey);
            if (target) {
                event.preventDefault();
                target.focus({ preventScroll });
            }
        }
    };
    const handleContentClick = (event: MouseEvent) => {
        if (stopPropagation) event.stopPropagation();
        if (clickToHide) {
            hiddenByClick = true;
            foundation.hide(isControlled, onVisibleChange);
        }
    };

    // 对齐 Semi registerClickOutsideHandler：click/contextMenu（及 clickTriggerToHide）点外部关闭；
    // custom 只通知 onClickOutSide，显隐由外部决定
    effect(() => {
        if (trigger !== 'click' && trigger !== 'contextMenu' && trigger !== 'custom' && !clickTriggerToHide) return;
        if (!displayVisible.value) return;
        function handleDocumentMouseDown(event: MouseEvent) {
            const target = event.target as Node;
            const trig = untrack(() => triggerNode.value);
            const floating = untrack(() => floatingNode.value);
            if (floating?.contains(target)) return;
            if (trig?.contains(target)) {
                // click trigger 的切换交给 handleClick；hover 等其它 trigger 下 clickTriggerToHide 在这里关闭
                if (clickTriggerToHide && trigger !== 'click') foundation.hide(isControlled, onVisibleChange);
                return;
            }
            onClickOutSide?.(event);
            if (!isControlled) foundation.hide(isControlled, onVisibleChange);
        }
        document.addEventListener('mousedown', handleDocumentMouseDown);
        return () => document.removeEventListener('mousedown', handleDocumentMouseDown);
    });

    // wrapWhenSpecial：disabled/loading 的按钮不派发鼠标事件，关掉它的指针事件，让包裹 span 接收 hover
    effect(() => {
        const wrap = triggerNode.value;
        if (!wrap || !wrapWhenSpecial || trigger === 'custom') return;
        const el = wrap.firstElementChild as HTMLElement | null;
        if (!el) return;
        const update = () => {
            const disabled = el.hasAttribute('disabled') || el.getAttribute('aria-disabled') === 'true';
            const loading = el.getAttribute('aria-busy') === 'true';
            el.style.pointerEvents = disabled || loading ? 'none' : '';
            wrap.style.cursor = disabled ? 'not-allowed' : '';
        };
        update();
        if (typeof MutationObserver === 'undefined') return;
        const observer = new MutationObserver(update);
        observer.observe(el, { attributes: true, attributeFilter: ['disabled', 'aria-disabled', 'aria-busy'] });
        return () => observer.disconnect();
    });
    const handleContextMenu = (event: MouseEvent) => {
        if (!condition.value || trigger !== 'contextMenu') return;
        event.preventDefault();
        foundation.show(isControlled, onVisibleChange);
    };

    function resolvePortalTarget(): HTMLElement | null {
        if (getPopupContainer) return getPopupContainer();
        const configured = ConfigContext.get()?.value.getPopupContainer;
        if (configured) return configured();
        return typeof document !== 'undefined' ? document.body : null;
    }

    const floatingClasses = track<string>(() =>
        [
            'lotus-tooltip',
            showArrow ? `lotus-tooltip-arrow-${floatingStyle.value?.position ?? position}` : '',
            motion ? (leaving.value ? 'lotus-tooltip-leave' : (displayVisible.value ? 'lotus-tooltip-enter' : '')) : '',
            className ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    <>
        <span
            class={['lotus-tooltip-trigger', wrapperClassName ?? ''].filter(Boolean).join(' ')}
            style={block ? { width: '100%' } : undefined}
            ref={(node: HTMLElement) => { triggerNode.value = node; }}
            onMouseEnter={handleMouseEnter}
            onMouseLeave={handleMouseLeave}
            onClick={handleClick}
            onFocusIn={handleFocus}
            onFocusOut={handleBlur}
            onContextMenu={handleContextMenu}
            onKeyDown={handleKeyDown}
        >
            {children}
        </span>

        @if ((mounted.value || (keepDOM && hasRenderedOnce.value)) && content != null) {
            <Portal target={resolvePortalTarget()}>
                <div
                    id={contentId}
                    role={role}
                    class={floatingClasses.value}
                    style={{
                        ...style,
                        position: 'fixed',
                        left: `${floatingStyle.value?.left ?? 0}px`,
                        top: `${floatingStyle.value?.top ?? 0}px`,
                        transform: `${floatingStyle.value?.transform ?? ''} scale(var(--lotus-tooltip-motion-scale, 1))`.trim(),
                        transformOrigin: transformOrigin.value,
                        zIndex,
                        ...(displayVisible.value || leaving.value ? {} : { display: 'none' }),
                        ...(floatingStyle.value?.arrowOffsetX ? { '--lotus-tooltip-arrow-offset-x': floatingStyle.value.arrowOffsetX } : {}),
                        ...(floatingStyle.value?.arrowOffsetY ? { '--lotus-tooltip-arrow-offset-y': floatingStyle.value.arrowOffsetY } : {}),
                    }}
                    ref={(node: HTMLElement) => { floatingNode.value = node; }}
                    onMouseEnter={handleFloatingMouseEnter}
                    onMouseLeave={handleMouseLeave}
                    onFocusIn={handleFloatingFocus}
                    onFocusOut={handleFloatingBlur}
                    onKeyDown={handleKeyDown}
                    onClick={handleContentClick}
                >
                    @if (showArrow === true && !(floatingStyle.value?.position ?? position).endsWith('Over')) {
                        <div class="lotus-tooltip-arrow" />
                    } @else if (showArrow && !(floatingStyle.value?.position ?? position).endsWith('Over')) {
                        <div class="lotus-tooltip-arrow-custom">{showArrow}</div>
                    }
                    <div class="lotus-tooltip-content">{content}</div>
                </div>
            </Portal>
        }

        <style>
            .lotus-tooltip-trigger {
                display: inline-block;
            }

            .lotus-tooltip {
                box-sizing: border-box;
                max-width: 240px;
                padding: var(--lotus-spacing-tight) var(--lotus-spacing-base-tight);
                border-radius: var(--lotus-border-radius-small);
                background: var(--lotus-color-text-0);
                color: var(--lotus-color-bg-1);
                font-size: var(--lotus-font-label-size);
                line-height: var(--lotus-font-label-line-height);
                word-wrap: break-word;
                box-shadow: var(--lotus-shadow-elevated);
            }

            .lotus-tooltip-content {
                position: relative;
            }

            @property --lotus-tooltip-motion-scale {
                syntax: '<number>';
                inherits: false;
                initial-value: 1;
            }

            @keyframes lotus-tooltip-zoomIn {
                from { opacity: 0; --lotus-tooltip-motion-scale: 0.8; }
                to { opacity: 1; --lotus-tooltip-motion-scale: 1; }
            }

            @keyframes lotus-tooltip-zoomOut {
                from { opacity: 1; --lotus-tooltip-motion-scale: 1; }
                to { opacity: 0; --lotus-tooltip-motion-scale: 0.8; }
            }

            .lotus-tooltip-enter {
                animation: lotus-tooltip-zoomIn 100ms cubic-bezier(0.215, 0.61, 0.355, 1);
                animation-fill-mode: forwards;
            }

            .lotus-tooltip-leave {
                animation: lotus-tooltip-zoomOut 100ms cubic-bezier(0.215, 0.61, 0.355, 1);
                animation-fill-mode: forwards;
            }

            .lotus-tooltip-arrow-custom {
                position: absolute;
                display: flex;
                width: 8px;
                height: 8px;
                align-items: center;
                justify-content: center;
            }

            .lotus-tooltip-arrow {
                position: absolute;
                width: 8px;
                height: 8px;
                background: var(--lotus-color-text-0);
                transform: rotate(45deg);
            }

            .lotus-tooltip-arrow-top .lotus-tooltip-arrow,
            .lotus-tooltip-arrow-topLeft .lotus-tooltip-arrow,
            .lotus-tooltip-arrow-topRight .lotus-tooltip-arrow,
            .lotus-tooltip-arrow-top .lotus-tooltip-arrow-custom,
            .lotus-tooltip-arrow-topLeft .lotus-tooltip-arrow-custom,
            .lotus-tooltip-arrow-topRight .lotus-tooltip-arrow-custom {
                bottom: -4px;
                left: calc(var(--lotus-tooltip-arrow-offset-x, 50%) - 4px);
            }

            .lotus-tooltip-arrow-bottom .lotus-tooltip-arrow,
            .lotus-tooltip-arrow-bottomLeft .lotus-tooltip-arrow,
            .lotus-tooltip-arrow-bottomRight .lotus-tooltip-arrow,
            .lotus-tooltip-arrow-bottom .lotus-tooltip-arrow-custom,
            .lotus-tooltip-arrow-bottomLeft .lotus-tooltip-arrow-custom,
            .lotus-tooltip-arrow-bottomRight .lotus-tooltip-arrow-custom {
                top: -4px;
                left: calc(var(--lotus-tooltip-arrow-offset-x, 50%) - 4px);
            }

            .lotus-tooltip-arrow-left .lotus-tooltip-arrow,
            .lotus-tooltip-arrow-leftTop .lotus-tooltip-arrow,
            .lotus-tooltip-arrow-leftBottom .lotus-tooltip-arrow,
            .lotus-tooltip-arrow-left .lotus-tooltip-arrow-custom,
            .lotus-tooltip-arrow-leftTop .lotus-tooltip-arrow-custom,
            .lotus-tooltip-arrow-leftBottom .lotus-tooltip-arrow-custom {
                right: -4px;
                top: calc(var(--lotus-tooltip-arrow-offset-y, 50%) - 4px);
            }

            .lotus-tooltip-arrow-right .lotus-tooltip-arrow,
            .lotus-tooltip-arrow-rightTop .lotus-tooltip-arrow,
            .lotus-tooltip-arrow-rightBottom .lotus-tooltip-arrow,
            .lotus-tooltip-arrow-right .lotus-tooltip-arrow-custom,
            .lotus-tooltip-arrow-rightTop .lotus-tooltip-arrow-custom,
            .lotus-tooltip-arrow-rightBottom .lotus-tooltip-arrow-custom {
                left: -4px;
                top: calc(var(--lotus-tooltip-arrow-offset-y, 50%) - 4px);
            }
        </style>
    </>
}
