import { Foundation } from '../../base/adapter.js';

export interface FeedbackEmojiResult {
  emoji?: string;
  text?: string;
}

export type FeedbackValue = string | number | Array<string | number> | FeedbackEmojiResult;

export interface FeedbackState {
  value: FeedbackValue | null;
  confirmLoading: boolean;
  cancelLoading: boolean;
}

export function initialFeedbackState(value: FeedbackValue | null = null): FeedbackState {
  return { value, confirmLoading: false, cancelLoading: false };
}

export function canSubmitFeedback(value: FeedbackValue | null): boolean {
  if (value === null || value === '') return false;
  if (Array.isArray(value)) return value.length > 0;
  if (typeof value === 'object') return !!value.emoji;
  return true;
}

export class FeedbackFoundation extends Foundation<FeedbackState> {
  private destroyed = false;

  change(value: FeedbackValue, controlled: boolean, notify?: (value: FeedbackValue) => void): void {
    if (!controlled) this.setState({ value });
    notify?.(value);
  }

  changeReason(text: string, notify?: (value: FeedbackValue) => void): void {
    const value = this.getState().value;
    if (!value || typeof value !== 'object' || Array.isArray(value)) return;
    this.change({ ...value, text }, false, notify);
  }

  invoke(kind: 'confirm' | 'cancel', action?: () => void | Promise<unknown>): void | Promise<void> {
    const state = this.getState();
    if (this.destroyed || state.confirmLoading || state.cancelLoading) return;
    const result = action?.();
    if (!result || typeof result.then !== 'function') {
      if (!this.destroyed) this.setState({ value: null });
      return;
    }
    const loading = kind === 'confirm' ? 'confirmLoading' : 'cancelLoading';
    this.setState({ [loading]: true });
    return Promise.resolve(result).then(
      () => {
        if (!this.destroyed) this.setState({ value: null, [loading]: false });
      },
      (error) => {
        if (!this.destroyed) this.setState({ [loading]: false });
        throw error;
      },
    );
  }

  destroy(): void {
    this.destroyed = true;
  }
}
