import { track, type Tracked } from 'ripple';
import * as RippleRuntime from 'ripple';
import { IconInfoCircle, IconTickCircle, IconAlertTriangle, IconAlertCircle, IconHelpCircle } from '@lotus/icons';
import { ModalConfirmFoundation, type ModalConfirmState } from '@lotus/foundation/show/modal';
import { ModalDialog, type ModalProps } from './index.tsrx';

export type ModalConfirmType = 'info' | 'success' | 'warning' | 'error' | 'confirm';

export interface ModalConfirmProps extends Omit<ModalProps, 'visible' | 'onOk' | 'onCancel'> {
    content?: any;
    type?: ModalConfirmType;
    onOk?: (event: MouseEvent) => unknown;
    onCancel?: (event: MouseEvent) => unknown;
}

export interface ModalConfirmResult {
    update: (config: Partial<ModalConfirmProps>) => void;
    destroy: () => void;
}

const instances = new Set<ModalConfirmResult>();
const EMPTY_RESULT: ModalConfirmResult = { update: () => {}, destroy: () => {} };

function ConfirmIcon({ type }: { type: Tracked<ModalConfirmType> }) @{
    <>
        <span class={['lotus-modal-confirm-icon', `lotus-modal-confirm-icon-${type.value}`].join(' ')} aria-hidden="true">
            @if (type.value === 'success') { <IconTickCircle /> }
            @else if (type.value === 'warning') { <IconAlertTriangle /> }
            @else if (type.value === 'error') { <IconAlertCircle /> }
            @else if (type.value === 'confirm') { <IconHelpCircle /> }
            @else { <IconInfoCircle /> }
        </span>
        <style>
            .lotus-modal-confirm-icon { display: flex; color: var(--lotus-color-info); }
            .lotus-modal-confirm-icon-success { color: var(--lotus-color-success); }
            .lotus-modal-confirm-icon-warning { color: var(--lotus-color-warning); }
            .lotus-modal-confirm-icon-error { color: var(--lotus-color-danger); }
            .lotus-modal-confirm-icon-confirm { color: var(--lotus-color-warning); }
        </style>
    </>
}

function ConfirmRoot({
    initialConfig, foundation, register, afterClose,
}: {
    initialConfig: ModalConfirmProps;
    foundation: ModalConfirmFoundation;
    register: (update: (config: ModalConfirmProps, state: ModalConfirmState) => void) => void;
    afterClose: () => void;
}) @{
    const config = track(initialConfig);
    const state = track<ModalConfirmState>({ visible: true, pending: null });
    register((nextConfig, nextState) => { config.value = nextConfig; state.value = nextState; });
    const type = track(() => config.value.type ?? 'confirm');
    const defaultIcon = <ConfirmIcon type={type} />;
    const options = track<ModalProps>(() => ({
        ...config.value,
        visible: state.value.visible,
        children: config.value.content,
        icon: config.value.icon === undefined ? defaultIcon : config.value.icon,
        confirmLoading: config.value.confirmLoading ?? state.value.pending === 'ok',
        cancelLoading: config.value.cancelLoading ?? state.value.pending === 'cancel',
        onOk: (event: MouseEvent) => { foundation.invoke('ok', () => config.value.onOk?.(event)); },
        onCancel: (event: MouseEvent) => { foundation.invoke('cancel', () => config.value.onCancel?.(event)); },
        afterClose,
    }));
    <ModalDialog options={options} />
}

export function openModal(type: ModalConfirmType, options: ModalConfirmProps = {}): ModalConfirmResult {
    if (typeof document === 'undefined') return EMPTY_RESULT;
    let config: ModalConfirmProps = {
        type,
        ...options,
        ...(type === 'error' ? { okButtonProps: { type: 'danger', ...options.okButtonProps } } : {}),
    };
    let state: ModalConfirmState = { visible: true, pending: null };
    let updateRoot: ((config: ModalConfirmProps, state: ModalConfirmState) => void) | undefined;
    let unmount: (() => void) | undefined;
    let closed = false;
    const container = document.createElement('div');
    container.className = 'lotus-modal-root';
    document.body.appendChild(container);
    const foundation = new ModalConfirmFoundation((next) => {
        state = next;
        updateRoot?.(config, state);
    });
    const result: ModalConfirmResult = {
        update: (patch) => {
            if (closed || !state.visible) return;
            config = { ...config, ...patch };
            updateRoot?.(config, state);
        },
        destroy: () => foundation.close(),
    };
    function afterClose() {
        if (closed) return;
        closed = true;
        foundation.dispose();
        instances.delete(result);
        try {
            if (config.afterClose) config.afterClose();
        } finally {
            // 等关闭状态提交完再卸载，避免在当前响应式 effect 内销毁自身。
            queueMicrotask(() => { if (unmount) unmount(); container.remove(); });
        }
    }
    try {
        unmount = (RippleRuntime as any).mount(ConfirmRoot as any, {
            target: container,
            props: {
                initialConfig: config,
                foundation,
                register: (update: typeof updateRoot) => { updateRoot = update; },
                afterClose,
            },
        });
        instances.add(result);
    } catch (error) {
        foundation.dispose();
        container.remove();
        throw error;
    }
    return result;
}

export function destroyAllModals(): void {
    for (const instance of [...instances]) instance.destroy();
}
