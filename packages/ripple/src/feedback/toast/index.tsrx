import { track } from 'ripple';
// mount 只在客户端入口导出（Ripple 0.4 服务端入口没有它），命名空间导入并在调用时读取，避免 SSR 求值模块时报缺失导出
import * as RippleRuntime from 'ripple';
import { ToastListFoundation, type ToastItem, type ToastType, type ToastTheme, type ToastGlobalConfig } from '@lotus/foundation/feedback/toast';
import { IconTickCircle, IconAlertTriangle, IconAlertCircle, IconInfoCircle, IconClose } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { toCssSize } from '../../_shared/css-size.js';

export type { ToastType, ToastItem, ToastTheme, ToastGlobalConfig };

export interface ToastConfig extends ToastGlobalConfig {
    getPopupContainer?: () => HTMLElement | null;
}

export interface ToastOptions extends ToastConfig {
    content: any;
    id?: string;
    showClose?: boolean;
    icon?: any;
    stack?: boolean;
    textMaxWidth?: number | string;
    onClose?: () => void;
}

export interface ToastApi {
    info: (opts: ToastOptions | string) => string;
    success: (opts: ToastOptions | string) => string;
    warning: (opts: ToastOptions | string) => string;
    error: (opts: ToastOptions | string) => string;
    close: (id: string) => void;
    config: (config: ToastConfig) => void;
    destroyAll: () => void;
}

const DEFAULT_ICONS: Record<ToastType, any> = {
    success: <IconTickCircle />,
    warning: <IconAlertTriangle />,
    error: <IconAlertCircle />,
    info: <IconInfoCircle />,
    default: <IconInfoCircle />,
};

let toastIdCounter = 0;
function nextId(): string {
    return `lotus-toast-${++toastIdCounter}`;
}

type ToastUpdateFn = (list: ToastItem[]) => void;
type ToastConfigUpdateFn = (config: ToastGlobalConfig) => void;

interface ToastListRootProps {
    registerController: (fn: ToastUpdateFn) => void;
    registerConfigController: (fn: ToastConfigUpdateFn) => void;
    initialConfig: ToastGlobalConfig;
    foundation: ToastListFoundation;
}

interface ToastMountEntry {
    unmountFn: () => void;
    foundation: ToastListFoundation;
    container: HTMLElement;
}

function resolveWrapperStyle(override: ToastGlobalConfig): Record<string, any> {
    const style: Record<string, any> = {};
    if (override.top !== undefined) style.top = toCssSize(override.top);
    if (override.bottom !== undefined) { style.bottom = toCssSize(override.bottom); style.top = 'auto'; }
    if (override.left !== undefined) { style.left = toCssSize(override.left); style.transform = 'none'; }
    if (override.right !== undefined) { style.right = toCssSize(override.right); style.left = 'auto'; style.transform = 'none'; }
    if (override.zIndex !== undefined) style.zIndex = override.zIndex;
    return style;
}

/**
 * ToastListRoot：命令式挂载的唯一渲染入口，内部创建 track() 状态，
 * 通过 registerController 回调把"更新函数"反向暴露给实例闭包——
 * track() 不能在模块顶层直接使用，这是已验证可行的命令式 API 模式
 * （见 specs/cross-cutting/foundation-adapter-pattern.md 的验证记录）。
 */
