import { bindFormField, type FormFieldProps } from './bind-field.tsrx';
import { Input, type InputProps } from '../input/index.tsrx';
import { TextArea, type TextAreaProps } from '../text-area/index.tsrx';
import { InputNumber, type InputNumberProps } from '../input-number/index.tsrx';
import { Select, type SelectProps } from '../select/index.tsrx';
import { Checkbox, type CheckboxProps } from '../checkbox/index.tsrx';
import { CheckboxGroup, type CheckboxGroupProps } from '../checkbox/group.tsrx';
import { Radio, type RadioProps } from '../radio/index.tsrx';
import { RadioGroup, type RadioGroupProps } from '../radio/group.tsrx';
import { DatePicker, type DatePickerProps } from '../date-picker/index.tsrx';
import { TimePicker, type TimePickerProps } from '../time-picker/index.tsrx';
import { Switch, type SwitchProps } from '../switch/index.tsrx';
import { Slider, type SliderProps } from '../slider/index.tsrx';
import { TreeSelect, type TreeSelectProps } from '../tree-select/index.tsrx';
import { Cascader, type CascaderProps } from '../cascader/index.tsrx';
import { Rating, type RatingProps } from '../rating/index.tsrx';
import { AutoComplete, type AutoCompleteProps } from '../auto-complete/index.tsrx';
import { Upload, type UploadProps } from '../upload/index.tsrx';
import { TagInput, type TagInputProps } from '../tag-input/index.tsrx';
import { PinCode, type PinCodeProps } from '../pin-code/index.tsrx';

export type { FormFieldProps } from './bind-field.tsrx';

export type FormInputProps = FormFieldProps<InputProps>;
export const FormInput = bindFormField<InputProps>(Input, { emptyValue: '' });

export type FormTextAreaProps = FormFieldProps<TextAreaProps>;
export const FormTextArea = bindFormField<TextAreaProps>(TextArea, { emptyValue: '' });

export type FormInputNumberProps = FormFieldProps<InputNumberProps>;
export const FormInputNumber = bindFormField<InputNumberProps>(InputNumber, {});

export type FormSelectProps = FormFieldProps<SelectProps>;
export const FormSelect = bindFormField<SelectProps>(Select, {});

export type FormCheckboxProps = FormFieldProps<CheckboxProps>;
export const FormCheckbox = bindFormField<CheckboxProps>(Checkbox, {
  valueKey: 'checked',
  emptyValue: false,
});

export type FormCheckboxGroupProps = FormFieldProps<CheckboxGroupProps>;
export const FormCheckboxGroup = bindFormField<CheckboxGroupProps>(CheckboxGroup, {
  emptyValue: [],
});

export type FormRadioProps = FormFieldProps<RadioProps>;
export const FormRadio = bindFormField<RadioProps>(Radio, {
  valueKey: 'checked',
  emptyValue: false,
});

export type FormRadioGroupProps = FormFieldProps<RadioGroupProps>;
export const FormRadioGroup = bindFormField<RadioGroupProps>(RadioGroup, {});

export type FormDatePickerProps = FormFieldProps<DatePickerProps>;
export const FormDatePicker = bindFormField<DatePickerProps>(DatePicker, {
  emptyValue: null,
  dateValue: true,
});

export type FormTimePickerProps = FormFieldProps<TimePickerProps>;
export const FormTimePicker = bindFormField<TimePickerProps>(TimePicker, {
  emptyValue: null,
  dateValue: true,
});

export type FormSwitchProps = FormFieldProps<SwitchProps>;
export const FormSwitch = bindFormField<SwitchProps>(Switch, {
  valueKey: 'checked',
  emptyValue: false,
});

export type FormSliderProps = FormFieldProps<SliderProps>;
export const FormSlider = bindFormField<SliderProps>(Slider, {
  getEmptyValue: (props) => (props.range ? [props.min ?? 0, props.min ?? 0] : (props.min ?? 0)),
});

export type FormTreeSelectProps = FormFieldProps<TreeSelectProps>;
export const FormTreeSelect = bindFormField<TreeSelectProps>(TreeSelect, {});

export type FormCascaderProps = FormFieldProps<CascaderProps>;
export const FormCascader = bindFormField<CascaderProps>(Cascader, {});

export type FormRatingProps = FormFieldProps<RatingProps>;
export const FormRating = bindFormField<RatingProps>(Rating, { emptyValue: 0 });

export type FormAutoCompleteProps = FormFieldProps<AutoCompleteProps>;
export const FormAutoComplete = bindFormField<AutoCompleteProps>(AutoComplete, { emptyValue: '' });

export type FormUploadProps = FormFieldProps<UploadProps>;
export const FormUpload = bindFormField<UploadProps>(Upload, {
  valueKey: 'fileList',
  emptyValue: [],
});

export type FormTagInputProps = FormFieldProps<TagInputProps>;
export const FormTagInput = bindFormField<TagInputProps>(TagInput, { emptyValue: [] });

export type FormPinCodeProps = FormFieldProps<PinCodeProps>;
export const FormPinCode = bindFormField<PinCodeProps>(PinCode, { emptyValue: '' });
