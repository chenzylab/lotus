import { track, effect, untrack } from 'ripple';
import type { AiChatStepItem } from '@lotus/foundation/show/ai-chat-dialogue';
import { IconChevronDown, IconChevronRight, IconTickCircle, IconSpin } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { Collapsible } from '../collapsible/index.tsrx';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';
import { uniqueId } from '../../_shared/unique-id.js';

export interface AiChatStepProps {
  steps: MaybeTracked<AiChatStepItem[]>;
}

export function AiChatStep({ steps: stepsProp }: AiChatStepProps) @{
  const steps = track(() => resolveProp(stepsProp));
  const open = track(new Set<AiChatStepItem>(untrack(() => steps.value)));
  const localeContext = LocaleContext.get();
  const locale = track(() => (localeContext?.value ?? zhCN).AiChatDialogue);
  effect(() => {
    open.value = new Set(steps.value);
  });

  function toggle(step: AiChatStepItem) {
    const next = new Set(open.value);
    if (next.has(step)) next.delete(step);
    else next.add(step);
    open.value = next;
  }

  <>
    <div class="lotus-ai-step-wrapper">
      @for (const step of steps.value; key step) {
        @{
          const panelId = uniqueId('lotus-ai-step-panel');
          const expanded = track(() => open.value.has(step));
          <div
            class="lotus-ai-step-item"
            data-status={step.status === 'completed' ? 'completed' : 'in_progress'}
          >
            <button
              type="button"
              class="lotus-ai-step"
              aria-expanded={expanded.value}
              aria-controls={panelId}
              onClick={() => toggle(step)}
            >
              <span class="lotus-ai-step-icon" aria-hidden="true">
                @if (step.status === 'completed') {
                  <IconTickCircle />
                } @else {
                  <span class="lotus-ai-step-loading">
                    <IconSpin />
                  </span>
                }
              </span>
              <span class="lotus-ai-step-summary">{step.summary || locale.value.stepLabel}</span>
              <span class="lotus-ai-step-status" role="status">
                {step.status === 'completed'
                  ? locale.value.stepCompleted
                  : locale.value.stepInProgress}
              </span>
              @if (step.actions?.length) {
                @if (expanded.value) {
                  <IconChevronDown />
                } @else {
                  <IconChevronRight />
                }
              }
            </button>
            <Collapsible id={panelId} isOpen={expanded} motion={false}>
              <div class="lotus-ai-step-actions">
                @for (const action of step.actions ?? []; key action) {
                  <div class="lotus-ai-step-action">
                    <div>{action.summary}</div>
                    <div class="lotus-ai-step-description">
                      <span aria-hidden="true">{action.icon as any}</span>
                      {action.description}
                    </div>
                  </div>
                }
              </div>
            </Collapsible>
          </div>
        }
      }
    </div>
    <style>
      .lotus-ai-step-wrapper {
        display: flex;
        flex-direction: column;
        gap: var(--lotus-spacing-tight);
      }
      .lotus-ai-step {
        display: flex;
        align-items: center;
        gap: var(--lotus-spacing-tight);
        width: 100%;
        padding: var(--lotus-spacing-tight);
        border: 0;
        border-radius: var(--lotus-border-radius-small);
        background: transparent;
        color: var(--lotus-color-text-0);
        font: inherit;
        text-align: start;
        cursor: pointer;
      }
      .lotus-ai-step:hover {
        background: var(--lotus-color-fill-0);
      }
      .lotus-ai-step:focus-visible {
        outline: var(--lotus-border-width-control-focus) solid var(--lotus-color-focus-border);
      }
      .lotus-ai-step-summary {
        flex: 1;
        min-width: 0;
        overflow-wrap: anywhere;
      }
      .lotus-ai-step-icon {
        display: inline-flex;
        color: var(--lotus-color-primary);
      }
      .lotus-ai-step-status {
        color: var(--lotus-color-text-2);
        font-size: var(--lotus-font-label-size);
      }
      .lotus-ai-step-loading {
        display: inline-flex;
        animation: lotus-ai-step-spin 1.5s linear infinite;
      }
      .lotus-ai-step-actions {
        margin-inline-start: var(--lotus-spacing-base);
        padding-inline-start: var(--lotus-spacing-base);
        border-inline-start: var(--lotus-border-width-control) solid var(--lotus-color-border);
        display: flex;
        flex-direction: column;
        gap: var(--lotus-spacing-base-tight);
      }
      .lotus-ai-step-action {
        padding-block: var(--lotus-spacing-extra-tight);
        overflow-wrap: anywhere;
      }
      .lotus-ai-step-description {
        display: flex;
        align-items: center;
        gap: var(--lotus-spacing-extra-tight);
        color: var(--lotus-color-text-2);
      }
      @keyframes lotus-ai-step-spin {
        to {
          transform: rotate(360deg);
        }
      }
      @media (prefers-reduced-motion: reduce) {
        .lotus-ai-step-loading {
          animation: none;
        }
      }
    </style>
  </>
}
