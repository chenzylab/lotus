import { track } from 'ripple';
import type { AiAnnotation } from '@lotus/foundation/show/ai-chat-dialogue';
import { IconChevronRight } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { Avatar } from '../avatar/index.tsrx';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface AiChatAnnotationProps {
  annotation: MaybeTracked<AiAnnotation[]>;
  maxCount: MaybeTracked<number>;
  description?: MaybeTracked<string>;
  onClick?: (event: MouseEvent, items: AiAnnotation[]) => void;
}

export function AiChatAnnotation({
  annotation: annotationProp,
  maxCount: maxCountProp,
  description,
  onClick,
}: AiChatAnnotationProps) @{
  const annotation = track(() => resolveProp(annotationProp));
  const limit = track(() => Math.max(0, Math.floor(resolveProp(maxCountProp)) || 0));
  const logos = track(() => annotation.value.filter((item) => !!item.logo));
  const shown = track(() => logos.value.slice(0, limit.value));
  const remaining = track(() => logos.value.length - shown.value.length);
  const localeContext = LocaleContext.get();
  const label = track(
    () =>
      resolveProp(description) ||
      `${annotation.value.length} ${(localeContext?.value ?? zhCN).AiChatDialogue.annotationText}`,
  );

  <>
    <button
      type="button"
      class="lotus-ai-annotation"
      onClick={(event) => onClick?.(event, annotation.value)}
    >
      <span class="lotus-ai-annotation-logos" aria-hidden="true">
        @for (const item of shown.value; key item) {
          <span class="lotus-ai-annotation-logo">
            <Avatar size="extra-extra-small" src={track(() => item.logo)} alt="" />
          </span>
        }
        @if (remaining.value > 0) {
          <span class="lotus-ai-annotation-more">+{remaining.value}</span>
        }
      </span>
      <span class="lotus-ai-annotation-description">{label.value}</span>
      <IconChevronRight />
    </button>
    <style>
      .lotus-ai-annotation {
        display: inline-flex;
        align-items: center;
        gap: var(--lotus-spacing-tight);
        max-width: 100%;
        padding: var(--lotus-spacing-tight);
        margin-block-end: var(--lotus-spacing-tight);
        border: 0;
        border-radius: var(--lotus-border-radius-small);
        background: var(--lotus-color-fill-0);
        color: var(--lotus-color-text-1);
        font: inherit;
        text-align: start;
        cursor: pointer;
      }
      .lotus-ai-annotation:hover {
        background: var(--lotus-color-fill-1);
      }
      .lotus-ai-annotation:focus-visible {
        outline: var(--lotus-border-width-control-focus) solid var(--lotus-color-focus-border);
      }
      .lotus-ai-annotation-logos {
        display: inline-flex;
        align-items: center;
        flex-shrink: 0;
      }
      .lotus-ai-annotation-logo {
        display: inline-flex;
        border-radius: var(--lotus-border-radius-circle);
        border: var(--lotus-border-width-control) solid var(--lotus-color-bg-0);
      }
      .lotus-ai-annotation-logo + .lotus-ai-annotation-logo,
      .lotus-ai-annotation-more {
        margin-inline-start: calc(-1 * var(--lotus-spacing-extra-tight));
      }
      .lotus-ai-annotation-more {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        min-width: var(--lotus-spacing-base-loose);
        height: var(--lotus-spacing-base-loose);
        padding-inline: var(--lotus-spacing-super-tight);
        border-radius: var(--lotus-border-radius-circle);
        background: var(--lotus-color-fill-2);
        color: var(--lotus-color-text-0);
        font-size: var(--lotus-font-label-size);
      }
      .lotus-ai-annotation-description {
        min-width: 0;
        overflow-wrap: anywhere;
      }
    </style>
  </>
}
