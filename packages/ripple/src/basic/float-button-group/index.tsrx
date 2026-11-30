import { track } from 'ripple';
import { Badge, type BadgeProps } from '../../show/badge/index.tsrx';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface FloatButtonGroupItem {
  value?: string;
  icon?: any;
  content?: any;
  badge?: Omit<BadgeProps, 'children'>;
  href?: string;
  target?: string;
  disabled?: MaybeTracked<boolean>;
  class?: string;
  style?: Record<string, any>;
  onClick?: (event: MouseEvent) => void;
  'aria-label'?: string;
}

export interface FloatButtonGroupProps {
  items: MaybeTracked<FloatButtonGroupItem[]>;
  disabled?: MaybeTracked<boolean>;
  class?: string;
  style?: Record<string, any>;
  onClick?: (value: string | undefined, event: MouseEvent) => void;
  'aria-label'?: string;
}

export function FloatButtonGroup({
  items: itemsProp,
  disabled: disabledProp = false,
  class: className,
  style,
  onClick,
  'aria-label': ariaLabel,
}: FloatButtonGroupProps) @{
  const items = track(() => resolveProp(itemsProp));
  const disabled = track(() => !!resolveProp(disabledProp));

  function handleClick(item: FloatButtonGroupItem, event: MouseEvent) {
    if (disabled.value || resolveProp(item.disabled)) {
      event.preventDefault();
      return;
    }
    if (item.href) {
      if (item.target === '_blank') window.open(item.href, '_blank', 'noopener,noreferrer');
      else window.location.href = item.href;
    }
    item.onClick?.(event);
    if (!event.cancelBubble) onClick?.(item.value, event);
  }

  <>
    <div
      class={[
        'lotus-float-button-group',
        disabled.value ? 'lotus-float-button-group-disabled' : '',
        className ?? '',
      ]
        .filter(Boolean)
        .join(' ')}
      style={style}
      role="group"
      aria-label={ariaLabel}
      aria-disabled={disabled.value ? 'true' : 'false'}
    >
      @for (const item of items.value; key item) {
        <Badge
          {...(item.badge ?? {})}
          count={track(() => resolveProp(item.badge?.count))}
          dot={track(() => !!resolveProp(item.badge?.dot))}
        >
          <button
            type="button"
            class={['lotus-float-button-group-item', item.class ?? ''].filter(Boolean).join(' ')}
            style={item.style}
            data-value={item.value}
            disabled={disabled.value || !!resolveProp(item.disabled)}
            aria-label={item['aria-label']}
            onClick={(event: MouseEvent) => handleClick(item, event)}
          >
            @if (item.icon != null) {
              <span class="lotus-float-button-group-icon">{item.icon}</span>
            }
            @if (item.content != null) {
              <span>{item.content}</span>
            }
          </button>
        </Badge>
      }
    </div>
    <style>
      .lotus-float-button-group {
        position: fixed;
        inset-inline-end: var(--lotus-spacing-loose);
        bottom: var(--lotus-spacing-loose);
        z-index: var(--lotus-z-back-top);
        display: inline-flex;
        align-items: center;
        gap: var(--lotus-spacing-extra-tight);
        padding: var(--lotus-spacing-extra-tight);
        background: var(--lotus-color-bg-1);
        border: var(--lotus-border-width-control) solid var(--lotus-color-border);
        border-radius: var(--lotus-border-radius-full);
        box-shadow: var(--lotus-shadow-elevated);
      }
      .lotus-float-button-group-item {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        gap: var(--lotus-spacing-extra-tight);
        min-width: var(--lotus-height-control-default);
        min-height: var(--lotus-height-control-default);
        padding: var(--lotus-spacing-extra-tight) var(--lotus-spacing-tight);
        border: none;
        border-radius: var(--lotus-border-radius-full);
        background: transparent;
        color: var(--lotus-color-text-0);
        font-family: var(--lotus-font-family);
        font-size: var(--lotus-font-body-size);
        cursor: pointer;
      }
      .lotus-float-button-group-item:hover:not(:disabled) {
        background: var(--lotus-color-fill-0);
      }
      .lotus-float-button-group-item:active:not(:disabled) {
        background: var(--lotus-color-fill-1);
      }
      .lotus-float-button-group-item:focus-visible {
        outline: var(--lotus-border-width-control-focus) solid var(--lotus-color-focus-border);
        outline-offset: var(--lotus-spacing-super-tight);
      }
      .lotus-float-button-group-item:disabled {
        color: var(--lotus-color-disabled-text);
        cursor: not-allowed;
      }
      .lotus-float-button-group-icon {
        display: inline-flex;
        align-items: center;
        font-size: var(--lotus-icon-size-medium);
      }
    </style>
  </>
}
