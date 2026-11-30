import { track, effect, untrack, Portal, type Tracked } from 'ripple';
import { TooltipFoundation, type TooltipState, type TooltipTrigger } from '@lotus/foundation/show/tooltip';
import { calcFloatingStyle, type FloatingPosition, type FloatingMargin } from '@lotus/foundation/base/floating-position';
import { getFocusableElements, resolveTabWrapTarget } from '@lotus/foundation/base/focus-trap';
import { ConfigContext } from '../../other/config-provider/config-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';
import { followFloatingPosition } from '../../_shared/floating-follow.js';

export interface PopoverProps {
    children?: any;
    /** 浮层内容，支持任意 JSX（不限于文本），这是 Popover 与 Tooltip 的核心差异。 */
    content?: any;
    position?: FloatingPosition;
    trigger?: TooltipTrigger;
    /** `trigger="custom"` 时完全受控，由此 prop 决定显隐。传入 `track()` 返回的
     * Tracked 容器本身（而非 `.value` 解出的静态值）才能让 Popover 持续响应
     * 外部状态变化——这是 Ripple 细粒度响应式模型下"跨组件传递响应式状态"的
     * 硬性要求：普通类型的 prop 只在挂载时捕获一次值，父组件后续更新不会
     * 传导到子组件。仍接受纯 `boolean` 字面量/一次性表达式，用于不需要持续
     * 响应的静态场景，但那种用法下 visible 变化后 Popover 不会更新，调用方
     * 需自行确保这是预期行为。 */
    visible?: MaybeTracked<boolean>;
    condition?: MaybeTracked<boolean>;
    mouseEnterDelay?: number;
    mouseLeaveDelay?: number;
    autoAdjustOverflow?: boolean;
    spacing?: number;
    /** 溢出判断时视口四边预留的距离，只影响是否翻转方向。 */
    margin?: FloatingMargin;
    showArrow?: boolean;
    /** 小三角样式（对齐 Semi arrowStyle）。 */
    arrowStyle?: { borderColor?: string; backgroundColor?: string; borderOpacity?: string | number };
    /** "小三角"是否指向触发元素中心；仅 `showArrow=true` 且 position 为 top/bottom/left/right 时有意义。 */
    arrowPointAtCenter?: boolean;
    /** 按 Esc 键（触发元素或浮层内）是否关闭面板；受控模式下不生效。 */
    closeOnEsc?: boolean;
    /** 焦点处于浮层内时，Tab/Shift+Tab 是否在浮层内首尾元素间循环。 */
    guardFocus?: boolean;
    /** 关闭后焦点是否回到触发元素（仅 trigger 为 hover/focus/click 时生效）。 */
    returnFocusOnClose?: boolean;
    /** trigger 为 hover 时，是否不响应键盘聚焦触发浮层显示（对齐 Semi Popover，默认 true）。 */
    disableFocusListener?: boolean;
    /** 点击弹出层及内部任一元素时是否自动关闭浮层。 */
    clickToHide?: boolean;
    /** trigger 为 click 时，浮层打开状态下再次点击触发元素是否关闭（Semi 透传给 Tooltip 的同名 prop）。 */
    clickTriggerToHide?: boolean;
    /** 是否阻止浮层上的点击事件冒泡。 */
    stopPropagation?: boolean;
    /** 关闭时是否保留内部 DOM 不销毁（对齐 Semi，用于避免内部组件重新挂载）。 */
    keepDOM?: boolean;
    /** 展开/收起是否带 fade+scale 过渡动画（对齐 Semi motion，默认开启）。 */
    motion?: boolean;
    /** 更新该值可手动触发浮层重新定位。 */
    rePosKey?: string | number;
    getPopupContainer?: () => HTMLElement | null;
    zIndex?: number;
    style?: MaybeTracked<Record<string, any>>;
    class?: string;
    /** 浮层卡片的 class（对齐 Semi contentClassName）。 */
    contentClassName?: string;
    onVisibleChange?: (visible: boolean) => void;
    /** 浮层展示时，点击非 children、非浮层内部区域的回调（仅 trigger 为 custom/click 时有效）。 */
    onClickOutSide?: (event: MouseEvent) => void;
    /** 触发元素或浮层内按 Esc 键时调用（不受 closeOnEsc 影响，即使不关闭也会触发）。 */
    onEscKeyDown?: (event: KeyboardEvent) => void;
    /** 浮层完全关闭（离场动画结束）后调用。 */
    afterClose?: () => void;
}

