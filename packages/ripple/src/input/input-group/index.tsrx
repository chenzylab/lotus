import { track } from 'ripple';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';
import { InputGroupContext, type InputGroupSize } from './input-group-context.js';

export type { InputGroupSize } from './input-group-context.js';

export interface InputGroupLabelProps {
  align?: 'left' | 'right';
  class?: string;
  children?: any;
  disabled?: MaybeTracked<boolean>;
  id?: string;
  required?: boolean;
  text?: any;
  /** 关联组内原生输入框的 id。 */
  name?: string;
  width?: number | string;
  style?: Record<string, any>;
  extra?: any;
  optional?: boolean;
}

export interface InputGroupProps {
  children?: any;
  class?: string;
  style?: Record<string, any>;
  size?: MaybeTracked<InputGroupSize>;
  disabled?: MaybeTracked<boolean>;
  label?: InputGroupLabelProps;
  labelPosition?: 'left' | 'top';
  onFocus?: (event: FocusEvent) => void;
  onBlur?: (event: FocusEvent) => void;
  'aria-label'?: string;
}

export function InputGroup({
  children,
  class: className,
  style,
  size: sizeProp = 'default',
  disabled: disabledProp,
  label,
  labelPosition = 'left',
  onFocus,
  onBlur,
  'aria-label': ariaLabel,
}: InputGroupProps) @{
  const context = track(() => ({
    size: resolveProp(sizeProp),
    disabled: resolveProp(disabledProp),
    onFocus,
    onBlur,
  }));
  InputGroupContext.set(context);
  const localeTracked = LocaleContext.get();
  const locale = track(() => localeTracked?.value ?? zhCN);
  const labelDisabled = track(() => !!(resolveProp(label?.disabled) ?? context.value.disabled));

  <>
    <fieldset
      class={[
        'lotus-input-group-fieldset',
        `lotus-input-group-label-${labelPosition}`,
        className ?? '',
      ]
        .filter(Boolean)
        .join(' ')}
      style={style}
      role="group"
      aria-label={ariaLabel}
      aria-disabled={context.value.disabled ? 'true' : 'false'}
    >
      @if (label && (label.text != null || label.children != null)) {
        <legend class="lotus-input-group-legend">
          <label
            id={label.id}
            for={label.name}
            class={[
              'lotus-input-group-label',
              label.align === 'right' ? 'lotus-input-group-label-right' : '',
              labelDisabled.value ? 'lotus-input-group-label-disabled' : '',
              label.class ?? '',
            ]
              .filter(Boolean)
              .join(' ')}
            style={{
              width: typeof label.width === 'number' ? `${label.width}px` : label.width,
              ...label.style,
            }}
          >
            <span>
              @if (label.required) {
                <span class="lotus-input-group-required" aria-hidden="true">
                  *
                </span>
              }
              {label.text ?? label.children}
              @if (label.optional) {
                <span class="lotus-input-group-optional">{locale.value.Form.optional}</span>
              }
            </span>
            @if (label.extra != null) {
              <span class="lotus-input-group-extra">{label.extra}</span>
            }
          </label>
        </legend>
      }
      <div class="lotus-input-group-container">{children}</div>
    </fieldset>
    <style>
      .lotus-input-group-fieldset {
        display: inline-block;
        min-inline-size: 0;
        margin: 0;
        padding: 0;
        border: none;
        vertical-align: middle;
      }
      .lotus-input-group-legend {
        float: inline-start;
        padding: 0;
        margin-inline-end: var(--lotus-spacing-base);
      }
      .lotus-input-group-label-top .lotus-input-group-legend {
        float: none;
        margin-inline-end: 0;
        margin-block-end: var(--lotus-spacing-tight);
      }
      .lotus-input-group-label {
        display: inline-flex;
        flex-direction: column;
        color: var(--lotus-color-text-0);
        font-family: var(--lotus-font-family);
        font-size: var(--lotus-font-body-size);
        line-height: var(--lotus-height-control-default);
      }
      .lotus-input-group-label-right {
        text-align: end;
      }
      .lotus-input-group-label-disabled,
      .lotus-input-group-optional,
      .lotus-input-group-extra {
        color: var(--lotus-color-text-2);
      }
      .lotus-input-group-required {
        color: var(--lotus-color-danger);
        margin-inline-end: var(--lotus-spacing-super-tight);
      }
      .lotus-input-group-extra {
        font-size: var(--lotus-font-label-size);
      }
      .lotus-input-group-container {
        display: inline-flex;
        align-items: stretch;
        border-radius: var(--lotus-border-radius-small);
      }
      .lotus-input-group-container > :global(*) {
        min-inline-size: 0;
        position: relative;
      }
      .lotus-input-group-container > :global(.lotus-input-group) {
        width: auto;
      }
      .lotus-input-group-container > :global(.lotus-select > .lotus-popover-trigger),
      .lotus-input-group-container > :global(.lotus-cascader > .lotus-popover-trigger),
      .lotus-input-group-container > :global(.lotus-tree-select > .lotus-popover-trigger),
      .lotus-input-group-container > :global(.lotus-auto-complete > .lotus-popover-trigger),
      .lotus-input-group-container > :global(.lotus-date-picker > .lotus-popover-trigger),
      .lotus-input-group-container > :global(.lotus-time-picker > .lotus-popover-trigger) {
        display: block;
        width: 100%;
      }
      .lotus-input-group-container > :global(* + *) {
        margin-inline-start: calc(-1 * var(--lotus-border-width-control));
      }
      .lotus-input-group-container > :global(*:not(:first-child)),
      .lotus-input-group-container > :global(*:not(:first-child) .lotus-input-wrapper),
      .lotus-input-group-container > :global(*:not(:first-child) .lotus-select-trigger),
      .lotus-input-group-container > :global(*:not(:first-child) .lotus-cascader-trigger),
      .lotus-input-group-container > :global(*:not(:first-child) .lotus-tree-select-trigger) {
        border-start-start-radius: 0;
        border-end-start-radius: 0;
      }
      .lotus-input-group-container > :global(*:not(:last-child)),
      .lotus-input-group-container > :global(*:not(:last-child) .lotus-input-wrapper),
      .lotus-input-group-container > :global(*:not(:last-child) .lotus-select-trigger),
      .lotus-input-group-container > :global(*:not(:last-child) .lotus-cascader-trigger),
      .lotus-input-group-container > :global(*:not(:last-child) .lotus-tree-select-trigger) {
        border-start-end-radius: 0;
        border-end-end-radius: 0;
      }
      .lotus-input-group-container > :global(*:focus-within) {
        z-index: 1;
      }
    </style>
  </>
}