export function ToastListRoot({ registerController, registerConfigController, initialConfig, foundation }: ToastListRootProps) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const list = track<Array<ToastItem>>([]);
    const stackHovered = track<boolean>(false);
    const config = track<ToastGlobalConfig>(initialConfig);
    registerController((next: ToastItem[]) => { list.value = next; });
    registerConfigController((next: ToastGlobalConfig) => { config.value = next; });

    function handleClose(id: string) {
        foundation.remove(id);
    }

    const hasStack = track<boolean>(() => list.value.some((item) => item.stack));
    const classes = track<string>(() =>
        ['lotus-toast-wrapper', stackHovered.value ? 'lotus-toast-wrapper-expanded' : ''].filter(Boolean).join(' '),
    );

    <>
        <div
            class={classes.value}
            style={resolveWrapperStyle(config.value)}
            onMouseEnter={() => { stackHovered.value = true; }}
            onMouseLeave={() => { stackHovered.value = false; }}
        >
            @for (const item of list.value; index i; key item.id) {
                <div
                    class={[
                        'lotus-toast',
                        `lotus-toast-${item.type}`,
                        `lotus-toast-theme-${item.theme}`,
                        hasStack.value && !stackHovered.value && i < list.value.length - 1 ? 'lotus-toast-collapsed' : '',
                    ].filter(Boolean).join(' ')}
                    style={{ '--lotus-toast-stack-depth': `${list.value.length - 1 - i}`, maxWidth: typeof item.textMaxWidth === 'number' ? `${item.textMaxWidth}px` : (item.textMaxWidth ?? '') }}
                    role="alert"
                >
                    <span class="lotus-toast-icon">{item.icon ?? DEFAULT_ICONS[item.type]}</span>
                    <div class="lotus-toast-content">{item.content}</div>
                    @if (item.showClose) {
                        <button type="button" class="lotus-toast-close" aria-label={locale.value.Toast.close} onClick={() => handleClose(item.id)}>
                            <IconClose />
                        </button>
                    }
                </div>
            }
        </div>

        <style>
            .lotus-toast-wrapper {
                position: fixed;
                top: 24px;
                left: 50%;
                transform: translateX(-50%);
                z-index: var(--lotus-z-toast);
                display: flex;
                flex-direction: column;
                gap: var(--lotus-spacing-tight);
                align-items: center;
            }

            .lotus-toast {
                display: flex;
                align-items: center;
                gap: 8px;
                min-width: 280px;
                max-width: 480px;
                padding: 12px 16px;
                border-radius: var(--lotus-border-radius-medium);
                background: var(--lotus-color-bg-1);
                box-shadow: var(--lotus-shadow-elevated);
                transition: transform 0.2s ease, opacity 0.2s ease, margin-top 0.2s ease;
            }

            /* stack 折叠态：非最新的通知向上叠放收拢（层叠深度越大偏移越多、
               略微缩小并降低透明度），hover 容器时展开（见 .lotus-toast-wrapper-expanded 重置）。 */
            .lotus-toast-collapsed {
                margin-top: calc(var(--lotus-toast-stack-depth, 0) * -44px);
                transform: scale(calc(1 - var(--lotus-toast-stack-depth, 0) * 0.05));
                opacity: calc(1 - var(--lotus-toast-stack-depth, 0) * 0.15);
            }

            .lotus-toast-wrapper-expanded .lotus-toast-collapsed {
                margin-top: 0;
                transform: none;
                opacity: 1;
            }

            .lotus-toast-icon {
                display: flex;
                align-items: center;
                flex-shrink: 0;
                font-size: 18px;
            }

            .lotus-toast-success .lotus-toast-icon { color: var(--lotus-color-success); }
            .lotus-toast-warning .lotus-toast-icon { color: var(--lotus-color-warning); }
            .lotus-toast-error .lotus-toast-icon { color: var(--lotus-color-danger); }
            .lotus-toast-info .lotus-toast-icon,
            .lotus-toast-default .lotus-toast-icon { color: var(--lotus-color-primary); }

            /* ---- theme=light：各语义色浅底 + 同色边框（对齐 Semi，与 Notification 同一处理） ---- */
            .lotus-toast-theme-light.lotus-toast-success {
                background: var(--lotus-color-success-light-default);
                border: 1px solid var(--lotus-color-success);
            }
            .lotus-toast-theme-light.lotus-toast-warning {
                background: var(--lotus-color-warning-light-default);
                border: 1px solid var(--lotus-color-warning);
            }
            .lotus-toast-theme-light.lotus-toast-error {
                background: var(--lotus-color-danger-light-default);
                border: 1px solid var(--lotus-color-danger);
            }
            .lotus-toast-theme-light.lotus-toast-info,
            .lotus-toast-theme-light.lotus-toast-default {
                background: var(--lotus-color-info-light-default);
                border: 1px solid var(--lotus-color-primary);
            }

            .lotus-toast-content {
                flex: 1;
                min-width: 0;
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-0);
            }

            .lotus-toast-close {
                display: flex;
                align-items: center;
                justify-content: center;
                flex-shrink: 0;
                width: 20px;
                height: 20px;
                padding: 0;
                border: none;
                background: transparent;
                color: var(--lotus-color-text-1);
                cursor: pointer;
            }
        </style>
    </>
}

