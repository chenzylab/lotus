import { effect, track } from 'ripple';

export interface SplitButtonGroupProps {
  children?: any;
  class?: string;
  style?: Record<string, any>;
  'aria-label'?: string;
}

export function SplitButtonGroup({
  children,
  class: className,
  style,
  'aria-label': ariaLabel,
}: SplitButtonGroupProps) @{
  const root = track<HTMLDivElement | null>(null);

  effect(() => {
    const node = root.value;
    if (!node) return;
    function updateEdges() {
      const buttons = Array.from(node!.querySelectorAll('button')).filter(
        (button) => button.closest('.lotus-split-button-group') === node,
      );
      for (const [index, button] of buttons.entries()) {
        button.classList.toggle('lotus-split-button-first', index === 0);
        button.classList.toggle('lotus-split-button-last', index === buttons.length - 1);
      }
    }
    updateEdges();
    const observer = new MutationObserver(updateEdges);
    observer.observe(node, { childList: true, subtree: true });
    return () => observer.disconnect();
  });

  <>
    <div
      ref={root}
      class={['lotus-split-button-group', className ?? ''].filter(Boolean).join(' ')}
      style={style}
      role="group"
      aria-label={ariaLabel}
    >
      {children}
    </div>
    <style>
      .lotus-split-button-group {
        display: inline-flex;
        align-items: stretch;
        gap: var(--lotus-border-width-control);
      }
      .lotus-split-button-group :global(button) {
        border-radius: 0;
      }
      .lotus-split-button-group :global(.lotus-split-button-first) {
        border-start-start-radius: var(--lotus-border-radius-small);
        border-end-start-radius: var(--lotus-border-radius-small);
      }
      .lotus-split-button-group :global(.lotus-split-button-last) {
        border-start-end-radius: var(--lotus-border-radius-small);
        border-end-end-radius: var(--lotus-border-radius-small);
      }
    </style>
  </>
}