let popoverIdCounter = 0;

export function Popover({
    children,
    content,
    position = 'bottom',
    trigger = 'hover',
    visible: visibleProp,
    condition: conditionProp = true,
    mouseEnterDelay = 50,
    mouseLeaveDelay = 50,
    autoAdjustOverflow = true,
    spacing,
    margin = 0,
    showArrow = false,
    arrowStyle,
    arrowPointAtCenter = true,
    closeOnEsc = true,
    guardFocus = true,
    returnFocusOnClose = true,
    disableFocusListener = true,
    clickToHide = false,
    clickTriggerToHide = false,
    stopPropagation = false,
    keepDOM = false,
    motion = true,
    rePosKey,
    getPopupContainer,
    zIndex = 1030,
    style,
    class: className,
    contentClassName,
    onVisibleChange,
    onClickOutSide,
    onEscKeyDown,
    afterClose,
}: PopoverProps) @{
    const condition = track(() => !!resolveProp(conditionProp));
    const isControlled = trigger === 'custom';
    const state = track<TooltipState>({ visible: isControlled ? !!resolveProp(visibleProp) : false });
    const triggerNode = track<HTMLElement | null>(null);
    const floatingNode = track<HTMLElement | null>(null);
    const floatingStyle = track<{ position: FloatingPosition; left: number; top: number; transform: string; arrowOffsetX?: string; arrowOffsetY?: string } | null>(null);
    const hasRenderedOnce = track<boolean>(false);
    const contentId = `lotus-popover-${++popoverIdCounter}`;
    // showArrow=true 时浮层需要给箭头留出更多间距，对齐 Semi 的 4px/10px 默认值差异。
    const resolvedSpacing = spacing ?? (showArrow ? 10 : 4);
    // trigger 为 click/custom 时 content 是独立可交互面板（dialog 语义），
    // hover/focus 时只是辅助说明（tooltip 语义），对齐 Semi 的无障碍设计。
    const contentRole = trigger === 'click' || trigger === 'custom' ? 'dialog' : 'tooltip';
    let prevFocusElement: HTMLElement | null = null;
    // clickToHide 点击浮层关闭后鼠标仍在浮层上，重新移入触发元素前不因 mouseenter 再次打开
    let hiddenByClick = false;

    const foundation = new TooltipFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<TooltipState>) => { state.value = { ...state.value, ...patch }; },
    });

    const displayVisible = track<boolean>(() => (isControlled ? !!resolveProp(visibleProp) : state.value.visible));

    // motion 动画状态机：DOM 是否挂载（mounted）与是否处于"离场动画中"（leaving）
    // 分开追踪——不开 motion 或 leave 动画结束后，mounted 立即跟随 displayVisible
    // 变为 false 卸载 DOM；开 motion 时，displayVisible 变 false 后先保持 mounted
    // 不变、加上 leaving 标记跑一遍 zoomOut 过渡，animationend 后才真正卸载
    // （对齐 Semi CSSAnimation 的 enter/leave 两阶段模型）。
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
                if (afterClose) afterClose();
            } else {
                untrack(() => { leaving.value = true; });
                leaveTimer = setTimeout(() => {
                    untrack(() => { mounted.value = false; leaving.value = false; });
                    leaveTimer = null;
                    if (afterClose) afterClose();
                }, 100);
            }
        }
    });

    effect(() => () => { if (leaveTimer) clearTimeout(leaveTimer); });

    effect(() => {
        if (displayVisible.value) {
            hasRenderedOnce.value = true;
            prevFocusElement = untrack(() => document.activeElement instanceof HTMLElement ? document.activeElement : null);
        } else if (returnFocusOnClose && trigger !== 'custom') {
            untrack(() => prevFocusElement)?.focus({ preventScroll: true });
        }
    });

    effect(() => {
        if (!mounted.value) {
            floatingStyle.value = null;
            return;
        }
        if (!displayVisible.value || content == null) return;
        const trigger = triggerNode.value;
        if (!trigger) return;
        // rePosKey 变化本身不携带任何数据，只需要让这个 effect 重新执行——读一下
        // 让 Ripple 的依赖追踪捕获它即可（对齐 Semi「更新该值可手动触发重新定位」语义）。
        void rePosKey;
        const place = (floating: HTMLElement | null) => {
            const rect = trigger.getBoundingClientRect();
            const floatingSize = floating
                ? { width: floating.offsetWidth, height: floating.offsetHeight }
                : { width: 0, height: 0 };
            floatingStyle.value = calcFloatingStyle({
                position,
                triggerRect: { top: rect.top, left: rect.left, right: rect.right, bottom: rect.bottom, width: rect.width, height: rect.height },
                floatingSize,
                spacing: resolvedSpacing,
                margin,
                autoAdjustOverflow,
                showArrow,
                arrowPointAtCenter,
            });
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

    // 对齐 Semi Tooltip(role=dialog) 的 cloneElement：aria-expanded/haspopup/controls 挂在真实触发元素上
    // （包裹 span 没有 role，挂在 span 上不合法）；子元素自己声明过的同名属性优先，不覆盖
    let ariaTarget: HTMLElement | null = null;
    let ownedAria = new Set<string>();
    effect(() => {
        const wrap = triggerNode.value;
        const visible = displayVisible.value;
        const el = wrap ? (wrap.firstElementChild as HTMLElement | null) : null;
        // 只挂在可交互元素上：无 role 的 div/span 上 aria-expanded 同样不合法
        const role = el ? el.getAttribute('role') : null;
        if (!el || role === 'none' || role === 'presentation' || !(role || /^(BUTTON|A|INPUT|SELECT|TEXTAREA)$/.test(el.tagName))) return;
        untrack(() => {
            if (el !== ariaTarget) {
                ariaTarget = el;
                ownedAria = new Set(['aria-expanded', 'aria-haspopup', 'aria-controls'].filter((name) => el.hasAttribute(name)));
            }
            const set = (name: string, value: string | null) => {
                if (ownedAria.has(name)) return;
                if (value === null) el.removeAttribute(name); else el.setAttribute(name, value);
            };
            set('aria-expanded', visible ? 'true' : 'false');
            set('aria-haspopup', 'dialog');
            set('aria-controls', visible ? contentId : null);
        });
    });

    // 对齐 Semi Tooltip：hover/focus 事件同时绑在触发元素和浮层上，移进浮层时保持打开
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
    const handleContextMenu = (event: MouseEvent) => {
        if (!condition.value || trigger !== 'contextMenu') return;
        event.preventDefault();
        foundation.show(isControlled, onVisibleChange);
    };
    const handleKeyDown = (event: KeyboardEvent) => {
        if (event.key === 'Escape' && untrack(() => state.value.visible)) {
            onEscKeyDown?.(event);
            if (closeOnEsc && !isControlled) {
                foundation.hide(isControlled, onVisibleChange);
                untrack(() => triggerNode.value)?.focus();
            }
            return;
        }
        const floatingEl = untrack(() => floatingNode.value);
        if ((event.key === 'ArrowDown' || event.key === 'ArrowUp') && floatingEl && displayVisible.value && !floatingEl.contains(document.activeElement)) {
            // 对齐 Semi：焦点在触发元素上时，上下键把焦点移到浮层内首个/末个可聚焦元素
            const focusable = getFocusableElements(floatingEl);
            const target = event.key === 'ArrowDown' ? focusable[0] : focusable[focusable.length - 1];
            if (target) {
                event.preventDefault();
                target.focus();
            }
            return;
        }
        if (guardFocus && event.key === 'Tab' && displayVisible.value) {
            const floating = untrack(() => floatingNode.value);
            if (!floating) return;
            const focusable = getFocusableElements(floating);
            const target = resolveTabWrapTarget(focusable, document.activeElement, event.shiftKey);
            if (target) {
                event.preventDefault();
                target.focus();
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

    // 对齐 Semi：trigger 为 click/contextMenu 时，点击触发器与浮层以外的区域
    // 默认关闭面板（不需要额外 prop 开关，Semi foundation.ts 的 `_bindEvent`
    // 在这两种 trigger 下无条件调用 `registerClickOutsideHandler`）。用
    // `mousedown` 而非 `click` 对齐 Semi 的事件时机——`click` 会在 mouseup
    // 后才触发，此时若外部点击目标本身也会引发页面跳转/其他副作用，会有一
    // 帧的时序竞争。custom trigger 下也要通知 onClickOutSide（Semi 语义：
    // custom/click 两种 trigger 都有效），但不能擅自 hide（真源在外部）。
    effect(() => {
        if (trigger !== 'click' && trigger !== 'contextMenu' && trigger !== 'custom' && !clickTriggerToHide) return;
        if (!displayVisible.value) return;
        function handleDocumentMouseDown(event: MouseEvent) {
            const target = event.target as Node;
            const trig = untrack(() => triggerNode.value);
            const floating = untrack(() => floatingNode.value);
            if (trig?.contains(target)) {
                if (clickTriggerToHide && trigger !== 'click') foundation.hide(isControlled, onVisibleChange);
                return;
            }
            if (floating?.contains(target)) return;
            onClickOutSide?.(event);
            if (!isControlled) foundation.hide(isControlled, onVisibleChange);
        }
        document.addEventListener('mousedown', handleDocumentMouseDown);
        return () => document.removeEventListener('mousedown', handleDocumentMouseDown);
    });

    function resolvePortalTarget(): HTMLElement | null {
        if (getPopupContainer) return getPopupContainer();
        const configured = ConfigContext.get()?.value.getPopupContainer;
        if (configured) return configured();
        return typeof document !== 'undefined' ? document.body : null;
    }

    const floatingClasses = track<string>(() =>
        [
            'lotus-popover',
            showArrow ? `lotus-popover-arrow-${floatingStyle.value?.position ?? position}` : '',
            motion ? (leaving.value ? 'lotus-popover-leave' : (displayVisible.value ? 'lotus-popover-enter' : '')) : '',
            className ?? '',
            contentClassName ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    <>
        <span
            class="lotus-popover-trigger"
            role={trigger === 'focus' ? undefined : 'none'}
            tabIndex={trigger === 'focus' ? 0 : undefined}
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
                    role={contentRole}
                    class={floatingClasses.value}
                    style={{
                        ...resolveProp(style),
                        position: 'fixed',
                        left: `${floatingStyle.value?.left ?? 0}px`,
                        top: `${floatingStyle.value?.top ?? 0}px`,
                        transform: `${floatingStyle.value?.transform ?? ''} scale(var(--lotus-popover-motion-scale, 1))`.trim(),
                        zIndex,
                        ...(displayVisible.value || leaving.value ? {} : { display: 'none' }),
                        ...(floatingStyle.value?.arrowOffsetX ? { '--lotus-popover-arrow-offset-x': floatingStyle.value.arrowOffsetX } : {}),
                        ...(floatingStyle.value?.arrowOffsetY ? { '--lotus-popover-arrow-offset-y': floatingStyle.value.arrowOffsetY } : {}),
                    }}
                    onKeyDown={handleKeyDown}
                    onClick={handleContentClick}
                    onMouseEnter={handleFloatingMouseEnter}
                    onMouseLeave={handleMouseLeave}
                    onFocusIn={handleFloatingFocus}
                    onFocusOut={handleFloatingBlur}
                    ref={(node: HTMLElement) => { floatingNode.value = node; }}
                >
                    @if (showArrow && !(floatingStyle.value?.position ?? position).endsWith('Over')) {
                        <div
                            class="lotus-popover-arrow"
                            style={arrowStyle ? {
                                background: arrowStyle.backgroundColor,
                                border: arrowStyle.borderColor
                                    ? `1px solid ${arrowStyle.borderOpacity == null ? arrowStyle.borderColor : `color-mix(in srgb, ${arrowStyle.borderColor} ${Number(arrowStyle.borderOpacity) * 100}%, transparent)`}`
                                    : undefined,
                            } : undefined}
                        />
                    }
                    <div class="lotus-popover-content">{content}</div>
                </div>
            </Portal>
        }

        <style>
            .lotus-popover-trigger {
                display: inline-block;
            }

            .lotus-popover {
                box-sizing: border-box;
                border-radius: var(--lotus-border-radius-medium);
                background: var(--lotus-color-bg-1);
                box-shadow: var(--lotus-shadow-elevated);
            }

            /* motion 过渡：对齐 Semi tooltip.scss 的 zoomIn/zoomOut 数值（100ms、
               cubic-bezier(0.215, 0.61, 0.355, 1)、opacity 0↔1、scale 0.8↔1）。
               scale 通过 CSS 变量与定位用的 translate transform 合成，避免互相覆盖；
               @property 声明为 <number> 类型以保证浏览器对该变量做数值插值动画
               （未声明类型时自定义属性默认按离散值处理，动画会瞬变而非平滑过渡）。 */
            @property --lotus-popover-motion-scale {
                syntax: '<number>';
                inherits: false;
                initial-value: 1;
            }

            @keyframes lotus-popover-zoomIn {
                from { opacity: 0; --lotus-popover-motion-scale: 0.8; }
                to { opacity: 1; --lotus-popover-motion-scale: 1; }
            }

            @keyframes lotus-popover-zoomOut {
                from { opacity: 1; --lotus-popover-motion-scale: 1; }
                to { opacity: 0; --lotus-popover-motion-scale: 0.8; }
            }

            .lotus-popover-enter {
                animation: lotus-popover-zoomIn 100ms cubic-bezier(0.215, 0.61, 0.355, 1);
                animation-fill-mode: forwards;
            }

            .lotus-popover-leave {
                animation: lotus-popover-zoomOut 100ms cubic-bezier(0.215, 0.61, 0.355, 1);
                animation-fill-mode: forwards;
            }

            .lotus-popover-content {
                position: relative;
                box-sizing: border-box;
                padding: var(--lotus-spacing-base-tight);
            }

            .lotus-popover-arrow {
                position: absolute;
                width: 10px;
                height: 10px;
                background: var(--lotus-color-bg-1);
                transform: rotate(45deg);
                box-shadow: var(--lotus-shadow-elevated);
            }

            .lotus-popover-arrow-top .lotus-popover-arrow,
            .lotus-popover-arrow-topLeft .lotus-popover-arrow,
            .lotus-popover-arrow-topRight .lotus-popover-arrow {
                bottom: -5px;
                left: calc(var(--lotus-popover-arrow-offset-x, 50%) - 5px);
            }

            .lotus-popover-arrow-bottom .lotus-popover-arrow,
            .lotus-popover-arrow-bottomLeft .lotus-popover-arrow,
            .lotus-popover-arrow-bottomRight .lotus-popover-arrow {
                top: -5px;
                left: calc(var(--lotus-popover-arrow-offset-x, 50%) - 5px);
            }

            .lotus-popover-arrow-left .lotus-popover-arrow,
            .lotus-popover-arrow-leftTop .lotus-popover-arrow,
            .lotus-popover-arrow-leftBottom .lotus-popover-arrow {
                right: -5px;
                top: calc(var(--lotus-popover-arrow-offset-y, 50%) - 5px);
            }

            .lotus-popover-arrow-right .lotus-popover-arrow,
            .lotus-popover-arrow-rightTop .lotus-popover-arrow,
            .lotus-popover-arrow-rightBottom .lotus-popover-arrow {
                left: -5px;
                top: calc(var(--lotus-popover-arrow-offset-y, 50%) - 5px);
            }
        </style>
    </>
}
