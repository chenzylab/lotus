import { track, effect, untrack, Portal } from 'ripple';
import { openModal, destroyAllModals, type ModalConfirmProps, type ModalConfirmResult } from './confirm.tsrx';

export type { ModalConfirmProps, ModalConfirmResult, ModalConfirmType } from './confirm.tsrx';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { ConfigContext } from '../../other/config-provider/config-context.js';
import { ModalFoundation, initialModalState, type ModalState } from '@lotus/foundation/show/modal';
import { getFocusableElements, resolveTabWrapTarget } from '@lotus/foundation/base/focus-trap';
import { lockBodyScroll, unlockBodyScroll } from '@lotus/foundation/base/scroll-lock';
import { Button, type ButtonType, type ButtonProps } from '../../basic/button/index.tsrx';
import { IconClose } from '@lotus/icons';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';
import { toCssSize } from '../../_shared/css-size.js';

export type ModalSize = 'small' | 'medium' | 'large' | 'full-width';

export interface ModalProps {
    /** 传入 `track()` 返回的 Tracked 容器本身（而非 `.value` 解出的静态值）
     * 才能让 Modal 持续响应外部状态变化——普通类型的 prop 只在挂载时捕获
     * 一次值，父组件后续更新不会传导到子组件（同 Popover/Tooltip 的
     * `visible` prop 既有模式）。 */
    visible?: MaybeTracked<boolean>;
    title?: any;
    header?: any;
    footer?: any;
    children?: any;
    onOk?: (event: MouseEvent) => void | Promise<any>;
    onCancel?: (event: MouseEvent) => void | Promise<any>;
    afterClose?: () => void;
    closable?: boolean;
    closeOnEsc?: boolean;
    maskClosable?: boolean;
    mask?: MaybeTracked<boolean>;
    width?: string | number;
    height?: string | number;
    size?: ModalSize;
    centered?: boolean;
    fullScreen?: boolean;
    zIndex?: number;
    okText?: string;
    cancelText?: string;
    okType?: ButtonType;
    hasCancel?: boolean;
    confirmLoading?: boolean;
    cancelLoading?: boolean;
    bodyStyle?: Record<string, any>;
    style?: Record<string, any>;
    class?: MaybeTracked<string>;
    /** 自定义标题旁的图标（对齐 Semi icon）。 */
    icon?: any;
    /** 自定义关闭按钮图标（对齐 Semi closeIcon），默认 IconClose。 */
    closeIcon?: any;
    /** 浮层挂载的目标容器，不传则读取 ConfigProvider 全局默认值，最终兜底 document.body（对齐 Semi getPopupContainer）。 */
    getPopupContainer?: () => HTMLElement;
    /** 遮罩自定义样式（对齐 Semi maskStyle）。 */
    maskStyle?: Record<string, any>;
    /** getPopupContainer 挂载到非 document.body 容器时，遮罩/内容是否仍固定定位（对齐 Semi maskFixed）。 */
    maskFixed?: boolean;
    /** 对话框内容容器的自定义类名（对齐 Semi modalContentClass），与顶层 class 分开——
     * class 落在遮罩+内容的外层 wrapper，modalContentClass 只落在内容 div 本身。 */
    modalContentClass?: string;
    /** 展开/收起是否带过渡动画（对齐 Semi motion，默认开启）。 */
    motion?: boolean;
    /** 关闭时是否保留内部 DOM 不销毁（对齐 Semi keepDOM）。 */
    keepDOM?: boolean;
    /** 配合 keepDOM 使用，为 true 时挂载时不立即渲染内容，等首次展开后才渲染（对齐 Semi lazyRender，默认 true）。 */
    lazyRender?: boolean;
    /** 聚焦时是否阻止浏览器自动滚动到视口（对齐 Semi preventScroll），作用于组件内部的 focus 调用。 */
    preventScroll?: boolean;
    /** 底部确认/取消按钮是否撑满容器宽度（对齐 Semi footerFill）。 */
    footerFill?: boolean;
    /** 透传给取消按钮的额外 props（对齐 Semi cancelButtonProps）。 */
    cancelButtonProps?: Partial<ButtonProps>;
    /** 透传给确认按钮的额外 props（对齐 Semi okButtonProps）。 */
    okButtonProps?: Partial<ButtonProps>;
    'aria-label'?: string;
}

