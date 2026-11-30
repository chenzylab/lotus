---
title: Form 表单
category: 输入类
---

表单容器，接管字段的值/校验/错误信息展示。

## 代码演示

### 如何引入

```tsrx
import { Form, Field } from '@lotus/ripple';
```

### 基本用法

`Form` 通过 Context 下发数据流，`Field` 接管字段的 value/error/touched。Ripple 没有 React 那种 render-prop 机制，`Field` 的 `Comp` 以"组件作为显式 prop"传入，需要自行桥接到具体输入组件的 props 形状（如 Input 的 `onChange(value, event)`）。

```tsrx demo
../../src/demos/input/form/basic.tsrx
```

### 校验规则

`rules` 支持 `required`/`pattern`/`min`/`max`/自定义 `validator`（同步或异步），默认在 `blur` 时触发校验，可通过 `trigger` 调整时机。

```tsrx demo
../../src/demos/input/form/rules.tsrx
```

### formApi

通过 `getFormApi` 拿到 `formApi` 引用，可在 Form 外部调用 `setValue`/`getValue`/`validate`/`submitForm`/`reset`。

```tsrx demo
../../src/demos/input/form/form-api.tsrx
```

### ArrayField

动态增删的字段数组，常见于"批量添加联系人"一类场景。`Comp` 收到 `{ arrayFields, add, addWithInitValue }`，`arrayFields` 每一项带 `key`/`field`/`remove`，行内字段名形如 `contacts[0]`，可直接传给 `Field` 的 `field`。

```tsrx demo
../../src/demos/input/form/array-field.tsrx
```

### 直接绑定控件

`FormInput` 等字段控件复用 `Field` 的值、校验和布局，无需手写 `Comp`。原控件的 `onChange` 保留全部参数，执行后将值写入表单；`value`、`checked`、`fileList` 由表单统一管理，初值使用 `initValues` 或 `initValue`。

```tsrx demo
../../src/demos/input/form/bound-fields.tsrx
```

### 日期、浮层与文件字段

日期、时间即使启用 `onChangeWithDateFirst` 交换回调参数，表单仍保存实际日期值。文件字段接管 `fileList`，示例关闭自动上传以便本地试用。

```tsrx demo
../../src/demos/input/form/complex-fields.tsrx
```

### 标签、分区与组合字段

`FormSection` 只分区，不改变字段路径。`FormInputGroup` 汇总已挂载后代字段的错误，保留普通子内容；字段卸载后清理对应错误。它与 Semi 只筛选直接字段子节点的方式不同。

```tsrx demo
../../src/demos/input/form/helpers.tsrx
```

## API 参考

### Form

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| autoScrollToError | 校验失败（onSubmitFail 触发）后自动滚动到第一个错误字段 | boolean | false |
| class | 类名 | string | - |
| disabled | 统一禁用所有 Field | boolean | false |
| getFormApi | 挂载时回调，传入 formApi 引用 | `(formApi: FormApi) => void` | - |
| initValues | 表单初始值，仅挂载时消费一次 | `FormValues` | {} |
| labelPosition | 统一配置 Field 中 label 的位置，可选 top、left | string | "top" |
| labelWidth | 统一配置 label 宽度 | string \| number | - |
| layout | 表单整体布局方向，可选 vertical、horizontal（影响字段间距节奏，区别于控制单个字段内部排列的 labelPosition） | string | "vertical" |
| style | 内联样式 | object | - |
| onReset | 重置时的回调 | `() => void` | - |
| onSubmit | 校验全部通过后的提交回调 | `(values: FormValues) => void` | - |
| onSubmitFail | 校验未通过时的回调 | `(errors: FormErrors, values: FormValues) => void` | - |
| onValueChange | 任意字段值变化时的回调 | `(values: FormValues, changed: FormValues) => void` | - |