export class ToastFactory {
    static create(initialConfig: ToastConfig = {}): ToastApi {
        const mounts = new Map<HTMLElement, ToastMountEntry>();
        const idToFoundation = new Map<string, ToastListFoundation>();
        const configSetters = new Set<ToastConfigUpdateFn>();
        let config = { ...initialConfig };

        function configure(next: ToastConfig): void {
            config = { ...config, ...next };
            for (const setter of configSetters) setter(config);
        }

        function ensureMounted(getPopupContainer?: () => HTMLElement | null): ToastMountEntry {
            const parent = (getPopupContainer && getPopupContainer()) ?? document.body;
            const existing = mounts.get(parent);
            if (existing) return existing;

            const container = document.createElement('div');
            container.className = 'lotus-toast-root';
            parent.appendChild(container);
            let pushUpdate: ToastUpdateFn | null = null;
            const foundation = new ToastListFoundation((list) => {
                // 在 onClose 执行前清理归属，允许回调同步重新打开同 ID。
                const activeIds = new Set(list.map((item) => item.id));
                for (const [id, owner] of idToFoundation) {
                    if (owner === foundation && !activeIds.has(id)) idToFoundation.delete(id);
                }
                if (pushUpdate) pushUpdate(list);
            });
            const unmountFn = (RippleRuntime as any).mount(ToastListRoot as any, {
                target: container,
                props: {
                    registerController: (fn: ToastUpdateFn) => { pushUpdate = fn; },
                    registerConfigController: (fn: ToastConfigUpdateFn) => { configSetters.add(fn); fn(config); },
                    initialConfig: config,
                    foundation,
                },
            });
            const entry: ToastMountEntry = { unmountFn, foundation, container };
            mounts.set(parent, entry);
            return entry;
        }

        function open(type: ToastType, opts: ToastOptions | string): string {
            const resolved: ToastOptions = typeof opts === 'string' ? { content: opts } : opts;
            const positionOverride: ToastGlobalConfig = {};
            if (resolved.top !== undefined) positionOverride.top = resolved.top;
            if (resolved.bottom !== undefined) positionOverride.bottom = resolved.bottom;
            if (resolved.left !== undefined) positionOverride.left = resolved.left;
            if (resolved.right !== undefined) positionOverride.right = resolved.right;
            if (resolved.zIndex !== undefined) positionOverride.zIndex = resolved.zIndex;
            if (Object.keys(positionOverride).length > 0) configure(positionOverride);

            const id = resolved.id ?? nextId();
            // ID 在实例内唯一，重复调用更新原队列，不在另一容器留下同 ID 消息。
            const foundation = idToFoundation.get(id) ?? ensureMounted(resolved.getPopupContainer ?? config.getPopupContainer).foundation;
            idToFoundation.set(id, foundation);
            foundation.add({
                id,
                content: resolved.content,
                type,
                duration: resolved.duration ?? config.duration ?? 3,
                showClose: resolved.showClose ?? false,
                icon: resolved.icon,
                stack: resolved.stack ?? false,
                theme: resolved.theme ?? config.theme ?? 'normal',
                textMaxWidth: resolved.textMaxWidth,
                onClose: resolved.onClose,
            });
            return id;
        }

        return {
            info: (opts) => open('info', opts),
            success: (opts) => open('success', opts),
            warning: (opts) => open('warning', opts),
            error: (opts) => open('error', opts),
            close: (id) => { idToFoundation.get(id)?.remove(id); },
            config: configure,
            destroyAll: () => {
                for (const entry of mounts.values()) {
                    entry.foundation.destroyAll();
                    entry.unmountFn();
                    entry.container.remove();
                }
                mounts.clear();
                idToFoundation.clear();
                configSetters.clear();
            },
        };
    }
}

export const Toast: ToastApi = ToastFactory.create();
