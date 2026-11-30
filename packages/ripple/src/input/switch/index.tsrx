import { track, untrack, effect } from 'ripple';
import { SwitchFoundation, type SwitchState } from '@lotus/foundation/input/switch';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface SwitchProps {
    /** 原生 input 元素的 id（对齐 Semi）。 */
    id?: string;
    /** 受控选中态；随外部状态变化时传 track 容器（全库 MaybeTracked 约定）。 */
    checked?: MaybeTracked<boolean | undefined>;
    defaultChecked?: boolean;
    disabled?: MaybeTracked<boolean>;
    loading?: MaybeTracked<boolean>;
    size?: 'large' | 'default' | 'small';
    checkedText?: any;
    uncheckedText?: any;
    onChange?: (checked: boolean) => void;
    onMouseEnter?: (event: MouseEvent) => void;
    onMouseLeave?: (event: MouseEvent) => void;
    'aria-label'?: string;
    'aria-labelledby'?: string;
    /** 关联描述性文本的 id（对齐 Semi）。 */
    'aria-describedby'?: MaybeTracked<string | undefined>;
    /** 关联校验错误信息的 id（对齐 Semi）。 */
    'aria-errormessage'?: MaybeTracked<string | undefined>;
    /** 校验失败语义标记（对齐 Semi）。 */
    'aria-invalid'?: MaybeTracked<string | boolean | undefined>;
    style?: Record<string, any>;
    class?: string;
}

