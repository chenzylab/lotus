import { track, effect, untrack, Portal } from 'ripple';
import { ContainerFoundation, initialContainerState, type ContainerState } from '@lotus/foundation/show/sidebar';
import { ResizableFoundation, type ResizableState, type ResizableConstraints } from '@lotus/foundation/basic/resizable';
import { IconClose } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface ContainerProps {
    title?: any;
    visible?: MaybeTracked<boolean>;
    resizable?: boolean;
    /** 最小/最大宽度，数字为 px，字符串支持 'px' 与视口百分比（如 '40%'）。 */
    minWidth?: number | string;
    maxWidth?: number | string;
    /** 初始尺寸（对齐 Semi defaultSize，只使用 width）。 */
    defaultSize?: { width?: number | string; height?: number | string };
    /** 是否启用显隐动画。 */
    motion?: boolean;
    /** 自定义头部；返回假值时回退到默认的标题 + 关闭按钮。 */
    renderHeader?: () => any;
    showClose?: boolean;
    /** Esc 或关闭按钮触发；对齐 chenzy.design 的增强，Semi 源码 `closeOnEsc` 是未暴露的死 prop，本次主动补齐。 */
    onCancel?: (event: MouseEvent | KeyboardEvent) => void;
    afterVisibleChange?: (visible: boolean) => void;
    header?: any;
    children?: any;
    class?: string;
    style?: Record<string, any>;
}

/**
 * Sidebar.Container：贴视口右侧的可伸缩浮层壳。resize 拖拽只复用
 * `ResizableFoundation` 的方向-delta 算法（单向 left），不套用完整的
 * `<Resizable>` 组件外壳——该组件的 `<style>` scoped 到自身文件，且其
 * `height: ${state.height}px` 会覆盖 `height:100%` 导致高度塌陷，两者都会
 * 让 Container 的背景色/阴影样式无法命中、浮层视觉上完全消失（真机验证
 * 阶段发现的真实坑）。显隐动画时序对齐 Modal 的 ContainerFoundation 同构模式。
 */
function toPx(value: number | string | undefined, fallback: number): number {
    if (value === undefined || value === null || value === '') return fallback;
    if (typeof value === 'number') return value;
    const num = parseFloat(value);
    if (Number.isNaN(num)) return fallback;
    if (value.trim().endsWith('%')) return typeof window === 'undefined' ? fallback : (window.innerWidth * num) / 100;
    return num;
}

