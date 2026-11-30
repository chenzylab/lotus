import { Context, type Tracked } from 'ripple';

export interface FormInputGroupContextValue {
  errorMessageId: string;
  errors: Tracked<Map<string, string | undefined>>;
}

export const FormInputGroupContext = new Context<FormInputGroupContextValue>();
