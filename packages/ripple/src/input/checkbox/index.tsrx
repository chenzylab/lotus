import { track, untrack, effect, type Tracked } from 'ripple';
import { CheckboxFoundation, type CheckboxState } from '@lotus/foundation/input/checkbox';
import { IconTick, IconMinus } from '@lotus/icons';
import { uniqueId } from '../../_shared/unique-id.js';
import { CheckboxContext } from './checkbox-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface CheckboxApi {
    /** 命令式聚焦原生 checkbox（对齐 Semi 的 ref.current.focus()；与 Input 的
     * getInputApi 同一模式）。`preventScroll` 透传给原生 focus() 的同名选项。 */
    focus: (options?: { preventScroll?: boolean }) => void;
    /** 命令式移出焦点，同上。 */
    blur: () => void;
}

export interface CheckboxProps {
    /** 最外层 label 的原生 id（对齐 Semi）。 */
    id?: string;
    children?: any;
    /** 传入 `track()` 返回的 Tracked 容器本身（而非 `.value` 解出的静态值）
     * 才能让 Checkbox 持续响应外部状态变化——尤其是在 `@for` 循环内被容器
     * 组件透传的场景（如 TreeSelect/Cascader 的节点勾选态）。 */
    checked?: MaybeTracked<boolean>;
    defaultChecked?: boolean;
    disabled?: MaybeTracked<boolean>;
    /** 同 `checked`：需要外部状态持续驱动时传 Tracked 容器本身。 */
    indeterminate?: MaybeTracked<boolean>;
    extra?: any;
    /** extra 副文本的 id，配合 aria-describedby 建立语义关联；不传则自动生成。 */
    extraId?: string;
    /** addon（children+extra 容器）的 id，配合 aria-labelledby 建立语义关联；不传则自动生成。 */
    addonId?: string;
    value?: string | number;
    getCheckboxApi?: (api: CheckboxApi) => void;
    onChange?: (checked: boolean) => void;
    onMouseEnter?: (event: MouseEvent) => void;
    onMouseLeave?: (event: MouseEvent) => void;
    /** 覆盖最外层 label 默认的无障碍角色（对齐 Semi，非 Group 场景默认不设置）。 */
    role?: string;
    /** 最外层 label 的 tabIndex，配合自定义 role 把 Checkbox 包装成其它交互语义时使用；
     * 设置后可通过 Enter 键触发切换（对齐 Semi handleEnterPress）。 */
    tabIndex?: number;
    /** 卡片样式变体（对齐 Semi）。在 CheckboxGroup 内使用时由 Group 的 type 接管，
     * 此 prop 被忽略；单独使用时生效。 */
    type?: 'default' | 'card' | 'pureCard';
    'aria-label'?: string;
    style?: Record<string, any>;
    class?: string;
}