export function Container({
    title,
    visible: visibleProp = false,
    resizable = true,
    minWidth: minWidthProp = 150,
    maxWidth: maxWidthProp = 800,
    defaultSize,
    motion = true,
    renderHeader,
    showClose = true,
    onCancel,
    afterVisibleChange,
    header,
    children,
    class: className,
    style,
}: ContainerProps) @{
    const visible = track(() => !!resolveProp(visibleProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    let contentNode: HTMLElement | null = null;
    const state = track<ContainerState>(initialContainerState(untrack(() => visible.value)));

    const foundation = new ContainerFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<ContainerState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });

    effect(() => {
        if (visible.value) {
            untrack(() => foundation.handleShow());
        }
    });

    const minWidth = toPx(minWidthProp, 150);
    const maxWidth = toPx(maxWidthProp, 800);
    const defaultWidth = Math.min(Math.max(toPx(defaultSize?.width, 360), minWidth), maxWidth);
    const resizeState = track<ResizableState>({ width: defaultWidth, height: 0, isResizing: false, direction: null });
    const resizeFoundation = new ResizableFoundation({
        getState: () => untrack(() => resizeState.value),
        setState: (patch: Partial<ResizableState>) => { resizeState.value = { ...untrack(() => resizeState.value), ...patch }; },
    });
    const resizeConstraints: ResizableConstraints = { minWidth, minHeight: 0, maxWidth, maxHeight: Infinity, lockAspectRatio: false };

    function handleResizeHandleDown(event: MouseEvent) {
        event.preventDefault();
        // 容器贴视口的"逻辑末尾"（LTR 下是右边，RTL 下镜像到左边），resize 手柄
        // 贴容器的"逻辑起始"边缘（LTR 下手柄在容器左边缘，RTL 下镜像到容器右边缘）。
        // ResizableFoundation 的 'left'/'right' 是物理方向常量，往哪边拖动增大宽度
        // 完全取决于手柄相对容器的物理位置，必须跟随 dir 镜像传参，否则 RTL 下拖拽
        // 方向会和视觉手柄位置对不上（拖不动或者反向变化）。
        resizeFoundation.onResizeStart(locale.value.dir === 'rtl' ? 'right' : 'left', event.clientX, event.clientY);
    }

    effect(() => {
        const handlePointerMove = (event: MouseEvent) => {
            const current = untrack(() => resizeState.value);
            if (!current.isResizing) return;
            resizeFoundation.onResize(event.clientX, event.clientY, resizeConstraints);
        };
        const handlePointerUp = () => {
            const current = untrack(() => resizeState.value);
            if (!current.isResizing) return;
            resizeFoundation.onResizeEnd();
        };
        document.addEventListener('mousemove', handlePointerMove);
        document.addEventListener('mouseup', handlePointerUp);
        return () => {
            document.removeEventListener('mousemove', handlePointerMove);
            document.removeEventListener('mouseup', handlePointerUp);
        };
    });

    // 过渡发生在外层 .lotus-sidebar-container 上，只认它自身的 transform 过渡
    // （此前监听挂在内层，事件不会向下传递，导致关闭后永不卸载、afterVisibleChange 不触发）
    function handleContentTransitionEnd(event: TransitionEvent) {
        if (event.target !== event.currentTarget || event.propertyName !== 'transform') return;
        if (!visible.value) {
            if (state.value.displayNone) return;
            foundation.handleAnimationEnd(false);
            afterVisibleChange?.(false);
        } else {
            afterVisibleChange?.(true);
        }
    }

    // 关闭动画时没有 transitionend，显隐变化后直接完成收尾
    effect(() => {
        const isVisible = visible.value;
        if (motion) return;
        untrack(() => {
            if (!isVisible) foundation.handleAnimationEnd(false);
            if (afterVisibleChange) afterVisibleChange(isVisible);
        });
    });

    function handleCancel(event: MouseEvent | KeyboardEvent) {
        onCancel?.(event);
    }

    effect(() => {
        const handleKeyDown = (event: KeyboardEvent) => {
            if (!untrack(() => visible.value)) return;
            if (event.key === 'Escape') handleCancel(event);
        };
        window.addEventListener('keydown', handleKeyDown);
        return () => window.removeEventListener('keydown', handleKeyDown);
    });

    const shouldRender = track<boolean>(() => visible.value || !state.value.displayNone);

    // 进场动画：挂载时先处于隐藏位，等两帧（保证初始样式已提交）再切到可见，才会产生 transform 过渡
    const entered = track<boolean>(untrack(() => visible.value) && !motion);
    effect(() => {
        const isVisible = visible.value;
        if (!isVisible) { entered.value = false; return; }
        if (!motion) { entered.value = true; return; }
        let raf2 = 0;
        const raf1 = requestAnimationFrame(() => { raf2 = requestAnimationFrame(() => { entered.value = true; }); });
        return () => { cancelAnimationFrame(raf1); cancelAnimationFrame(raf2); };
    });
    const shownVisible = track<boolean>(() => visible.value && entered.value);

    const wrapperClasses = track<string>(() =>
        ['lotus-sidebar-container-wrapper', visible.value ? 'lotus-sidebar-container-wrapper-visible' : ''].filter(Boolean).join(' '),
    );

    const contentClasses = track<string>(() =>
        [
            'lotus-sidebar-container',
            shownVisible.value ? 'lotus-sidebar-container-visible' : '',
            motion ? '' : 'lotus-sidebar-container-no-motion',
            resizeState.value.isResizing ? 'lotus-sidebar-container-resizing' : '',
            className ?? '',
        ].filter(Boolean).join(' '),
    );

    // translateX 无法用 CSS 逻辑属性表达方向，必须显式按 locale.dir 取反——
    // LTR 下面板贴视口右侧、从右侧滑入用 translateX(100%)；RTL 下面板贴视口
    // 左侧（inset-inline-end 会自动镜像成 left:0），滑入方向也要跟着镜像成
    // translateX(-100%)，否则会出现"面板位置已经镜像到左边，但打开动画却从
    // 右边滑入"的方向不一致。
    const hiddenTransform = track<string>(() => (locale.value.dir === 'rtl' ? 'translateX(-100%)' : 'translateX(100%)'));
    const contentStyle = track<Record<string, any>>(() => ({
        ...style,
        width: `${resizeState.value.width}px`,
        ...(shownVisible.value ? {} : { transform: hiddenTransform.value }),
    }));

    // 快速关闭、过渡被取消或被外部样式禁用时，可能没有 transform transitionend。
    // 等实际动画结束（无动画则下一帧收尾），避免依赖固定时长及重复回调。
    effect(() => {
        if (visible.value || state.value.displayNone || !motion) return;
        let cancelled = false;
        const frame = requestAnimationFrame(() => {
            const animations = contentNode?.getAnimations() ?? [];
            void Promise.allSettled(animations.map((animation) => animation.finished)).then(() => {
                if (cancelled || untrack(() => visible.value) || untrack(() => state.value.displayNone)) return;
                foundation.handleAnimationEnd(false);
                afterVisibleChange?.(false);
            });
        });
        return () => { cancelled = true; cancelAnimationFrame(frame); };
    });

    const customHeader = track<any>(() => (renderHeader ? renderHeader() : undefined));
    const hasHeader = track<boolean>(() => !!customHeader.value || header !== undefined);

    <>
        @if (shouldRender.value) {
            <Portal target={typeof document !== 'undefined' ? document.body : null}>
                <div class={wrapperClasses.value}>
                    <div class={contentClasses.value} style={contentStyle.value} ref={(node: HTMLElement | null) => { contentNode = node; }} onTransitionEnd={motion ? handleContentTransitionEnd : undefined}>
                        @if (resizable) {
                            <div class="lotus-sidebar-container-resize-handle" onMouseDown={handleResizeHandleDown} />
                        }
                        <div class="lotus-sidebar-container-inner">
                            <div class="lotus-sidebar-container-header-slot">
                                @if (customHeader.value) {
                                    <>{customHeader.value}</>
                                } @else {
                                    <>{header}</>
                                }
                            </div>
                            @if (!hasHeader.value) {
                                <div class="lotus-sidebar-container-header">
                                    <div class="lotus-sidebar-container-title">{title}</div>
                                    @if (showClose) {
                                        <button type="button" class="lotus-sidebar-container-close" aria-label={locale.value.Sidebar.close} onClick={handleCancel}>
                                            <IconClose />
                                        </button>
                                    }
                                </div>
                            }
                            <div class="lotus-sidebar-container-body">
                                {children}
                            </div>
                        </div>
                    </div>
                </div>
            </Portal>
        }

        <style>
            .lotus-sidebar-container-wrapper {
                position: fixed;
                inset: 0;
                pointer-events: none;
                z-index: var(--lotus-z-modal, 1000);
            }

            .lotus-sidebar-container {
                position: absolute;
                top: 0;
                inset-inline-end: 0;
                height: 100%;
                pointer-events: auto;
                background: var(--lotus-color-bg-1);
                box-shadow: var(--lotus-shadow-elevated);
                opacity: 0;
                transition: transform 0.25s ease, opacity 0.25s ease;
            }

            .lotus-sidebar-container-visible {
                transform: translateX(0);
                opacity: 1;
            }

            .lotus-sidebar-container-no-motion {
                transition: none;
            }

            .lotus-sidebar-container-resizing {
                transition: none;
                user-select: none;
            }

            .lotus-sidebar-container-resize-handle {
                position: absolute;
                top: 0;
                inset-inline-start: -3px;
                width: 6px;
                height: 100%;
                cursor: ew-resize;
                z-index: 1;
            }

            .lotus-sidebar-container-inner {
                display: flex;
                flex-direction: column;
                height: 100%;
            }

            .lotus-sidebar-container-header-slot:empty {
                display: none;
            }

            .lotus-sidebar-container-header {
                position: relative;
                display: flex;
                align-items: center;
                justify-content: space-between;
                padding: var(--lotus-spacing-base) var(--lotus-spacing-base-loose);
                flex-shrink: 0;
            }

            .lotus-sidebar-container-title {
                font-size: var(--lotus-font-h5-size);
                font-weight: 600;
                color: var(--lotus-color-text-0);
            }

            .lotus-sidebar-container-close {
                display: flex;
                align-items: center;
                justify-content: center;
                width: 24px;
                height: 24px;
                border-radius: var(--lotus-border-radius-small);
                border: none;
                background: transparent;
                color: var(--lotus-color-text-2);
                cursor: pointer;
                flex-shrink: 0;
            }

            .lotus-sidebar-container-close:hover {
                background: var(--lotus-color-fill-0);
                color: var(--lotus-color-text-0);
            }

            .lotus-sidebar-container-body {
                flex: 1;
                overflow: auto;
                padding: 0 var(--lotus-spacing-base-loose) var(--lotus-spacing-base-loose);
            }
        </style>
    </>
}
