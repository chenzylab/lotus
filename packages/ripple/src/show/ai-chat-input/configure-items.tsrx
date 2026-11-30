import { Select, type SelectOptionData } from '../../input/select/index.tsrx';
import type { SelectValue } from '@lotus/foundation/input/select';
import { Button, type ButtonProps } from '../../basic/button/index.tsrx';
import { RadioGroup, type RadioGroupOption } from '../../input/radio/group.tsrx';
import type { MaybeTracked } from '../../_shared/maybe-tracked.js';

/**
 * Configure.Select/Button/RadioButton：footer 配置区的受控字段封装。Semi 用
 * React HOC（`getConfigureItem`）把 `field` 映射进 Context 里的 `configureValue`；
 * lotus 显式接收受控值与 onChange 回调，不提供隐式 field 注册。
 * 调用方可在 renderConfigureArea 中把 setField 接到 onChange，
 * 也可将这些控件独立用于普通受控表单。
 */

export interface ConfigureSelectProps {
    optionList?: MaybeTracked<SelectOptionData[]>;
    value?: MaybeTracked<SelectValue | SelectValue[]>;
    onChange?: (value: SelectValue | SelectValue[] | undefined) => void;
    placeholder?: string;
    'aria-label'?: string;
    class?: string;
    style?: Record<string, any>;
}

export function ConfigureSelect({ optionList, value, onChange, placeholder, 'aria-label': ariaLabel, class: className, style }: ConfigureSelectProps) @{
    <Select
        optionList={optionList}
        value={value}
        // onChangeWithObject 未开启，Select 只会用纯 value 调用 onChange，
        // 与 ConfigureSelectProps 的窄类型签名实际兼容——类型断言是安全的。
        onChange={onChange as (value: SelectValue | SelectValue[] | SelectOptionData | SelectOptionData[] | undefined) => void}
        placeholder={placeholder}
        aria-label={ariaLabel}
        size="small"
        class={['lotus-ai-input-configure-select', className ?? ''].filter(Boolean).join(' ')}
        style={style}
    />
}

export type ConfigureButtonProps = ButtonProps;

export function ConfigureButton({ children, theme = 'outline', size = 'small', class: className, ...rest }: ConfigureButtonProps) @{
    <Button {...rest} theme={theme} size={size} class={['lotus-ai-input-configure-button', className ?? ''].filter(Boolean).join(' ')}>
        {children}
    </Button>
}

export interface ConfigureRadioButtonProps {
    options?: MaybeTracked<RadioGroupOption[]>;
    value?: MaybeTracked<string | number>;
    onChange?: (value: string | number) => void;
    'aria-label'?: string;
    class?: string;
    style?: Record<string, any>;
}

export function ConfigureRadioButton({ options, value, onChange, 'aria-label': ariaLabel, class: className, style }: ConfigureRadioButtonProps) @{
    <RadioGroup type="button" options={options} value={value} onChange={onChange} aria-label={ariaLabel} class={['lotus-ai-input-configure-radio', className ?? ''].filter(Boolean).join(' ')} style={style} />
}