### Field

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| Comp | 实际渲染的输入组件，接收 `{ id, value, disabled, validating, onChange, onBlur, 'aria-label', 'aria-labelledby', 'aria-describedby', 'aria-errormessage', 'aria-invalid', 'aria-required' }` | `(props: FieldRenderProps) => any` | 必填 |
| class | 类名 | string | - |
| convert | 值写入 formState 前的转换函数 | `(value: any) => any` | - |
| extraText | 字段说明文字，区别于 helpText，可配合 extraTextPosition 摆在控件下方或 label 旁边 | any | - |
| extraTextPosition | extraText 的展示位置 | `'middle' \| 'bottom'` | "bottom" |
| field | 字段名，对应 `formState.values` 中的 key，支持 `contacts[0]` 这类路径记法（配合 ArrayField） | string | 必填 |
| helpText | 无错误信息时展示的提示内容 | any | - |
| initValue | 仅挂载时消费一次；当前路径尚无值时作为初值，Form.initValues 已有值优先 | any | - |
| keepState | 字段卸载后是否保留其值/校验态，供重新挂载时复用 | boolean | false |
| label | label 文案或配置对象，不传时默认与 field 同名 | `string \| FormLabelProps` | - |
| id | 控件 id，用于关联标签、帮助和错误容器 | string | field |
| disabled | 覆盖组或表单禁用状态 | `MaybeTracked<boolean>` | - |
| labelPosition | 覆盖 Form 级配置 | string | - |
| labelWidth | 覆盖 Form 级配置 | string \| number | - |
| noErrorMessage | 不自动展示错误信息 | boolean | false |
| noLabel | 不展示 label | boolean | false |
| rules | 校验规则数组 | `FormRule[]` | - |
| style | 内联样式 | object | - |
| trigger | 触发校验的时机，可组合 blur、change、mount（挂载后立即校验一次），传 custom 或空数组表示完全不自动触发 | `Array<'blur' \| 'change' \| 'mount' \| 'custom'>` | ['blur'] |
| validateStatus | 手动指定字段校验态，优先级高于 rules 校验产出的错误态 | `'default' \| 'warning' \| 'error'` | - |

`FormRule` 结构：`{ required?: boolean; pattern?: RegExp; min?: number; max?: number; message?: string; validator?: (value, values) => string | undefined | Promise<string | undefined> }`。

`FieldRenderProps.validating` 是异步 `validator` 规则执行期间的 loading 态，Semi 自身没有这个状态，lotus 主动新增；只有 rules 里含 `validator` 时才会变 true，同步规则不会产生这个状态。

### ArrayField

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| Comp | 实际渲染内容，接收 `{ arrayFields, add, addWithInitValue }` | `(props: ArrayFieldRenderProps) => any` | 必填 |
| field | 该数组字段在 `formState.values` 中的 key | string | 必填 |
| initValue | 非受控模式下的初始数组值，仅挂载时消费一次 | `unknown[]` | - |

`ArrayFieldRenderProps` 结构：

| 字段 | 说明 |
| --- | --- |
| arrayFields | 当前行数组，每项为 `{ key, field, remove }`，`field` 形如 `contacts[0]`，可直接传给 `Field` 的 `field` |
| add(index?) | 在指定位置插入一个空行，不传 index 时追加到末尾 |
| addWithInitValue(rowValue, index?) | 同 add，但插入指定初始值而非空值 |

### Slot

不绑定字段名的纯布局占位，复用 Field 的 label/控件两栏布局展示任意内容，不参与表单的值/校验/提交。

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| children | 展示内容 | any | - |
| label | label 文案 | string | - |
| labelPosition | 覆盖 Form 级配置 | string | - |
| labelWidth | 覆盖 Form 级配置 | string \| number | - |

### FormApi

| 方法 | 说明 |
| --- | --- |
| getError(field) | 获取字段的当前错误信息 |
| getFieldExist(field) | 字段当前是否已注册 |
| getFormState() | 获取完整当前状态（values/errors/touched/validating） |
| getInitValue(field) | 获取单个字段挂载时的初始值 |
| getInitValues() | 获取 Form 挂载时刻的完整初始值快照 |
| getTouched(field) | 获取字段的 touched 状态，未设置时为 false |
| getValue(field) | 获取单个字段的值 |
| getValues() | 获取所有字段的值 |
| reset() | 重置表单到挂载时的初始快照 |
| scrollToError(options?) | 滚动到第一个当前有错误的字段 |
| scrollToField(field, options?) | 滚动到指定字段 |
| setValue(field, value) | 设置单个字段的值 |
| setValues(values) | 批量设置字段值 |
| submitForm() | 手动触发提交（含全量校验） |
| validate(fields?) | 手动触发校验，不传参数时校验全部字段 |

### 字段控件

全部使用根入口具名导出，对应的类型名为组件名加 `Props`，例如 `FormInputProps`。支持 `Field` 的所有字段配置，省去 `Comp`；原控件的 `class` / `style` 保留用于控件，外层字段布局改用 `fieldClassName` / `fieldStyle`。`field` 必填，`id` 未指定时自动生成。原控件的 `value` / `checked` / `fileList` 及其默认值属性由表单接管，不开放重复控制。

