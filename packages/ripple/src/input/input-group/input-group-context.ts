import { Context, track, type Tracked } from 'ripple';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type InputGroupSize = 'small' | 'default' | 'large';

export interface InputGroupContextValue {
  size: InputGroupSize;
  disabled?: boolean;
  onFocus?: (event: FocusEvent) => void;
  onBlur?: (event: FocusEvent) => void;
}

export const InputGroupContext = new Context<Tracked<InputGroupContextValue>>();

export function useInputGroup(
  sizeProp?: MaybeTracked<InputGroupSize>,
  disabledProp?: MaybeTracked<boolean>,
  onFocusProp?: (event: FocusEvent) => void,
  onBlurProp?: (event: FocusEvent) => void,
) {
  const group = InputGroupContext.get();
  const size = track(() => group?.value.size ?? resolveProp(sizeProp) ?? 'default');
  const disabled = track(() => !!(resolveProp(disabledProp) ?? group?.value.disabled ?? false));
  const onFocus = onFocusProp ?? group?.value.onFocus;
  const onBlur = onBlurProp ?? group?.value.onBlur;
  return { size, disabled, onFocus, onBlur };
}
