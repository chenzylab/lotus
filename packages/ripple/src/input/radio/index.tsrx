import { track, untrack, effect } from 'ripple';
import { RadioFoundation, type RadioState } from '@lotus/foundation/input/radio';
import { RadioContext } from './radio-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type RadioMode = 'default' | 'advanced';
export type RadioType = 'default' | 'button' | 'card' | 'pureCard';

export interface RadioApi {
    /** 命令式聚焦原生 radio（对齐 Semi 的 ref.current.focus()；与 Input 的
     * getInputApi 同一模式）。`preventScroll` 透传给原生 focus() 的同名选项。 */
    focus: (options?: { preventScroll?: boolean }) => void;
    /** 命令式移出焦点，同上。 */
    blur: () => void;
}

export interface RadioProps {
    children?: any;
    checked?: MaybeTracked<boolean>;
    defaultChecked?: boolean;
    disabled?: MaybeTracked<boolean>;
    extra?: any;
    /** extra 副文本的 id，配合 aria-describedby 建立语义关联；不传则自动生成。 */
    extraId?: string;
    /** 包裹内容（children + extra）容器的类名。 */
    addonClassName?: string;
    /** 包裹内容容器的内联样式。 */
    addonStyle?: Record<string, any>;
    /** addon 容器的 id，配合 aria-labelledby 建立语义关联；不传则自动生成。 */
    addonId?: string;
    autoFocus?: boolean;
    mode?: RadioMode;
    /** 视觉变体（对齐 Semi）。在 RadioGroup 内使用时由 Group 的 type 接管，
     * 此 prop 被忽略；单独使用时生效。 */
    type?: RadioType;
    /** displayMode="vertical" 时 display:block，让 Radio 独占一行（对齐 Semi）。 */
    displayMode?: 'vertical' | '';
    value?: string | number;
    name?: string;
    getRadioApi?: (api: RadioApi) => void;
    onChange?: (checked: boolean) => void;
    onMouseEnter?: (event: MouseEvent) => void;
    onMouseLeave?: (event: MouseEvent) => void;
    'aria-label'?: string;
    style?: Record<string, any>;
    class?: string;
}

let radioIdCounter = 0;

