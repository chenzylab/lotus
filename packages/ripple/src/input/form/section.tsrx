import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface FormSectionProps {
  text?: MaybeTracked<any>;
  children?: any;
  class?: string;
  style?: Record<string, any>;
}

export function FormSection({ text, children, class: className, style }: FormSectionProps) @{
  <>
    <section
      class={['lotus-form-section', className ?? ''].filter(Boolean).join(' ')}
      style={style}
    >
      <h5 class="lotus-form-section-title">{resolveProp(text)}</h5>
      <div class="lotus-form-section-content">{children}</div>
    </section>
    <style>
      .lotus-form-section {
        display: flex;
        flex-direction: column;
        gap: var(--lotus-spacing-base);
        min-width: 0;
      }
      .lotus-form-section-title {
        margin: 0;
        color: var(--lotus-color-text-0);
        font-size: var(--lotus-font-h5-size);
        font-weight: var(--lotus-font-weight-semibold);
      }
      .lotus-form-section-content {
        display: flex;
        flex-direction: column;
        gap: var(--lotus-spacing-base);
      }
    </style>
  </>
}
