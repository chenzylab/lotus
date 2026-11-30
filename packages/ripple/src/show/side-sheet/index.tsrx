import { track, effect, untrack, Portal } from 'ripple';
import { SideSheetFoundation, initialSideSheetState, type SideSheetState } from '@lotus/foundation/show/side-sheet';
import { getFocusableElements, resolveTabWrapTarget } from '@lotus/foundation/base/focus-trap';
import { lockBodyScroll, unlockBodyScroll } from '@lotus/foundation/base/scroll-lock';
import { IconClose } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { ConfigContext } from '../../other/config-provider/config-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';
import { toCssSize } from '../../_shared/css-size.js';

export type SideSheetPlacement = 'top' | 'right' | 'bottom' | 'left';
export type SideSheetSize = 'small' | 'medium' | 'large';

export interface SideSheetProps {
    visible?: MaybeTracked<boolean>;
    title?: any;
    children?: any;
    footer?: any;
    onCancel?: (event: MouseEvent | KeyboardEvent) => void;
    afterVisibleChange?: (visible: boolean) => void;
    closable?: boolean;
    closeOnEsc?: boolean;
    maskClosable?: boolean;
    mask?: boolean;
    width?: string | number;
    height?: string | number;
    size?: SideSheetSize;
    placement?: SideSheetPlacement;
    zIndex?: number;
    keepDOM?: boolean;
    disableScroll?: boolean;
    bodyStyle?: Record<string, any>;
    headerStyle?: Record<string, any>;
    maskStyle?: Record<string, any>;
    style?: Record<string, any>;
    class?: string;
    /** 自定义关闭按钮图标，默认 IconClose（对齐 Semi closeIcon）。 */
    closeIcon?: any;
    /** 浮层挂载的目标容器，不传则读取 ConfigProvider 全局默认值，最终兜底 document.body（对齐 Semi getPopupContainer）。 */
    getPopupContainer?: () => HTMLElement;
    /** 展开/收起是否带过渡动画（对齐 Semi motion，默认开启）。 */
    motion?: boolean;
    /** placement 为 top/bottom（水平方向）时，是否仍允许通过 width 设置固定宽度
     * （对齐 Semi canVerticalSetWidth）；默认 false，水平方向宽度固定 100%。 */
    canVerticalSetWidth?: boolean;
    'aria-label'?: string;
}

const SIZE_WIDTH: Record<SideSheetSize, string> = {
    small: '448px',
    medium: '684px',
    large: '920px',
};

const SIZE_HEIGHT: Record<SideSheetSize, string> = {
    small: '448px',
    medium: '684px',
    large: '920px',
};

function isVerticalPlacement(placement: SideSheetPlacement): boolean {
    return placement === 'left' || placement === 'right';
}

let sideSheetIdCounter = 0;