export function Radio({
    children,
    checked: checkedProp,
    defaultChecked = false,
    disabled: disabledProp = false,
    extra,
    extraId,
    addonClassName,
    addonStyle,
    addonId,
    autoFocus = false,
    mode = 'default',
    type = 'default',
    displayMode,
    value,
    name,
    getRadioApi,
    onChange,
    onMouseEnter,
    onMouseLeave,
    'aria-label': ariaLabel,
    style,
    class: className,
}: RadioProps) @{
    const checked = track(() => resolveProp(checkedProp));
    const disabled = track(() => !!resolveProp(disabledProp));
    const contextTracked = RadioContext.get();
    let radioEl: HTMLInputElement | null = null;
    const resolvedExtraId = extraId ?? (extra != null ? `lotus-radio-extra-${++radioIdCounter}` : undefined);
    const resolvedAddonId = addonId ?? ((children != null || extra != null) ? `lotus-radio-addon-${++radioIdCounter}` : undefined);

    getRadioApi?.({
        focus: (options) => radioEl?.focus(options),
        blur: () => radioEl?.blur(),
    });

    // Group 内使用时，选中态与 disabled 都由 Context 接管，自身 props 被忽略
    // （对齐 Semi："在 Group 中使用时无效"，同 Checkbox 的处理方式）。
    const inGroup = track(() => contextTracked != null);
    const groupChecked = track(() => value !== undefined && contextTracked?.value.value === value);
    const groupDisabled = track(() => contextTracked?.value.disabled ?? false);
    const groupName = track(() => contextTracked?.value.name);
    // Group 内使用时 type 由 Context 接管，自身 type prop 被忽略（同 checked/
    // disabled 的既有规则）；单独使用时用自己的 type，默认 default（对齐
    // Semi 单体 Radio 也能独立设置 type，此前 lotus 曾把这个能力限定为只能
    // 通过 RadioGroup 设置，现按 Semi 行为重新开放；buttonSize 只在
    // RadioGroup 场景下有意义，单体 type="button" 时用固定的 'middle'，
    // 对齐 Semi 单体 Radio 没有独立的 buttonSize prop）。
    const effectiveType = track(() => inGroup.value ? (contextTracked?.value.type ?? 'default') : type);
    const groupButtonSize = track(() => contextTracked?.value.buttonSize ?? 'middle');
    const isButtonType = track(() => effectiveType.value === 'button');
    const isCardType = track(() => effectiveType.value === 'card' || effectiveType.value === 'pureCard');
    const isPureCardType = track(() => effectiveType.value === 'pureCard');

    // track() 而非普通 const——见 input/index.tsrx 同名注释，受控身份要能随
    // checked 的 undefined↔有值 变化重新判定，否则外部表单 reset 无法清空展示值。
    const isControlled = track<boolean>(() => inGroup.value || checked.value !== undefined);
    const state = track<RadioState>({
        checked: isControlled.value ? !!checked.value : defaultChecked,
        disabled: disabled.value,
    });

    const foundation = new RadioFoundation({
        getState: () => untrack(() => ({ ...state.value, disabled: disabled.value })),
        setState: (patch: Partial<RadioState>) => { state.value = { ...state.value, ...patch }; },
    });

    // 一旦组件经历过"非受控切换 state.checked → 被外部 checked 变为受控 →
    // 又变回 undefined"，如果不同步，切回非受控展示时 state.checked 会残留
    // 陈旧值。只针对 checked prop 本身（不涉及 inGroup，理由同 Checkbox）。
    // 详见 input-number/index.tsrx 同名注释与
    // specs/cross-cutting/foundation-adapter-pattern.md。
    const hasBeenControlled = track<boolean>(false);
    effect(() => {
        if (checked.value !== undefined) {
            hasBeenControlled.value = true;
            untrack(() => { state.value = { ...state.value, checked: !!checked.value }; });
        } else if (untrack(() => hasBeenControlled.value)) {
            untrack(() => { state.value = { ...state.value, checked: false }; });
        }
    });

    const displayChecked = track<boolean>(() => (inGroup.value ? groupChecked.value : isControlled.value ? !!checked.value : state.value.checked));
    const effectiveDisabled = track<boolean>(() => inGroup.value ? groupDisabled.value || disabled.value : disabled.value);
    const effectiveName = track<string | undefined>(() => inGroup.value ? groupName.value : name);

    const handleClick = () => {
        if (inGroup.value) {
            if (effectiveDisabled.value || value === undefined) return;
            const ctx = untrack(() => contextTracked);
            ctx?.value.onItemSelect(value);
            return;
        }
        foundation.handleToggle(isControlled.value, mode === 'advanced', onChange);
    };

    const classes = track<string>(() =>
        [
            'lotus-radio',
            displayChecked.value ? 'lotus-radio-checked' : '',
            effectiveDisabled.value ? 'lotus-radio-disabled' : '',
            isButtonType.value ? 'lotus-radio-buttonType' : '',
            isButtonType.value ? `lotus-radio-buttonType-${groupButtonSize.value}` : '',
            isCardType.value ? 'lotus-radio-cardType' : '',
            isCardType.value && displayChecked.value ? 'lotus-radio-cardType-checked' : '',
            isCardType.value && effectiveDisabled.value ? 'lotus-radio-cardType-disabled' : '',
            displayMode === 'vertical' ? 'lotus-radio-vertical' : '',
            className ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    <>
        <label
            class={classes.value}
            style={style}
            role={inGroup.value ? 'listitem' : undefined}
            onClick={(event: MouseEvent) => { event.preventDefault(); handleClick(); }}
            onMouseEnter={(event: MouseEvent) => onMouseEnter?.(event)}
            onMouseLeave={(event: MouseEvent) => onMouseLeave?.(event)}
        >
            <input
                ref={(node: HTMLInputElement) => { radioEl = node; }}
                type="radio"
                class="lotus-radio-native"
                checked={displayChecked.value}
                disabled={effectiveDisabled.value}
                name={effectiveName.value}
                autofocus={autoFocus}
                aria-label={ariaLabel}
                aria-labelledby={resolvedAddonId}
                aria-describedby={resolvedExtraId}
            />
            @if (!isButtonType.value) {
                <span class={['lotus-radio-dot', isPureCardType.value ? 'lotus-radio-dot-pureCardType' : ''].filter(Boolean).join(' ')} />
            }
            @if (children != null || extra != null) {
                <span id={resolvedAddonId} class={['lotus-radio-content', addonClassName ?? ''].filter(Boolean).join(' ')} style={addonStyle}>
                    @if (children != null) {
                        <span class="lotus-radio-label">{children}</span>
                    }
                    @if (extra != null) {
                        <span id={resolvedExtraId} class={['lotus-radio-extra', isCardType.value && children == null ? 'lotus-radio-extra-noChildren' : ''].filter(Boolean).join(' ')}>{extra}</span>
                    }
                </span>
            }
        </label>

        <style>
            .lotus-radio {
                position: relative;
                display: inline-flex;
                align-items: flex-start;
                gap: 8px;
                cursor: pointer;
                user-select: none;
            }

            .lotus-radio-vertical {
                display: block;
            }

            .lotus-radio-native {
                position: absolute;
                width: 1px;
                height: 1px;
                margin: -1px;
                overflow: hidden;
                clip: rect(0, 0, 0, 0);
                white-space: nowrap;
                border: 0;
                padding: 0;
                pointer-events: none;
            }

            .lotus-radio-dot {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                flex-shrink: 0;
                width: 16px;
                height: 16px;
                margin-top: 2px;
                box-sizing: border-box;
                border: var(--lotus-border-width-control) solid var(--lotus-color-border);
                border-radius: var(--lotus-border-radius-circle);
                background: var(--lotus-color-bg-1);
                transition: border-color 0.2s ease;
            }

            .lotus-radio-dot::after {
                content: '';
                width: 8px;
                height: 8px;
                border-radius: var(--lotus-border-radius-circle);
                background: var(--lotus-color-primary);
                transform: scale(0);
                transition: transform 0.15s ease;
            }

            .lotus-radio:hover .lotus-radio-dot {
                border-color: var(--lotus-color-primary);
            }

            .lotus-radio-checked .lotus-radio-dot {
                border-color: var(--lotus-color-primary);
            }

            .lotus-radio-checked .lotus-radio-dot::after {
                transform: scale(1);
            }

            .lotus-radio-disabled {
                cursor: not-allowed;
            }

            .lotus-radio-disabled .lotus-radio-dot {
                border-color: var(--lotus-color-border);
                background: var(--lotus-color-disabled-bg);
            }

            .lotus-radio-disabled .lotus-radio-dot::after {
                background: var(--lotus-color-text-3);
            }

            .lotus-radio-content {
                display: flex;
                flex-direction: column;
                gap: 2px;
            }

            .lotus-radio-label {
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-0);
                line-height: 16px;
            }

            .lotus-radio-disabled .lotus-radio-label {
                color: var(--lotus-color-disabled-text);
            }

            .lotus-radio-extra {
                font-size: var(--lotus-font-label-size);
                color: var(--lotus-color-text-2);
            }

            /* ---- buttonType：分段按钮式，选中项渲染实心背景高亮（对齐 Semi） ---- */
            .lotus-radio-buttonType {
                gap: 0;
                align-items: center;
                justify-content: center;
                padding: 0 var(--lotus-spacing-base);
                border-radius: var(--lotus-border-radius-small);
                font-weight: var(--lotus-font-weight-semibold);
                color: var(--lotus-color-text-1);
                transition: background-color 0.2s ease, color 0.2s ease;
            }

            .lotus-radio-buttonType-small { height: var(--lotus-height-control-small); font-size: var(--lotus-font-label-size); }
            .lotus-radio-buttonType-middle { height: var(--lotus-height-control-default); font-size: var(--lotus-font-body-size); }
            .lotus-radio-buttonType-large { height: var(--lotus-height-control-large); font-size: var(--lotus-font-body-size); }

            .lotus-radio-buttonType:hover:not(.lotus-radio-disabled) {
                background: var(--lotus-color-fill-1);
            }

            .lotus-radio-buttonType.lotus-radio-checked {
                background: var(--lotus-color-bg-1);
                color: var(--lotus-color-primary);
                box-shadow: var(--lotus-shadow-elevated);
            }

            .lotus-radio-buttonType.lotus-radio-disabled {
                color: var(--lotus-color-disabled-text);
                cursor: not-allowed;
            }

            /* ---- cardType / pureCardType：带背景边框的卡片样式（对齐 Semi，与 Checkbox 同一设计） ---- */
            .lotus-radio-cardType {
                align-items: flex-start;
                box-sizing: border-box;
                border-radius: var(--lotus-border-radius-small);
                padding: var(--lotus-spacing-base-tight) var(--lotus-spacing-base);
                background: transparent;
                border: var(--lotus-border-width-control) solid transparent;
                transition: background-color 0.2s ease, border-color 0.2s ease;
            }

            .lotus-radio-cardType:hover:not(.lotus-radio-cardType-disabled) {
                background: var(--lotus-color-fill-0);
            }

            .lotus-radio-cardType:active:not(.lotus-radio-cardType-disabled) {
                background: var(--lotus-color-fill-1);
            }

            .lotus-radio-cardType-checked {
                background: var(--lotus-color-primary-light-default);
                border-color: var(--lotus-color-primary);
            }

            .lotus-radio-cardType-checked:hover {
                background: var(--lotus-color-primary-light-default);
                border-color: var(--lotus-color-primary-hover);
            }

            .lotus-radio-cardType-checked:active {
                background: var(--lotus-color-primary-light-default);
                border-color: var(--lotus-color-primary-active);
            }

            .lotus-radio-cardType-disabled {
                cursor: not-allowed;
            }

            .lotus-radio-cardType-disabled.lotus-radio-cardType-checked {
                background: var(--lotus-color-primary-light-default);
                border-color: var(--lotus-color-disabled-border);
            }

            .lotus-radio-cardType .lotus-radio-dot {
                background: var(--lotus-color-bg-1);
            }

            /* pureCardType：radio 圆点用 opacity+width 隐藏而非 display:none——
               a11y 键盘聚焦依赖 input 的 focus/blur 事件，与 Checkbox 的
               pureCardType 同一取舍。 */
            .lotus-radio-dot-pureCardType {
                opacity: 0;
                width: 0;
                margin-top: 0;
                border: none;
            }

            .lotus-radio-cardType .lotus-radio-content {
                flex: 1;
            }

            .lotus-radio-cardType .lotus-radio-label {
                font-weight: var(--lotus-font-weight-semibold);
            }

            .lotus-radio-extra-noChildren {
                margin-top: 0;
            }
        </style>
    </>
}
