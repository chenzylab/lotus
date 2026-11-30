import { track } from 'ripple';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface FormLabelProps {
  text?: MaybeTracked<any>;
  children?: any;
  extra?: MaybeTracked<any>;
  name?: string;
  id?: string;
  align?: 'left' | 'right';
  width?: string | number;
  required?: MaybeTracked<boolean>;
  optional?: MaybeTracked<boolean>;
  disabled?: MaybeTracked<boolean>;
  class?: string;
  style?: Record<string, any>;
}

export function FormLabel({
  text,
  children,
  extra,
  name = '',
  id,
  align = 'left',
  width,
  required = false,
  optional = false,
  disabled = false,
  class: className,
  style,
}: FormLabelProps) @{
  const locale = LocaleContext.get();
  const content = track(() => resolveProp(text));
  <>
    <label
      id={id}
      for={name}
      class={[
        'lotus-form-label',
        resolveProp(disabled) ? 'lotus-form-label-disabled' : '',
        className ?? '',
      ]
        .filter(Boolean)
        .join(' ')}
      style={{
        textAlign: align === 'right' ? 'end' : 'start',
        ...style,
        ...(width !== undefined ? { width: typeof width === 'number' ? `${width}px` : width } : {}),
      }}
    >
      <span>
        @if (resolveProp(required)) {
          <span class="lotus-form-label-required" aria-hidden="true">
            *
          </span>
        }
        {content.value !== undefined ? content.value : children}
        @if (resolveProp(optional)) {
          <span class="lotus-form-label-optional">{(locale?.value ?? zhCN).Form.optional}</span>
        }
      </span>
      @if (resolveProp(extra)) {
        <span class="lotus-form-label-extra">{resolveProp(extra)}</span>
      }
    </label>
    <style>
      .lotus-form-label {
        display: inline-flex;
        flex-direction: column;
        flex-shrink: 0;
        color: var(--lotus-color-text-1);
        font-size: var(--lotus-font-label-size);
      }
      .lotus-form-label-disabled {
        color: var(--lotus-color-disabled-text);
      }
      .lotus-form-label-required {
        color: var(--lotus-color-danger);
        margin-inline-end: var(--lotus-spacing-extra-tight);
      }
      .lotus-form-label-optional {
        margin-inline-start: var(--lotus-spacing-extra-tight);
        color: var(--lotus-color-text-2);
      }
      .lotus-form-label-extra {
        color: var(--lotus-color-text-2);
        margin-block-start: var(--lotus-spacing-extra-tight);
      }
    </style>
  </>
}