| 导出 | 原控件 | 接管属性 | 未初始化时传给控件的值 |
| --- | --- | --- | --- |
| FormInput | Input | value | `''` |
| FormTextArea | TextArea | value | `''` |
| FormInputNumber | InputNumber | value | undefined |
| FormSelect | Select | value | undefined |
| FormCheckbox | Checkbox | checked | false |
| FormCheckboxGroup | CheckboxGroup | value | [] |
| FormRadio | Radio | checked | false |
| FormRadioGroup | RadioGroup | value | undefined |
| FormDatePicker | DatePicker | value | null |
| FormTimePicker | TimePicker | value | null |
| FormSwitch | Switch | checked | false |
| FormSlider | Slider | value | min（默认 0）；range 时为 `[min, min]` |
| FormTreeSelect | TreeSelect | value | undefined |
| FormCascader | Cascader | value | undefined |
| FormRating | Rating | value | 0 |
| FormAutoComplete | AutoComplete | value | `''` |
| FormUpload | Upload | fileList | [] |
| FormTagInput | TagInput | value | [] |
| FormPinCode | PinCode | value | `''` |

`SelectOption` / `SelectOptGroup` 继续从既有独立入口导入。控件的其它公开属性保持原契约，字段同名属性以本页为准。原 `onChange` 先执行，正常返回后更新字段；回调抛出时不写入本次值。日期和时间包装识别参数交换设置，业务回调仍收到原参数。默认在焦点离开整个控件时触发 blur 校验，控件内部切换焦点不重复校验。

### FormLabel

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| text | 标签内容，指定后优先于 children | `MaybeTracked<any>` | - |
| children | 未指定 text 时的内容 | any | - |
| extra | 补充说明 | `MaybeTracked<any>` | - |
| name | 关联控件的 id，对应 label 的 for | string | `''` |
| id | 标签元素 id | string | - |
| align | 文字对齐，按书写方向映射 start/end | `'left' \| 'right'` | left |
| width | 标签宽度，数字为 px | string \| number | - |
| required | 显示必填星号 | `MaybeTracked<boolean>` | false |
| optional | 显示语言包中的可选提示 | `MaybeTracked<boolean>` | false |
| disabled | 禁用颜色 | `MaybeTracked<boolean>` | false |
| class / style | 类名与内联样式 | string / object | - |

### FormErrorMessage

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| error | 错误内容，优先于 helpText；数组过滤空值后用逗号连接 | `MaybeTracked<any>` | - |
| helpText | 无错误时显示的帮助内容 | `MaybeTracked<any>` | - |
| validateStatus | 手动状态，error 配合空字符串 error 时隐藏帮助内容 | `MaybeTracked<string>` | - |
| showValidateIcon | 显示错误或警告图标 | `MaybeTracked<boolean>` | false |
| isInInputGroup | 组合字段内使用错误图标 | boolean | false |
| errorMessageId | 错误容器 id | string | - |
| helpTextId | 帮助容器 id | string | - |
| class / style | 类名与内联样式 | string / object | - |

布尔值、数值和无内容不渲染；错误容器使用 `role="alert"`，帮助容器不播报为错误。

### FormSection

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| text | 分区标题 | `MaybeTracked<any>` | - |
| children | 分区内容，不增加字段路径前缀 | any | - |
| class / style | 类名与内联样式 | string / object | - |

### FormInputGroup

继承 `InputGroupProps`，包括对象形式的 `label`、`labelPosition`、`size`、`disabled`、`onFocus`、`onBlur`、`class`、`style` 和 `children`。未显式指定时从 Form 继承禁用和标签位置。后代字段隐藏各自标签与错误，合并错误显示在组底部，字段错误 ARIA 关联该区域。

| 新增属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| extraText | 组合字段补充说明 | `MaybeTracked<any>` | - |
| extraTextPosition | middle 位于组合控件之前，bottom 位于控件之后、错误之前 | `'middle' \| 'bottom'` | bottom |

与 Semi 的差异：lotus 使用 `FormInput` 等具名入口，保留默认 blur 校验和空字符串；不追加表单 values 到业务 `onChange` 参数，也不提供 React HOC/hooks。组合组通过 Context 收集实际挂载的后代字段，保留普通内容。异步远程校验去重、静默校验仍未实现。

## Accessibility

### ARIA

- Field 的错误信息容器携带 `role="alert"`，屏幕阅读器会在错误出现时自动播报。
- label 与输入控件通过 `<label for>` 真正关联到原生 id（`Comp` 需要把 `id` prop 透传给具体控件），同时补充 `aria-label`/`aria-labelledby` 兜底。
- `aria-describedby` 关联 extraText/helpText 容器，`aria-errormessage` 关联错误信息容器，`aria-invalid` 反映当前是否处于错误态，`aria-required` 由 rules 中是否含 `required` 规则推导。

## 设计变量

- `--lotus-spacing-base` / `--lotus-spacing-tight`（Field 间距）
- `--lotus-color-danger`（错误信息文字色）
- `--lotus-color-text-1` / `--lotus-color-text-2`（label/提示文字色）
