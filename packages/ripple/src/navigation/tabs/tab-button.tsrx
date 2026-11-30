import { track } from 'ripple';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';
import type { TabsType, TabsSize, TabsPosition } from './index.tsrx';

export interface TabsTabButtonProps {
  tab?: MaybeTracked<any>;
  icon?: MaybeTracked<any>;
  itemKey?: MaybeTracked<string>;
  selected?: MaybeTracked<boolean>;
  closable?: MaybeTracked<boolean>;
  disabled?: MaybeTracked<boolean>;
  size?: TabsSize;
  type?: TabsType;
  tabPosition?: TabsPosition;
  onClick?: (itemKey: string, event: MouseEvent) => void;
  handleKeyDown?: (event: KeyboardEvent, itemKey: string, closable: boolean) => void;
  deleteTabItem?: (itemKey: string, event: MouseEvent | KeyboardEvent) => void;
  class?: string;
  style?: Record<string, any>;
  id?: MaybeTracked<string | undefined>;
  'aria-controls'?: MaybeTracked<string | undefined>;
  ref?: (node: HTMLDivElement | null) => void;
  /** 其余原生属性与事件透传至标签 DOM，例如拖拽监听与 data-*。 */
  [key: string]: any;
}

export function TabsTabButton({
  tab,
  icon,
  itemKey: keyProp = '',
  selected: selectedProp = false,
  closable: closableProp = false,
  disabled: disabledProp = false,
  size = 'large',
  type = 'line',
  tabPosition = 'top',
  onClick,
  handleKeyDown,
  deleteTabItem,
  class: className,
  style,
  id,
  'aria-controls': controls,
  ref,
  ...rest
}: TabsTabButtonProps) @{
  const itemKey = track(() => resolveProp(keyProp));
  const selected = track(() => !!resolveProp(selectedProp));
  const disabled = track(() => !!resolveProp(disabledProp));
  const closable = track(() => !!resolveProp(closableProp));
  const locale = LocaleContext.get();

  function close(event: MouseEvent | KeyboardEvent) {
    event.stopPropagation();
    if (!disabled.value) deleteTabItem?.(itemKey.value, event);
  }

  function keydown(event: KeyboardEvent) {
    if (disabled.value) return;
    if (handleKeyDown) {
      handleKeyDown(event, itemKey.value, closable.value);
    } else if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault();
      onClick?.(itemKey.value, event as unknown as MouseEvent);
    }
    if (!event.defaultPrevented && event.key === 'Delete' && closable.value) {
      event.preventDefault();
      close(event);
    }
  }

  <>
    <div
      {...rest}
      ref={ref}
      id={resolveProp(id)}
      class={[
        'lotus-tabs-tab',
        `lotus-tabs-tab-${type}`,
        `lotus-tabs-tab-${tabPosition}`,
        `lotus-tabs-tab-${size}`,
        selected.value ? 'lotus-tabs-tab-active' : '',
        disabled.value ? 'lotus-tabs-tab-disabled' : '',
        className ?? '',
      ]
        .filter(Boolean)
        .join(' ')}
      style={style}
      role="tab"
      aria-keyshortcuts={closable.value ? 'Delete' : undefined}
      aria-description={closable.value ? (locale?.value ?? zhCN).Tabs.closeTab : undefined}
      aria-selected={selected.value}
      aria-disabled={disabled.value}
      aria-controls={resolveProp(controls)}
      tabIndex={selected.value && !disabled.value ? 0 : -1}
      onClick={(event: MouseEvent) => {
        if (!disabled.value) onClick?.(itemKey.value, event);
      }}
      onKeyDown={keydown}
    >
      @if (resolveProp(icon)) {
        <span class="lotus-tabs-tab-icon" aria-hidden="true">
          {resolveProp(icon)}
        </span>
      }
      <span class="lotus-tabs-tab-label">{resolveProp(tab)}</span>
      @if (closable.value) {
        <span
          class="lotus-tabs-tab-close"
          aria-hidden="true"
          aria-label={(locale?.value ?? zhCN).Tabs.closeTab}
          onClick={close}
        >
          ×
        </span>
      }
    </div>
    <style>
      .lotus-tabs-tab {
        display: inline-flex;
        align-items: center;
        gap: var(--lotus-spacing-extra-tight);
        box-sizing: border-box;
        padding: var(--lotus-spacing-base-tight) var(--lotus-spacing-tight);
        color: var(--lotus-color-text-1);
        font-size: var(--lotus-font-body-size);
        cursor: pointer;
        user-select: none;
        white-space: nowrap;
      }
      .lotus-tabs-tab-small {
        padding: var(--lotus-spacing-tight);
        font-size: var(--lotus-font-label-size);
      }
      .lotus-tabs-tab:hover:not(.lotus-tabs-tab-disabled) {
        color: var(--lotus-color-text-0);
      }
      .lotus-tabs-tab-disabled {
        color: var(--lotus-color-disabled-text);
        cursor: not-allowed;
      }
      .lotus-tabs-tab:focus-visible {
        outline: 2px solid var(--lotus-color-focus-border);
        outline-offset: 2px;
      }
      .lotus-tabs-tab-line.lotus-tabs-tab-active {
        color: var(--lotus-color-primary);
        font-weight: var(--lotus-font-weight-semibold);
      }
      .lotus-tabs-tab-line.lotus-tabs-tab-top.lotus-tabs-tab-active {
        box-shadow: inset 0 -2px 0 0 var(--lotus-color-primary);
      }
      .lotus-tabs-tab-line.lotus-tabs-tab-left.lotus-tabs-tab-active {
        box-shadow: inset 2px 0 0 0 var(--lotus-color-primary);
      }
      .lotus-tabs-tab-card {
        border: 1px solid var(--lotus-color-border);
        border-radius: var(--lotus-border-radius-small) var(--lotus-border-radius-small) 0 0;
        background: var(--lotus-color-bg-2);
      }
      .lotus-tabs-tab-card.lotus-tabs-tab-active {
        background: var(--lotus-color-bg-1);
        border-bottom-color: transparent;
        color: var(--lotus-color-text-0);
      }
      .lotus-tabs-tab-button {
        border-radius: var(--lotus-border-radius-full);
        background: transparent;
      }
      .lotus-tabs-tab-button.lotus-tabs-tab-active {
        background: var(--lotus-color-fill-1);
        color: var(--lotus-color-text-0);
      }
      .lotus-tabs-tab-close {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        margin-inline-start: var(--lotus-spacing-super-tight);
        opacity: 0.6;
        line-height: 1;
      }
      .lotus-tabs-tab-close:hover {
        opacity: 1;
      }
    </style>
  </>
}
