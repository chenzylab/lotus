import { track, untrack } from 'ripple';
import { RadioGroupFoundation, type RadioGroupState } from '@lotus/foundation/input/radio';
import { RadioContext, type RadioContextValue, type RadioGroupType, type RadioGroupButtonSize } from './radio-context.js';
import { Radio } from './index.tsrx';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { RadioGroupType, RadioGroupButtonSize };
export type RadioGroupDirection = 'horizontal' | 'vertical';

export interface RadioGroupOption {
    value: string | number;
    label?: any;
    disabled?: boolean;
    extra?: any;
}

export interface RadioGroupProps {
    children?: any;
    options?: MaybeTracked<RadioGroupOption[]>;
    value?: MaybeTracked<string | number>;
    defaultValue?: string | number;
    disabled?: MaybeTracked<boolean>;
    /** 排列方向，只对 type="default" 生效。 */
    direction?: RadioGroupDirection;
    name?: string;
    /** 样式类型：default（普通）/button（分段按钮式）/card（卡片）/pureCard（无圆点纯卡片）。 */
    type?: RadioGroupType;
    /** type="button" 时的尺寸。 */
    buttonSize?: RadioGroupButtonSize;
    onChange?: (value: string | number) => void;
    'aria-label'?: string;
    style?: Record<string, any>;
    class?: string;
}

export function RadioGroup({
    children,
    options: optionsProp = [],
    value: valueProp,
    defaultValue,
    disabled: disabledProp = false,
    direction = 'horizontal',
    name,
    type = 'default',
    buttonSize = 'middle',
    onChange,
    'aria-label': ariaLabel,
    style,
    class: className,
}: RadioGroupProps) @{
    const value = track(() => resolveProp(valueProp));
    const disabled = track(() => !!resolveProp(disabledProp));
    const options = track(() => resolveProp(optionsProp));
    const isControlled = valueProp !== undefined;
    const state = track<RadioGroupState>({
        value: isControlled ? value.value : defaultValue,
    });

    const foundation = new RadioGroupFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<RadioGroupState>) => { state.value = { ...state.value, ...patch }; },
    });

    const displayValue = track<string | number | undefined>(() => (isControlled ? value.value : state.value.value));

    const handleItemSelect = (itemValue: string | number) => {
        foundation.selectValue(itemValue, isControlled, onChange);
    };

    function handleKeyDown(event: KeyboardEvent) {
        if (!['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown'].includes(event.key)) return;
        const group = event.currentTarget as HTMLElement;
        const target = event.target;
        if (!(target instanceof HTMLInputElement) || target.closest('[role="radiogroup"]') !== group) return;
        const radios = Array.from(group.querySelectorAll<HTMLInputElement>('input[type="radio"]'))
            .filter((radio) => !radio.disabled && radio.closest('[role="radiogroup"]') === group);
        const index = radios.indexOf(target);
        if (index < 0 || radios.length === 0) return;
        event.preventDefault();
        const direction = event.key === 'ArrowRight' || event.key === 'ArrowDown' ? 1 : -1;
        const next = radios[(index + direction + radios.length) % radios.length]!;
        next.focus();
        next.click();
    }

    const contextValue = track<RadioContextValue>(() => ({
        value: displayValue.value,
        disabled: disabled.value,
        name,
        type,
        buttonSize,
        onItemSelect: handleItemSelect,
    }));
    RadioContext.set(contextValue);

    const classes = track<string>(() =>
        [
            'lotus-radio-group',
            type === 'default' ? `lotus-radio-group-${direction}` : '',
            type === 'button' ? 'lotus-radio-group-buttonType' : '',
            (type === 'card' || type === 'pureCard') ? 'lotus-radio-group-cardType' : '',
            className ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    <>
        <div class={classes.value} style={style} role="radiogroup" aria-label={ariaLabel} onKeyDown={handleKeyDown}>
            @if (children != null) {
                <>{children}</>
            } @else {
                @for (const option of options.value; key option.value) {
                    <Radio value={option.value} disabled={option.disabled} extra={option.extra} children={option.label ?? String(option.value)} />
                }
            }
        </div>

        <style>
            .lotus-radio-group {
                display: flex;
            }

            .lotus-radio-group-vertical {
                flex-direction: column;
                gap: 8px;
            }

            .lotus-radio-group-horizontal {
                flex-direction: row;
                flex-wrap: wrap;
                gap: 16px;
            }

            /* type="button"：分段按钮式，Group 整体一个圆角浅底外壳，选中项
               各自渲染实心背景高亮（对齐 Semi 的 buttonRadioGroup 外壳 +
               buttonRadio 内部选中态设计，简化为单层背景而非逐项独立边框）。 */
            .lotus-radio-group-buttonType {
                display: inline-flex;
                flex-direction: row;
                gap: 2px;
                padding: 2px;
                background: var(--lotus-color-fill-0);
                border-radius: var(--lotus-border-radius-small);
            }

            /* type="card"/"pureCard"：默认纵向排列的卡片列表。 */
            .lotus-radio-group-cardType {
                flex-direction: column;
                gap: 8px;
            }
        </style>
    </>
}
