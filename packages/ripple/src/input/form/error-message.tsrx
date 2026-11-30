import { track } from 'ripple';
import { IconAlertCircle, IconAlertTriangle } from '@lotus/icons';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface FormErrorMessageProps {
  error?: MaybeTracked<any>;
  helpText?: MaybeTracked<any>;
  validateStatus?: MaybeTracked<string>;
  showValidateIcon?: MaybeTracked<boolean>;
  isInInputGroup?: boolean;
  errorMessageId?: string;
  helpTextId?: string;
  class?: string;
  style?: Record<string, any>;
}

export function FormErrorMessage({
  error,
  helpText,
  validateStatus,
  showValidateIcon,
  isInInputGroup = false,
  errorMessageId,
  helpTextId,
  class: className,
  style,
}: FormErrorMessageProps) @{
  const currentError = track(() => resolveProp(error));
  const content = track(() => {
    if (currentError.value === '' && resolveProp(validateStatus) === 'error') return undefined;
    const candidate = currentError.value || resolveProp(helpText);
    if (Array.isArray(candidate)) return candidate.filter(Boolean).join(', ') || undefined;
    if (typeof candidate === 'boolean' || typeof candidate === 'number') return undefined;
    return candidate || undefined;
  });
  <>
    @if (content.value !== undefined) {
      <div
        id={currentError.value ? errorMessageId : helpTextId}
        role={currentError.value ? 'alert' : undefined}
        class={[
          'lotus-form-message',
          currentError.value ? 'lotus-form-message-error' : '',
          className ?? '',
        ]
          .filter(Boolean)
          .join(' ')}
        style={style}
      >
        @if (resolveProp(showValidateIcon)) {
          @if (!isInInputGroup && resolveProp(validateStatus) === 'warning') {
            <IconAlertTriangle aria-hidden="true" />
          } @else if (isInInputGroup || resolveProp(validateStatus) === 'error') {
            <IconAlertCircle aria-hidden="true" />
          }
        }
        <span>{content.value}</span>
      </div>
    }
    <style>
      .lotus-form-message {
        display: flex;
        align-items: center;
        gap: var(--lotus-spacing-extra-tight);
        color: var(--lotus-color-text-2);
        font-size: var(--lotus-font-label-size);
      }
      .lotus-form-message-error {
        color: var(--lotus-color-danger);
      }
    </style>
  </>
}