export function SideSheet({
    visible: visibleProp = false,
    title,
    children,
    footer,
    onCancel,
    afterVisibleChange,
    closable = true,
    closeOnEsc = false,
    maskClosable = true,
    mask = true,
    width,
    height,
    size = 'small',
    placement = 'right',
    zIndex = 1000,
    keepDOM = false,
    disableScroll = true,
    bodyStyle,
    headerStyle,
    maskStyle,
    style,
    class: className,
    closeIcon,
    getPopupContainer,
    motion = true,
    canVerticalSetWidth = false,
    'aria-label': ariaLabel,
}: SideSheetProps) @{
    const visible = track(() => !!resolveProp(visibleProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    // dialog 用 aria-labelledby 关联标题（无 aria-label 时），id 按实例自增
    const dialogId = `lotus-side-sheet-${++sideSheetIdCounter}`;
    const configTracked = ConfigContext.get();

    const state = track<SideSheetState>(initialSideSheetState(untrack(() => visible.value)));

    const foundation = new SideSheetFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<SideSheetState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });

    function resolvePortalTarget(): HTMLElement | null {
        const configured = getPopupContainer ?? configTracked?.value.getPopupContainer;
        if (configured) return configured();
        return typeof document !== 'undefined' ? document.body : null;
    }

    const contentNode = track<HTMLDivElement | null>(null);
    let prevFocusElement: HTMLElement | null = null;

    effect(() => {
        if (visible.value) {
            untrack(() => foundation.handleShow());
        } else if (!motion) {
            // 无动画时不会触发 onTransitionEnd，直接同步走完“动画结束”状态迁移
            // （对齐 Semi CSSAnimation 在 motion=false 时同步调用 onAnimationEnd，
            // 同 Modal 的处理方式）。
            untrack(() => foundation.handleAnimationEnd(false));
        }
    });

    effect(() => {
        if (!untrack(() => disableScroll)) return;
        if (visible.value) {
            lockBodyScroll();
            return () => unlockBodyScroll();
        }
    });

    // 焦点管理对齐 Modal 的处理水平（Semi 自身在 SideSheet 上未实现，本次主动补齐）：
    // 打开时记录触发前焦点并把焦点移入面板，Tab 键在面板内循环，关闭动画结束后归还焦点。
    effect(() => {
        const container = contentNode.value;
        if (!visible.value || !container) return;
        prevFocusElement = untrack(() => document.activeElement instanceof HTMLElement ? document.activeElement : null);
        if (prevFocusElement && container.contains(prevFocusElement)) return;
        const focusable = getFocusableElements(container);
        (focusable[0] ?? container).focus({ preventScroll: true });
    });

    function handleContentKeyDown(event: KeyboardEvent) {
        if (event.key !== 'Tab') return;
        const container = contentNode.value;
        if (!container) return;
        const focusable = getFocusableElements(container);
        const target = resolveTabWrapTarget(focusable, document.activeElement, event.shiftKey);
        if (target) {
            event.preventDefault();
            target.focus({ preventScroll: true });
        }
    }

    function handleContentTransitionEnd() {
        if (!visible.value) {
            foundation.handleAnimationEnd(false);
            prevFocusElement?.focus({ preventScroll: true });
            afterVisibleChange?.(false);
        }
    }

    function handleCancel(event: MouseEvent | KeyboardEvent) {
        onCancel?.(event);
    }

    function handleMaskClick(event: MouseEvent) {
        if (!maskClosable) return;
        const target = event.target as HTMLElement;
        if (target.classList.contains('lotus-side-sheet-content') || target.closest('.lotus-side-sheet-content')) return;
        handleCancel(event);
    }

    effect(() => {
        const handleKeyDown = (event: KeyboardEvent) => {
            if (!closeOnEsc) return;
            if (!untrack(() => visible.value)) return;
            if (event.key === 'Escape') handleCancel(event);
        };
        window.addEventListener('keydown', handleKeyDown);
        return () => window.removeEventListener('keydown', handleKeyDown);
    });

    // 对齐 Semi shouldRender：受控 visible 为 true 或 keepDOM 时始终渲染；否则退化
    // 为"还在播放关闭动画（displayNone 还没置 true）就先别卸载"（motion=false 时
    // displayNone 会同步置 true，等价于 visible 一变 false 就立即卸载）。
    const shouldRender = track<boolean>(() => visible.value || keepDOM || (motion && !state.value.displayNone));

    const maskClasses = track<string>(() =>
        [
            'lotus-side-sheet-mask',
            visible.value ? 'lotus-side-sheet-mask-visible' : '',
            keepDOM && !visible.value ? 'lotus-side-sheet-hidden' : '',
            motion ? '' : 'lotus-side-sheet-no-motion',
        ].filter(Boolean).join(' '),
    );

    // RTL 方向读 locale.dir（对齐 DatePicker/Modal 等已有组件的既有模式）。
    // 只加 direction:rtl + 标题文字对齐镜像（对齐 semi-foundation
    // sideSheet/rtl.scss 一手来源）——placement="left"/"right" 本身不因
    // RTL 互换视觉位置，Semi 源码确认 class 直接用原始 placement 值生成，
    // RTL 不改变 SideSheet 挂载的物理侧边。
    const isRtl = track<boolean>(() => locale.value.dir === 'rtl');

    const contentClasses = track<string>(() =>
        [
            'lotus-side-sheet-content',
            `lotus-side-sheet-content-${placement}`,
            visible.value ? 'lotus-side-sheet-content-visible' : '',
            keepDOM && !visible.value ? 'lotus-side-sheet-hidden' : '',
            motion ? '' : 'lotus-side-sheet-no-motion',
            isRtl.value ? 'lotus-side-sheet-rtl' : '',
            className ?? '',
        ].filter(Boolean).join(' '),
    );

    const contentStyle = track<Record<string, any>>(() => {
        const vertical = isVerticalPlacement(placement);
        return {
            ...style,
            width: (vertical || canVerticalSetWidth) ? toCssSize(width ?? SIZE_WIDTH[size]) : undefined,
            height: !vertical ? toCssSize(height ?? SIZE_HEIGHT[size]) : undefined,
        };
    });

    <>
        @if (shouldRender.value) {
            <Portal target={resolvePortalTarget()}>
                @if (mask) {
                    <div class={maskClasses.value} style={{ zIndex, ...maskStyle }} aria-hidden="true" onClick={handleMaskClick} />
                }
                <div
                    class={contentClasses.value}
                    style={{ zIndex: zIndex + 1, ...contentStyle.value }}
                    role="dialog"
                    aria-modal="true"
                    tabIndex={-1}
                    aria-label={ariaLabel}
                    aria-labelledby={!ariaLabel && title !== undefined ? `${dialogId}-title` : undefined}
                    onClick={(e: MouseEvent) => e.stopPropagation()}
                    onTransitionEnd={handleContentTransitionEnd}
                    onKeyDown={handleContentKeyDown}
                    ref={(node: HTMLDivElement | null) => { contentNode.value = node; }}
                >
                    @if (title !== undefined) {
                        <div class="lotus-side-sheet-header" style={headerStyle} role="heading" aria-level={1}>
                            <div class="lotus-side-sheet-title" id={`${dialogId}-title`}>{resolveProp(title)}</div>
                        </div>
                    }
                    @if (closable) {
                        <button type="button" class="lotus-side-sheet-close" aria-label={locale.value.SideSheet.close} onClick={handleCancel}>
                            {closeIcon ?? <IconClose />}
                        </button>
                    }

                    <div class="lotus-side-sheet-body" style={bodyStyle}>
                        {children}
                    </div>

                    @if (footer !== undefined) {
                        <div class="lotus-side-sheet-footer">{resolveProp(footer)}</div>
                    }
                </div>
            </Portal>
        }

        <style>
            .lotus-side-sheet-mask {
                position: fixed;
                inset: 0;
                background: rgba(0, 0, 0, 0.6);
                opacity: 0;
                transition: opacity 0.18s cubic-bezier(0.25, 0.46, 0.45, 0.94);
            }

            .lotus-side-sheet-mask-visible {
                opacity: 1;
            }

            .lotus-side-sheet-mask.lotus-side-sheet-no-motion {
                transition: none;
            }

            .lotus-side-sheet-content {
                position: fixed;
                display: flex;
                flex-direction: column;
                background: var(--lotus-color-bg-1);
                box-shadow: var(--lotus-shadow-elevated);
                transition: transform 0.18s cubic-bezier(0.25, 0.46, 0.45, 0.94);
                max-width: 100vw;
                max-height: 100vh;
            }

            .lotus-side-sheet-content.lotus-side-sheet-no-motion {
                transition: none;
            }

            /* 与 .lotus-side-sheet-content 同优先级选择器的胜负取决于源码顺序，用
               !important 做确定性覆盖（同 Modal keepDOM 的处理方式，避免未来维护
               时被意外颠倒导致 display:none 失效）。 */
            .lotus-side-sheet-hidden {
                display: none !important;
            }

            .lotus-side-sheet-content-right {
                top: 0;
                right: 0;
                bottom: 0;
                transform: translateX(100%);
            }

            .lotus-side-sheet-content-right.lotus-side-sheet-content-visible {
                transform: translateX(0);
            }

            .lotus-side-sheet-content-left {
                top: 0;
                left: 0;
                bottom: 0;
                transform: translateX(-100%);
            }

            .lotus-side-sheet-content-left.lotus-side-sheet-content-visible {
                transform: translateX(0);
            }

            .lotus-side-sheet-content-top {
                top: 0;
                left: 0;
                right: 0;
                width: 100%;
                transform: translateY(-100%);
            }

            .lotus-side-sheet-content-top.lotus-side-sheet-content-visible {
                transform: translateY(0);
            }

            .lotus-side-sheet-content-bottom {
                bottom: 0;
                left: 0;
                right: 0;
                width: 100%;
                transform: translateY(100%);
            }

            .lotus-side-sheet-content-bottom.lotus-side-sheet-content-visible {
                transform: translateY(0);
            }

            .lotus-side-sheet-header {
                padding: var(--lotus-spacing-base) var(--lotus-spacing-base-loose);
                padding-right: calc(var(--lotus-spacing-base-loose) + 32px);
            }

            .lotus-side-sheet-title {
                font-size: var(--lotus-font-h5-size);
                font-weight: 600;
                color: var(--lotus-color-text-0);
            }

            /* RTL：只加 direction:rtl + 标题文字对齐镜像，对齐 semi-foundation
             * sideSheet/rtl.scss 一手来源——该文件没有对 close 按钮位置或
             * placement 做任何镜像调整，不额外发明 Semi 没有的行为。 */
            .lotus-side-sheet-rtl {
                direction: rtl;
            }

            .lotus-side-sheet-rtl .lotus-side-sheet-title {
                text-align: right;
            }

            .lotus-side-sheet-close {
                position: absolute;
                top: var(--lotus-spacing-base);
                right: var(--lotus-spacing-base);
                display: flex;
                align-items: center;
                justify-content: center;
                width: 24px;
                height: 24px;
                border-radius: var(--lotus-border-radius-small);
                background: transparent;
                border: none;
                cursor: pointer;
                color: var(--lotus-color-text-2);
            }

            .lotus-side-sheet-close:hover {
                background: var(--lotus-color-fill-0);
            }

            .lotus-side-sheet-body {
                flex: 1;
                overflow-y: auto;
                padding: var(--lotus-spacing-base) var(--lotus-spacing-base-loose);
                color: var(--lotus-color-text-0);
                font-size: var(--lotus-font-body-size);
            }

            .lotus-side-sheet-footer {
                display: flex;
                justify-content: flex-end;
                gap: var(--lotus-spacing-tight);
                padding: var(--lotus-spacing-base) var(--lotus-spacing-base-loose);
            }
        </style>
    </>
}