const SIZE_WIDTH: Record<ModalSize, string> = {
    small: '448px',
    medium: '684px',
    large: '920px',
    'full-width': 'calc(100vw - 64px)',
};

let modalIdCounter = 0;
const DEFAULT_BUTTON_PROPS: Partial<ButtonProps> = {};
const modalStack: HTMLDivElement[] = [];

export function Modal(props: ModalProps) {
    return <ModalDialog options={props} />;
}

Modal.info = (props: ModalConfirmProps = {}): ModalConfirmResult => openModal('info', props);
Modal.success = (props: ModalConfirmProps = {}): ModalConfirmResult => openModal('success', props);
Modal.warning = (props: ModalConfirmProps = {}): ModalConfirmResult => openModal('warning', props);
Modal.error = (props: ModalConfirmProps = {}): ModalConfirmResult => openModal('error', props);
Modal.confirm = (props: ModalConfirmProps = {}): ModalConfirmResult => openModal('confirm', props);
Modal.destroyAll = destroyAllModals;

export function ModalDialog({ options }: { options: MaybeTracked<ModalProps> }) @{
    const props = track(() => {
        const value = resolveProp(options);
        return {
            ...value,
            closable: value.closable ?? true,
            closeOnEsc: value.closeOnEsc ?? true,
            maskClosable: value.maskClosable ?? true,
            size: value.size ?? 'small',
            centered: value.centered ?? false,
            fullScreen: value.fullScreen ?? false,
            zIndex: value.zIndex ?? 1000,
            okType: value.okType ?? 'primary',
            hasCancel: value.hasCancel ?? true,
            maskFixed: value.maskFixed ?? false,
            motion: value.motion ?? true,
            keepDOM: value.keepDOM ?? false,
            lazyRender: value.lazyRender ?? true,
            footerFill: value.footerFill ?? false,
        };
    });
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    const dialogId = `lotus-modal-${++modalIdCounter}`;
    const configTracked = ConfigContext.get();
    const visible = track(() => !!resolveProp(props.value.visible));
    const state = track<ModalState>(initialModalState(untrack(() => visible.value)));
    const foundation = new ModalFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<ModalState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });
    const hasRenderedOnce = track(false);
    const contentNode = track<HTMLDivElement | null>(null);
    const portalHost = track<HTMLDivElement | null>(null);
    let prevFocusElement: HTMLElement | null = null;
    let wasVisible = untrack(() => visible.value);
    let closeFinished = !wasVisible;

    function resolvePortalTarget(): HTMLElement | null {
        const configured = props.value.getPopupContainer ?? configTracked?.value.getPopupContainer;
        if (configured) return configured();
        return typeof document !== 'undefined' ? document.body : null;
    }

    function usesNonBodyContainer(): boolean {
        const container = resolvePortalTarget();
        return !!container && container !== (typeof document !== 'undefined' ? document.body : null);
    }

    function finishClose() {
        if (visible.value || closeFinished) return;
        closeFinished = true;
        foundation.handleAnimationEnd(false);
        const index = contentNode.value ? modalStack.indexOf(contentNode.value) : -1;
        if (index !== -1) modalStack.splice(index, 1);
        const top = modalStack.at(-1);
        if (prevFocusElement?.isConnected && (!top || top.contains(prevFocusElement))) {
            prevFocusElement.focus({ preventScroll: props.value.preventScroll ?? true });
        }
        const afterClose = props.value.afterClose;
        if (afterClose) afterClose();
    }

    effect(() => {
        const shown = visible.value;
        const motion = props.value.motion;
        if (shown) {
            wasVisible = true;
            closeFinished = false;
            untrack(() => { foundation.handleShow(); hasRenderedOnce.value = true; });
            return;
        }
        if (!wasVisible) return;
        if (!motion) {
            untrack(finishClose);
            return;
        }
        // 防止没有实际过渡、减少动画或容器被隐藏时收不到 transitionend。
        const timer = setTimeout(() => untrack(finishClose), 220);
        return () => clearTimeout(timer);
    });

    effect(() => {
        if (!visible.value) return;
        lockBodyScroll();
        return () => unlockBodyScroll();
    });

    effect(() => {
        const container = contentNode.value;
        if (!visible.value || !container) return;
        modalStack.push(container);
        return () => {
            const index = modalStack.indexOf(container);
            if (index !== -1) modalStack.splice(index, 1);
        };
    });

    effect(() => {
        const container = contentNode.value;
        if (!visible.value || !container) return;
        untrack(() => {
            const active = document.activeElement instanceof HTMLElement ? document.activeElement : null;
            if (active && container.contains(active)) return;
            prevFocusElement = active;
            const focusable = getFocusableElements(container);
            (focusable[0] ?? container).focus({ preventScroll: props.value.preventScroll ?? true });
        });
    });

    function handleContentKeyDown(event: KeyboardEvent) {
        if (event.key !== 'Tab') return;
        const container = contentNode.value;
        if (!container) return;
        const target = resolveTabWrapTarget(getFocusableElements(container), document.activeElement, event.shiftKey);
        if (target) {
            event.preventDefault();
            target.focus({ preventScroll: true });
        }
    }

    function handleContentTransitionEnd(event: TransitionEvent) {
        if (event.target !== contentNode.value) return;
        finishClose();
    }

    function handleOk(event: MouseEvent) {
        const result = props.value.onOk?.(event);
        foundation.invokeOk(result);
    }

    function handleCancel(event: MouseEvent) {
        const result = props.value.onCancel?.(event);
        foundation.invokeCancel(result);
    }

    function handleMaskClick(event: MouseEvent) {
        if (!props.value.maskClosable) return;
        const target = event.target as HTMLElement;
        if (target.classList.contains('lotus-modal-content') || target.closest('.lotus-modal-content')) return;
        handleCancel(event);
    }

    effect(() => {
        const handleKeyDown = (event: KeyboardEvent) => {
            if (!untrack(() => props.value.closeOnEsc && visible.value && modalStack.at(-1) === contentNode.value)) return;
            if (event.key === 'Escape') handleCancel(event as unknown as MouseEvent);
        };
        window.addEventListener('keydown', handleKeyDown);
        return () => window.removeEventListener('keydown', handleKeyDown);
    });

    const shouldRender = track(() => visible.value || (props.value.keepDOM && (!props.value.lazyRender || hasRenderedOnce.value)) || (props.value.motion && !state.value.displayNone));
    // Ripple Portal 切换 target 会销毁子树；移动稳定宿主，保留输入状态和事件根。
    effect(() => {
        if (!shouldRender.value) return;
        const target = resolvePortalTarget();
        if (!target) return;
        untrack(() => {
            let host = portalHost.value;
            if (!host) {
                host = document.createElement('div');
                host.className = 'lotus-modal-portal';
                portalHost.value = host;
            }
            if (host.parentNode === target) return;
            const active = document.activeElement instanceof HTMLElement && host.contains(document.activeElement)
                ? document.activeElement : null;
            target.appendChild(host);
            if (active) active.focus({ preventScroll: props.value.preventScroll ?? true });
        });
    });
    effect(() => () => { untrack(() => portalHost.value)?.remove(); });

    const keptButHidden = track(() => props.value.keepDOM && !visible.value && state.value.displayNone);
    const maskClasses = track(() => [
        'lotus-modal-mask',
        visible.value ? 'lotus-modal-mask-visible' : '',
        props.value.motion ? '' : 'lotus-modal-no-motion',
        keptButHidden.value ? 'lotus-modal-displaynone' : '',
    ].filter(Boolean).join(' '));
    const wrapperClasses = track(() => [
        'lotus-modal-wrapper',
        usesNonBodyContainer() && !props.value.maskFixed ? 'lotus-modal-wrapper-popup' : '',
        props.value.maskFixed ? 'lotus-modal-wrapper-fixed' : '',
        keptButHidden.value ? 'lotus-modal-displaynone' : '',
    ].filter(Boolean).join(' '));
    const isRtl = track(() => locale.value.dir === 'rtl');
    const contentClasses = track(() => [
        'lotus-modal-content',
        visible.value ? 'lotus-modal-content-visible' : '',
        props.value.centered ? 'lotus-modal-centered' : '',
        props.value.fullScreen ? 'lotus-modal-fullscreen' : '',
        props.value.icon ? 'lotus-modal-content-with-icon' : '',
        props.value.motion ? '' : 'lotus-modal-no-motion',
        keptButHidden.value ? 'lotus-modal-displaynone' : '',
        isRtl.value ? 'lotus-modal-rtl' : '',
        resolveProp(props.value.class) ?? '',
        props.value.modalContentClass ?? '',
    ].filter(Boolean).join(' '));
    const contentStyle = track(() => ({
        ...props.value.style,
        width: props.value.fullScreen ? '100%' : toCssSize(props.value.width ?? SIZE_WIDTH[props.value.size]),
        height: props.value.fullScreen ? '100%' : toCssSize(props.value.height),
    }));
    const okLoading = track(() => props.value.confirmLoading ?? state.value.onOkStatus === 'pending');
    const cancelBtnLoading = track(() => props.value.cancelLoading ?? state.value.onCancelStatus === 'pending');
    const hasHeader = track(() => props.value.header !== undefined || props.value.title !== undefined);
    const okType = track(() => props.value.okType);

    <>
        @if (shouldRender.value && portalHost.value) {
            <Portal target={portalHost.value}>
                @if (resolveProp(props.value.mask) ?? true) {
                    <div class={maskClasses.value} style={{ zIndex: props.value.zIndex, ...props.value.maskStyle }} onClick={handleMaskClick} />
                }
                <div class={wrapperClasses.value} style={{ zIndex: props.value.zIndex + 1 }} onClick={handleMaskClick}>
                    <div
                        class={contentClasses.value}
                        style={contentStyle.value}
                        role="dialog"
                        aria-modal="true"
                        aria-label={props.value['aria-label']}
                        aria-labelledby={!props.value['aria-label'] && hasHeader.value && props.value.header === undefined && props.value.title !== undefined ? `${dialogId}-title` : undefined}
                        aria-describedby={`${dialogId}-body`}
                        tabIndex={-1}
                        onClick={(e: MouseEvent) => e.stopPropagation()}
                        onTransitionEnd={handleContentTransitionEnd}
                        onKeyDown={handleContentKeyDown}
                        ref={(node: HTMLDivElement | null) => { contentNode.value = node; }}
                    >
                        @if (props.value.icon) {
                            <span class="lotus-modal-icon">{props.value.icon}</span>
                        }
                        @if (hasHeader.value && props.value.header !== undefined) {
                            <div class="lotus-modal-header">{props.value.header}</div>
                        }
                        @if (hasHeader.value && props.value.header === undefined) {
                            <div class="lotus-modal-header">
                                <div class="lotus-modal-title" id={`${dialogId}-title`}>{resolveProp(props.value.title)}</div>
                            </div>
                        }
                        @if (props.value.closable) {
                            <button type="button" class="lotus-modal-close" aria-label={locale.value.Modal.close} onClick={handleCancel}>
                                {props.value.closeIcon ?? <IconClose />}
                            </button>
                        }
                        <div class="lotus-modal-body" id={`${dialogId}-body`} style={props.value.bodyStyle}>
                            {resolveProp(props.value.children)}
                        </div>
                        @if (props.value.footer !== undefined) {
                            <div class="lotus-modal-footer">{resolveProp(props.value.footer)}</div>
                        }
                        @if (props.value.footer === undefined) {
                            <div class={['lotus-modal-footer', props.value.footerFill ? 'lotus-modal-footer-fill' : ''].filter(Boolean).join(' ')}>
                                @if (props.value.hasCancel) {
                                    @for (const buttonProps of [props.value.cancelButtonProps ?? DEFAULT_BUTTON_PROPS]; key buttonProps) {
                                        <Button theme="light" type="tertiary" loading={cancelBtnLoading} onClick={handleCancel} {...buttonProps}>
                                            {props.value.cancelText ?? locale.value.Modal.cancelText}
                                        </Button>
                                    }
                                }
                                @for (const buttonProps of [props.value.okButtonProps ?? DEFAULT_BUTTON_PROPS]; key buttonProps) {
                                    <Button theme="solid" type={okType} loading={okLoading} onClick={handleOk} {...buttonProps}>
                                        {props.value.okText ?? locale.value.Modal.okText}
                                    </Button>
                                }
                            </div>
                        }
                    </div>
                </div>
            </Portal>
        }

        <style>
            .lotus-modal-mask {
                position: fixed;
                inset: 0;
                background: rgba(0, 0, 0, 0.6);
                opacity: 0;
                transition: opacity 0.2s ease;
            }

            .lotus-modal-mask-visible {
                opacity: 1;
            }

            .lotus-modal-mask.lotus-modal-no-motion {
                transition: none;
            }

            /* 用 !important 而非单类选择器覆盖 .lotus-modal-content/-wrapper/-mask
               的 display 声明——同优先级选择器的胜负取决于源码书写顺序，容易在
               后续维护中被意外颠倒，!important 才是确定性的覆盖手段。 */
            .lotus-modal-displaynone {
                display: none !important;
            }

            .lotus-modal-wrapper {
                position: fixed;
                inset: 0;
                overflow-y: auto;
                display: flex;
                justify-content: center;
                padding: var(--lotus-spacing-extra-loose) 0;
            }

            /* getPopupContainer 挂载到非 document.body 容器且未强制 maskFixed 时，
               遮罩/内容改为相对该容器定位（对齐 Semi .dialog-popup），而非覆盖全视口。 */
            .lotus-modal-wrapper-popup {
                position: absolute;
                overflow: hidden;
            }

            .lotus-modal-wrapper-fixed {
                position: fixed;
                overflow: hidden;
            }

            .lotus-modal-content {
                box-sizing: border-box;
                position: relative;
                display: flex;
                flex-direction: column;
                margin: auto;
                background: var(--lotus-color-bg-1);
                border-radius: var(--lotus-border-radius-medium);
                box-shadow: var(--lotus-shadow-elevated);
                opacity: 0;
                transform: scale(0.9);
                transition: opacity 0.2s ease, transform 0.2s ease;
                max-height: calc(100vh - 64px);
            }

            .lotus-modal-content.lotus-modal-no-motion {
                transition: none;
            }

            .lotus-modal-content-visible {
                opacity: 1;
                transform: scale(1);
            }

            .lotus-modal-content-with-icon {
                padding-left: calc(var(--lotus-spacing-base-loose) + 28px);
            }

            .lotus-modal-icon {
                position: absolute;
                top: var(--lotus-spacing-base);
                left: var(--lotus-spacing-base-loose);
                display: flex;
                align-items: center;
                color: var(--lotus-color-warning);
            }

            .lotus-modal-centered {
                margin-top: auto;
                margin-bottom: auto;
            }

            .lotus-modal-fullscreen {
                max-height: 100%;
                border-radius: 0;
            }

            .lotus-modal-header {
                padding: var(--lotus-spacing-base) var(--lotus-spacing-base-loose);
                padding-right: calc(var(--lotus-spacing-base-loose) + 32px);
            }

            .lotus-modal-title {
                font-size: var(--lotus-font-h5-size);
                font-weight: 600;
                color: var(--lotus-color-text-0);
            }

            .lotus-modal-close {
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

            .lotus-modal-close:hover {
                background: var(--lotus-color-fill-0);
            }

            .lotus-modal-body {
                flex: 1;
                overflow-y: auto;
                padding: var(--lotus-spacing-base) var(--lotus-spacing-base-loose);
                color: var(--lotus-color-text-0);
                font-size: var(--lotus-font-body-size);
            }

            .lotus-modal-footer {
                display: flex;
                justify-content: flex-end;
                gap: var(--lotus-spacing-tight);
                padding: var(--lotus-spacing-base) var(--lotus-spacing-base-loose);
            }

            .lotus-modal-footer-fill {
                justify-content: stretch;
            }

            /* RTL：direction:rtl 让浏览器原生处理文本方向与大多数布局镜像，
             * 这里只补 Semi rtl.scss 里额外手动覆盖的三处——icon 位置/留白、
             * 关闭按钮位置、footer 按钮靠右改靠左（对齐 semi-foundation
             * modal/rtl.scss 一手来源）。 */
            .lotus-modal-rtl {
                direction: rtl;
            }

            .lotus-modal-rtl.lotus-modal-content-with-icon {
                padding-left: var(--lotus-spacing-base-loose);
                padding-right: calc(var(--lotus-spacing-base-loose) + 28px);
            }

            .lotus-modal-rtl .lotus-modal-icon {
                left: auto;
                right: var(--lotus-spacing-base-loose);
            }

            .lotus-modal-rtl .lotus-modal-close {
                right: auto;
                left: var(--lotus-spacing-base);
            }

            .lotus-modal-rtl .lotus-modal-header {
                padding-right: var(--lotus-spacing-base-loose);
                padding-left: calc(var(--lotus-spacing-base-loose) + 32px);
            }

            .lotus-modal-rtl .lotus-modal-footer {
                justify-content: flex-start;
            }

            .lotus-modal-footer-fill > :global(.lotus-button) {
                flex: 1;
            }
        </style>
    </>
}
