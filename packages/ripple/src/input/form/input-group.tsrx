import { track } from 'ripple';
import { InputGroup, type InputGroupProps } from '../input-group/index.tsrx';
import { FormErrorMessage } from './error-message.tsrx';
import { FormContext } from './form-context.js';
import { FormInputGroupContext } from './group-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';
import { uniqueId } from '../../_shared/unique-id.js';

export interface FormInputGroupProps extends InputGroupProps {
  extraText?: MaybeTracked<any>;
  extraTextPosition?: 'middle' | 'bottom';
}

export function FormInputGroup({
  children,
  label,
  labelPosition,
  disabled,
  extraText,
  extraTextPosition = 'bottom',
  class: className,
  style,
  ...rest
}: FormInputGroupProps) @{
  const form = FormContext.get();
  const errorMessageId = uniqueId('lotus-form-group-error');
  const errors = track(new Map<string, string | undefined>());
  const messages = track(() => [...errors.value.values()].filter(Boolean));
  FormInputGroupContext.set({ errorMessageId, errors });
  <>
    <div
      class={['lotus-form-input-group', className ?? ''].filter(Boolean).join(' ')}
      style={style}
    >
      @if (extraTextPosition === 'middle' && resolveProp(extraText)) {
        <div class="lotus-form-group-extra">{resolveProp(extraText)}</div>
      }
      <InputGroup
        {...rest}
        label={label}
        labelPosition={labelPosition ?? form?.value.labelPosition ?? 'top'}
        disabled={track(() => resolveProp(disabled) ?? form?.value.disabled ?? false)}
      >
        {children}
      </InputGroup>
      @if (extraTextPosition === 'bottom' && resolveProp(extraText)) {
        <div class="lotus-form-group-extra">{resolveProp(extraText)}</div>
      }
      <FormErrorMessage
        error={messages}
        errorMessageId={errorMessageId}
        isInInputGroup={true}
        showValidateIcon={true}
      />
    </div>
    <style>
      .lotus-form-input-group {
        display: flex;
        flex-direction: column;
        gap: var(--lotus-spacing-extra-tight);
        min-width: 0;
      }
      .lotus-form-group-extra {
        font-size: var(--lotus-font-label-size);
        color: var(--lotus-color-text-2);
      }
      .lotus-form-input-group :global(.lotus-form-field-in-group),
      .lotus-form-input-group :global(.lotus-form-field-in-group .lotus-form-field-control) {
        display: contents;
      }
    </style>
  </>
}
