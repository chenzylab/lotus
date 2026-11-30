import { track } from 'ripple';
import { Field, type FieldProps, type FieldRenderProps } from './field.tsrx';
import { uniqueId } from '../../_shared/unique-id.js';

export type FormFieldProps<P> = Omit<
  P,
  | keyof FieldProps
  | 'value'
  | 'defaultValue'
  | 'checked'
  | 'defaultChecked'
  | 'fileList'
  | 'defaultFileList'
> &
  Omit<FieldProps, 'Comp' | 'class' | 'style'> & {
    class?: string;
    style?: Record<string, any>;
    fieldClassName?: string;
    fieldStyle?: Record<string, any>;
  };

interface BindingOptions {
  valueKey?: 'value' | 'checked' | 'fileList';
  emptyValue?: unknown;
  getEmptyValue?: (props: Record<string, any>) => unknown;
  dateValue?: boolean;
}

/** 组件构造函数经模板渲染；不在普通函数调用中创建字段 DOM。 */
export function bindFormField<P>(
  Component: (props: any) => any,
  { valueKey = 'value', emptyValue, getEmptyValue, dateValue = false }: BindingOptions = {},
) {
  return function BoundFormField(props: FormFieldProps<P>) @{
    const {
      field,
      label,
      id: providedId,
      disabled,
      initValue,
      rules,
      trigger,
      keepState,
      convert,
      validateStatus,
      noLabel,
      noErrorMessage,
      helpText,
      extraText,
      extraTextPosition,
      labelPosition,
      labelWidth,
      fieldClassName,
      fieldStyle,
      ...controlProps
    } = props;
    const id = providedId ?? uniqueId('lotus-form-control');
    const original = controlProps as Record<string, any>;

    function Control(binding: FieldRenderProps) @{
      const value = track(() =>
        binding.value.value === undefined
          ? getEmptyValue
            ? getEmptyValue(original)
            : emptyValue
          : binding.value.value,
      );
      const controlled = { [valueKey]: value };
      function change(...args: any[]) {
        if (original.onChange) original.onChange(...args);
        binding.onChange(dateValue && original.onChangeWithDateFirst ? args[1] : args[0]);
      }
      function blur(event: FocusEvent) {
        const node = event.currentTarget as HTMLElement;
        if (!node.contains(event.relatedTarget as Node | null)) binding.onBlur();
      }
      <div
        class="lotus-form-control-binding"
        style="display:contents"
        onFocusOut={blur}
        aria-describedby={binding['aria-describedby'].value}
        aria-errormessage={binding['aria-errormessage'].value}
        aria-invalid={binding['aria-invalid'].value}
      >
        <Component
          {...original}
          {...controlled}
          id={id}
          disabled={binding.disabled}
          validateStatus={track(
            () => validateStatus ?? (binding['aria-invalid'].value ? 'error' : 'default'),
          )}
          onChange={change}
          aria-label={original['aria-label'] ?? binding['aria-label']}
          aria-labelledby={original['aria-labelledby'] ?? binding['aria-labelledby']}
          aria-describedby={original['aria-describedby'] ?? binding['aria-describedby']}
          aria-errormessage={original['aria-errormessage'] ?? binding['aria-errormessage']}
          aria-invalid={original['aria-invalid'] ?? binding['aria-invalid']}
          aria-required={original['aria-required'] ?? binding['aria-required']}
        />
      </div>
    }

    <Field
      field={field}
      id={id}
      label={label}
      disabled={disabled}
      initValue={initValue}
      rules={rules}
      trigger={trigger}
      keepState={keepState}
      convert={convert}
      validateStatus={validateStatus}
      noLabel={noLabel}
      noErrorMessage={noErrorMessage}
      helpText={helpText}
      extraText={extraText}
      extraTextPosition={extraTextPosition}
      labelPosition={labelPosition}
      labelWidth={labelWidth}
      class={fieldClassName}
      style={fieldStyle}
      Comp={Control}
    />
  };
}