export function Switch({
    id,
    checked: checkedProp,
    defaultChecked = false,
    disabled: disabledProp = false,
    loading: loadingProp = false,
    size = 'default',
    checkedText,
    uncheckedText,
    onChange,
    onMouseEnter,
    onMouseLeave,
    'aria-label': ariaLabel,
    'aria-labelledby': ariaLabelledBy,
    'aria-describedby': ariaDescribedBy,
    'aria-errormessage': ariaErrormessage,
    'aria-invalid': ariaInvalid,
    style,
    class: className,
}: SwitchProps) @{
    // track() 而非普通 const——见 input/index.tsrx 同名注释，受控身份要能随
    // checked 的 undefined↔有值 变化重新判定，否则外部表单 reset 无法清空展示值。
    const checked = track<boolean | undefined>(() => resolveProp(checkedProp));
    const disabled = track<boolean>(() => !!resolveProp(disabledProp));
    const loading = track<boolean>(() => !!resolveProp(loadingProp));
    const isControlled = track<boolean>(() => checked.value !== undefined);
    const state = track<SwitchState>({
        checked: untrack(() => (isControlled.value ? !!checked.value : defaultChecked)),
        disabled: untrack(() => disabled.value),
        loading: untrack(() => loading.value),
    });

    const foundation = new SwitchFoundation({
        // disabled/loading 实时读取外部 prop，而非初始化时写死在 state 里的快照。
        getState: () => untrack(() => ({ ...state.value, disabled: disabled.value, loading: loading.value })),
        setState: (patch: Partial<SwitchState>) => { state.value = { ...state.value, ...patch }; },
    });

    // 受控模式下，视觉状态直接跟随外部传入的 checked，不依赖内部 state.checked
    // （Foundation 受控分支不改写 state，见 SwitchFoundation.handleToggle 注释）。
    const displayChecked = track<boolean>(() => (isControlled.value ? !!checked.value : state.value.checked));

    // 一旦组件经历过"非受控切换 state.checked → 被外部 checked 变为受控 →
    // 又变回 undefined"，如果不同步，切回非受控展示时 state.checked 会残留
    // 陈旧值。详见 input-number/index.tsrx 同名注释与
    // specs/cross-cutting/foundation-adapter-pattern.md。
    const hasBeenControlled = track<boolean>(false);
    effect(() => {
        const next = checked.value;
        if (next !== undefined) {
            hasBeenControlled.value = true;
            untrack(() => { state.value = { ...state.value, checked: next }; });
        } else if (untrack(() => hasBeenControlled.value)) {
            untrack(() => { state.value = { ...state.value, checked: false }; });
        }
    });

    // classes 必须是派生 track，不能用普通 const 一次性拼接——普通 const 只在组件
    // setup 阶段计算一次，displayChecked 后续变化不会让它重新求值，视觉会与实际状态
    // 脱节（真机点击实测发现：onChange 正确触发但按钮外观不跟着切换）。同类踩坑详见
    // specs/cross-cutting/foundation-adapter-pattern.md 踩坑 #7。
    const classes = track<string>(() =>
        [
            'lotus-switch',
            `lotus-switch-${size}`,
            displayChecked.value ? 'lotus-switch-checked' : '',
            (disabled.value || loading.value) ? 'lotus-switch-disabled' : '',
            className ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    <>
        <button
            id={id}
            type="button"
            role="switch"
            aria-checked={displayChecked.value}
            aria-label={ariaLabel}
            aria-labelledby={ariaLabelledBy}
            aria-describedby={resolveProp(ariaDescribedBy)}
            aria-errormessage={resolveProp(ariaErrormessage)}
            aria-invalid={resolveProp(ariaInvalid)}
            disabled={disabled.value || loading.value}
            class={classes.value}
            style={style}
            onClick={() => foundation.handleToggle(isControlled.value, onChange)}
            onMouseEnter={(event: MouseEvent) => onMouseEnter?.(event)}
            onMouseLeave={(event: MouseEvent) => onMouseLeave?.(event)}
        >
            <span class="lotus-switch-knob">
                @if (loading.value) {
                    <span class="lotus-switch-spinner" />
                }
            </span>
            @if (checkedText || uncheckedText) {
                <span class="lotus-switch-text">
                    {displayChecked.value ? checkedText : uncheckedText}
                </span>
            }
        </button>

        <style>
            .lotus-switch {
                position: relative;
                display: inline-flex;
                align-items: center;
                box-sizing: border-box;
                border: none;
                border-radius: var(--lotus-border-radius-full);
                background: var(--lotus-color-fill-1);
                cursor: pointer;
                padding: 2px;
                transition: background-color 0.2s ease;
            }

            .lotus-switch-default {
                width: 40px;
                height: 24px;
            }

            .lotus-switch-large {
                width: 48px;
                height: 28px;
            }

            .lotus-switch-small {
                width: 28px;
                height: 16px;
            }

            .lotus-switch-checked {
                background: var(--lotus-color-primary);
            }

            .lotus-switch-checked:hover:not(:disabled) {
                background: var(--lotus-color-primary-hover);
            }

            .lotus-switch:not(.lotus-switch-checked):hover:not(:disabled) {
                background: var(--lotus-color-fill-2);
            }

            .lotus-switch-knob {
                display: flex;
                align-items: center;
                justify-content: center;
                width: 20px;
                height: 20px;
                border-radius: var(--lotus-border-radius-circle);
                background: #ffffff;
                box-shadow: 0 1px 2px rgba(0, 0, 0, 0.15);
                transition: transform 0.2s ease;
            }

            .lotus-switch-small .lotus-switch-knob {
                width: 12px;
                height: 12px;
            }

            .lotus-switch-checked .lotus-switch-knob {
                transform: translateX(16px);
            }

            .lotus-switch-large.lotus-switch-checked .lotus-switch-knob {
                transform: translateX(20px);
            }

            .lotus-switch-small.lotus-switch-checked .lotus-switch-knob {
                transform: translateX(12px);
            }

            .lotus-switch-disabled {
                cursor: not-allowed;
                background: var(--lotus-color-disabled-bg);
            }

            .lotus-switch-disabled.lotus-switch-checked {
                background: var(--lotus-color-primary-disabled);
            }

            .lotus-switch-spinner {
                width: 8px;
                height: 8px;
                border-radius: var(--lotus-border-radius-circle);
                border: 1.5px solid var(--lotus-color-fill-2);
                border-top-color: var(--lotus-color-primary);
                animation: lotus-switch-spin 0.6s linear infinite;
            }

            @keyframes lotus-switch-spin {
                to {
                    transform: rotate(360deg);
                }
            }

            .lotus-switch-text {
                position: absolute;
                font-size: var(--lotus-font-label-size);
                color: #ffffff;
                pointer-events: none;
            }
        </style>
    </>
}