export function Checkbox({
    id,
    children,
    checked,
    defaultChecked = false,
    disabled: disabledProp = false,
    indeterminate,
    extra,
    extraId,
    addonId,
    value,
    getCheckboxApi,
    onChange,
    onMouseEnter,
    onMouseLeave,
    role,
    tabIndex,
    type = 'default',
    'aria-label': ariaLabel,
    style,
    class: className,
}: CheckboxProps) @{
    const disabled = track(() => !!resolveProp(disabledProp));
    const contextTracked = CheckboxContext.get();
    let checkboxEl: HTMLInputElement | null = null;
    const resolvedExtraId = extraId ?? (extra != null ? uniqueId('lotus-checkbox-extra') : undefined);
    const resolvedAddonId = addonId ?? ((children != null || extra != null) ? uniqueId('lotus-checkbox-addon') : undefined);

    getCheckboxApi?.({
        focus: (options) => checkboxEl?.focus(options),
        blur: () => checkboxEl?.blur(),
    });

    // Group 内使用时，选中态与 disabled 都由 Context 接管，自身 props 被忽略
    // （对齐 Semi："在 Group 中使用时无效"）；单独使用时才走自身 state。
    const inGroup = track(() => contextTracked != null);
    const groupChecked = track(() => value !== undefined && (contextTracked?.value.value.includes(value) ?? false));
    const groupDisabled = track(() => contextTracked?.value.disabled ?? false);
    // Group 内使用时 type 由 Context 接管，自身 type prop 被忽略（同 checked/
    // disabled 的既有规则）；单独使用时用自己的 type，默认 default（对齐
    // Semi 单体 Checkbox 也能独立设置 type，此前 lotus 曾把这个能力限定为
    // 只能通过 CheckboxGroup 设置，现按 Semi 行为重新开放）。
    const effectiveType = track(() => inGroup.value ? (contextTracked?.value.type ?? 'default') : type);
    const isCardType = track(() => effectiveType.value !== 'default');
    const isPureCardType = track(() => effectiveType.value === 'pureCard');

    // track() 而非普通 const——见 input/index.tsrx 同名注释，受控身份要能随
    // checked 的 undefined↔有值 变化重新判定，否则外部表单 reset 无法清空展示值。
    const isControlled = track<boolean>(() => inGroup.value || resolveProp(checked) !== undefined);
    const state = track<CheckboxState>({
        checked: isControlled.value ? !!resolveProp(checked) : defaultChecked,
        disabled: disabled.value,
    });

    const foundation = new CheckboxFoundation({
        getState: () => untrack(() => ({ ...state.value, disabled: effectiveDisabled.value })),
        setState: (patch: Partial<CheckboxState>) => { state.value = { ...state.value, ...patch }; },
    });

    // 一旦组件经历过"非受控切换 state.checked → 被外部 checked 变为受控 →
    // 又变回 undefined"，如果不同步，切回非受控展示时 state.checked 会残留
    // 陈旧值。只针对 checked prop 本身（不涉及 inGroup——Group 内选中态完全
    // 由 Context 接管，displayChecked 在 inGroup 时不读 state.checked）。
    // 详见 input-number/index.tsrx 同名注释与
    // specs/cross-cutting/foundation-adapter-pattern.md。
    const hasBeenControlled = track<boolean>(false);
    effect(() => {
        const resolvedChecked = resolveProp(checked);
        if (resolvedChecked !== undefined) {
            hasBeenControlled.value = true;
            untrack(() => { state.value = { ...state.value, checked: resolvedChecked }; });
        } else if (untrack(() => hasBeenControlled.value)) {
            untrack(() => { state.value = { ...state.value, checked: false }; });
        }
    });

    const displayChecked = track<boolean>(() => (inGroup.value ? groupChecked.value : isControlled.value ? !!resolveProp(checked) : state.value.checked));
    const effectiveDisabled = track<boolean>(() => inGroup.value ? groupDisabled.value || disabled.value : disabled.value);
    const resolvedIndeterminate = track<boolean>(() => !!resolveProp(indeterminate));

    const handleClick = () => {
        if (inGroup.value) {
            if (effectiveDisabled.value || value === undefined) return;
            const ctx = untrack(() => contextTracked);
            ctx?.value.onItemToggle(value);
            return;
        }
        foundation.handleToggle(isControlled.value, onChange);
    };

    const classes = track<string>(() =>
        [
            'lotus-checkbox',
            displayChecked.value ? 'lotus-checkbox-checked' : '',
            resolvedIndeterminate.value ? 'lotus-checkbox-indeterminate' : '',
            effectiveDisabled.value ? 'lotus-checkbox-disabled' : '',
            isCardType.value ? 'lotus-checkbox-cardType' : '',
            isCardType.value && displayChecked.value ? 'lotus-checkbox-cardType-checked' : '',
            isCardType.value && effectiveDisabled.value ? 'lotus-checkbox-cardType-disabled' : '',
            className ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    <>
        <label
            id={id}
            class={classes.value}
            style={style}
            role={role}
            tabIndex={tabIndex}
            onMouseEnter={onMouseEnter}
            onMouseLeave={onMouseLeave}
            onClick={(event: MouseEvent) => { event.preventDefault(); handleClick(); }}
            onKeyDown={(event: KeyboardEvent) => {
                if (event.key === ' ' && event.target === checkboxEl) {
                    event.preventDefault();
                    handleClick();
                    return;
                }
                // 对齐 Semi handleEnterPress 的语义（外层容器可通过 Enter 键触发
                // 切换），但改用 keydown 而非 Semi 原本的 keypress——keypress 是
                // 已废弃事件，真机验证（CDP 派发的 Enter 按键）确认现代浏览器
                // 完全不再触发它，keydown 才是可靠的等价实现。
                if (tabIndex === undefined) return;
                if (event.key === 'Enter') handleClick();
            }}
        >
            <input
                ref={(node: HTMLInputElement) => { checkboxEl = node; }}
                type="checkbox"
                class="lotus-checkbox-native"
                checked={displayChecked.value}
                disabled={effectiveDisabled.value}
                aria-label={ariaLabel}
                aria-labelledby={resolvedAddonId}
                aria-describedby={resolvedExtraId}
            />
            <span class={['lotus-checkbox-box', isPureCardType.value ? 'lotus-checkbox-box-pureCardType' : ''].filter(Boolean).join(' ')}>
                @if (resolvedIndeterminate.value) {
                    <IconMinus />
                } @else {
                    @if (displayChecked.value) {
                        <IconTick />
                    }
                }
            </span>
            @if (children != null || extra != null) {
                <span id={resolvedAddonId} class="lotus-checkbox-content">
                    @if (children != null) {
                        <span class="lotus-checkbox-label">{children}</span>
                    }
                    @if (extra != null) {
                        <span id={resolvedExtraId} class={['lotus-checkbox-extra', isCardType.value && children == null ? 'lotus-checkbox-extra-noChildren' : ''].filter(Boolean).join(' ')}>{extra}</span>
                    }
                </span>
            }
        </label>

        <style>
            .lotus-checkbox {
                position: relative;
                display: inline-flex;
                align-items: flex-start;
                gap: 8px;
                cursor: pointer;
                user-select: none;
            }

            .lotus-checkbox-native {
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

            .lotus-checkbox-box {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                flex-shrink: 0;
                width: 16px;
                height: 16px;
                margin-top: 2px;
                box-sizing: border-box;
                border: var(--lotus-border-width-control) solid var(--lotus-color-border);
                border-radius: var(--lotus-border-radius-small);
                background: var(--lotus-color-bg-1);
                color: #ffffff;
                font-size: 12px;
                transition: background-color 0.2s ease, border-color 0.2s ease;
            }

            .lotus-checkbox:hover .lotus-checkbox-box {
                border-color: var(--lotus-color-primary);
            }

            .lotus-checkbox-checked .lotus-checkbox-box,
            .lotus-checkbox-indeterminate .lotus-checkbox-box {
                border-color: var(--lotus-color-primary);
                background: var(--lotus-color-primary);
            }

            .lotus-checkbox-disabled {
                cursor: not-allowed;
            }

            .lotus-checkbox-disabled .lotus-checkbox-box {
                border-color: var(--lotus-color-border);
                background: var(--lotus-color-disabled-bg);
                color: var(--lotus-color-disabled-text);
            }

            .lotus-checkbox-disabled.lotus-checkbox-checked .lotus-checkbox-box,
            .lotus-checkbox-disabled.lotus-checkbox-indeterminate .lotus-checkbox-box {
                background: var(--lotus-color-disabled-bg);
                border-color: var(--lotus-color-border);
                color: var(--lotus-color-text-3);
            }

            .lotus-checkbox-content {
                display: flex;
                flex-direction: column;
                gap: 2px;
            }

            .lotus-checkbox-label {
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-0);
                line-height: 16px;
            }

            .lotus-checkbox-disabled .lotus-checkbox-label {
                color: var(--lotus-color-disabled-text);
            }

            .lotus-checkbox-extra {
                font-size: var(--lotus-font-label-size);
                color: var(--lotus-color-text-2);
            }

            /* ---- cardType / pureCardType：带背景边框的卡片样式（对齐 Semi） ---- */
            .lotus-checkbox-cardType {
                align-items: flex-start;
                box-sizing: border-box;
                border-radius: var(--lotus-border-radius-small);
                padding: var(--lotus-spacing-base-tight) var(--lotus-spacing-base);
                background: transparent;
                border: var(--lotus-border-width-control) solid transparent;
                transition: background-color 0.2s ease, border-color 0.2s ease;
            }

            .lotus-checkbox-cardType:hover:not(.lotus-checkbox-cardType-disabled) {
                background: var(--lotus-color-fill-0);
            }

            .lotus-checkbox-cardType:active:not(.lotus-checkbox-cardType-disabled) {
                background: var(--lotus-color-fill-1);
            }

            .lotus-checkbox-cardType-checked {
                background: var(--lotus-color-primary-light-default);
                border-color: var(--lotus-color-primary);
            }

            .lotus-checkbox-cardType-checked:hover {
                background: var(--lotus-color-primary-light-default);
                border-color: var(--lotus-color-primary-hover);
            }

            .lotus-checkbox-cardType-checked:active {
                background: var(--lotus-color-primary-light-default);
                border-color: var(--lotus-color-primary-active);
            }

            .lotus-checkbox-cardType-disabled {
                cursor: not-allowed;
            }

            .lotus-checkbox-cardType-disabled.lotus-checkbox-cardType-checked {
                background: var(--lotus-color-primary-light-default);
                border-color: var(--lotus-color-disabled-border);
            }

            .lotus-checkbox-cardType .lotus-checkbox-box {
                background: var(--lotus-color-bg-1);
            }

            /* pureCardType：checkbox 方框用 opacity+width 隐藏而非 display:none——
               a11y 键盘聚焦依赖 input 的 focus/blur 事件，display:none 会让原生
               input 完全退出可聚焦树，隐藏后仍要保留可聚焦能力（对齐 Semi 的既有
               实现取舍，见 checkbox.scss 对应注释）。 */
            .lotus-checkbox-box-pureCardType {
                opacity: 0;
                width: 0;
                margin-top: 0;
                border: none;
            }

            .lotus-checkbox-cardType .lotus-checkbox-content {
                flex: 1;
            }

            .lotus-checkbox-cardType .lotus-checkbox-label {
                font-weight: var(--lotus-font-weight-semibold);
            }

            .lotus-checkbox-extra-noChildren {
                margin-top: 0;
            }
        </style>
    </>
}
