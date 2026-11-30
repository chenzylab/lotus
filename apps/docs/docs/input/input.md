---
title: Input 输入框
category: 输入类
---

用于接收用户输入的文本内容，包含 `Input` 单行输入框和 `TextArea` 多行输入框。

## 代码演示

### 如何引入

```tsrx
import { Input, TextArea } from '@lotus/ripple';
```

### 基本

```tsrx demo
../../src/demos/input/input/basic.tsrx
```

### 三种大小

```tsrx demo
../../src/demos/input/input/size.tsrx
```

### 不可用

```tsrx demo
../../src/demos/input/input/disabled.tsrx
```

### 前缀/后缀

`prefix`/`suffix` 接收任意内容，`showClear` 可以配合前后缀一起使用。

```tsrx demo
../../src/demos/input/input/affix.tsrx
```

### 前置/后置标签

```tsrx demo
../../src/demos/input/input/addon.tsrx
```

### 密码模式

设置 `mode="password"`，内置切换可见性的眼睛图标按钮。

```tsrx demo
../../src/demos/input/input/password.tsrx
```

### 校验状态

```tsrx demo
../../src/demos/input/input/validate-status.tsrx
```

### 受控组件

```tsrx demo
../../src/demos/input/input/controlled.tsrx
```

### 多行输入框

`TextArea` 用于多行文本输入，`rows` 控制默认行数。

```tsrx demo
../../src/demos/input/input/textarea-basic.tsrx
```

### 自动扩展的多行输入框

`autosize` 传 `true` 或 `{ minRows, maxRows }` 对象，随内容自动调整高度。

```tsrx demo
../../src/demos/input/input/textarea-autosize.tsrx
```

### 字数统计与清除

`maxCount` 显示字数统计，`showClear` 展示清除按钮。

```tsrx demo
../../src/demos/input/input/textarea-count.tsrx
```

### ARIA 属性 / 自定义清除图标 / 命令式 focus

`aria-describedby`/`aria-labelledby`/`aria-required`/`aria-invalid` 均可显式传入（`aria-invalid` 不传时会按 `validateStatus="error"` 自动推导）；`clearIcon` 自定义清除按钮图标；`getValueLength` 自定义字符串长度计算规则（配合 `maxLength` 截断判断）；`getInputApi` 交出 `focus()`/`blur()` 命令式句柄。

```tsrx demo
../../src/demos/input/input/imperative.tsrx
```

### 输入框组合

`InputGroup` 通过 Context 统一设置 Input、InputNumber、DatePicker、TimePicker、AutoComplete、Select、Cascader、TreeSelect、TagInput 的尺寸与禁用态，支持传入 Tracked 容器后动态更新。组尺寸覆盖子项尺寸，子项显式 disabled（包括 false）优先于组配置；子项自定义 onFocus/onBlur 覆盖对应组回调。

```tsrx demo
../../src/demos/input/input/input-group.tsrx
```

支持 labelPosition="top" 或 "left"。使用原生 fieldset/legend 为整组命名，label.name 可关联组内输入框的 id。TextArea 与任意自定义控件不在组级配置的支持范围内。

## API 参考

### Input

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| addonAfter | 后置标签 | any | - |
| addonBefore | 前置标签 | any | - |
| aria-describedby | 设置 aria-describedby 属性 | string | - |
| aria-errormessage | 设置 aria-errormessage 属性 | string | - |
| aria-invalid | 显式覆盖 aria-invalid；不传时按 validateStatus="error" 自动推导 | string | - |
| aria-label | 设置 aria-label 属性 | string | - |
| aria-labelledby | 设置 aria-labelledby 属性 | string | - |
| aria-required | 设置 aria-required 属性 | boolean | - |
| borderless | 无边框模式 | boolean | false |
| class | 类名 | string | - |
| clearIcon | 自定义清除按钮图标 | any | - |
| composition | 是否开启输入法模式，开启后输入法未确认期间不会触发 onChange，输入法确认后触发一次 onChange | boolean | false |
| defaultValue | 输入框内容默认值 | string | - |
| disabled | 是否禁用 | boolean | false |
| getInputApi | 交出命令式 API（focus/blur） | `(api: InputApi) => void` | - |
| getValueLength | 自定义计算字符串长度，用于 maxLength 截断判断 | `(value: string) => number` | - |
| hideSuffix | 清除按钮与后缀标签并存时是否隐藏后缀标签 | boolean | false |
| maxLength | 最大输入长度 | number | - |
| mode | 输入框的模式，可选 password | string | "text" |
| placeholder | 占位提示文字 | string | - |
| prefix | 前缀标签 | any | - |
| readOnly | 是否只读，阻止编辑但不改变禁用态的视觉/交互（区别于 disabled，鼠标点击/聚焦仍可用） | boolean | false |
| showClear | 输入框有内容且 hover 或 focus 时展示清除按钮 | boolean | false |
| size | 输入框大小，可选 large、default、small | string | "default" |
| style | 样式 | object | - |
| suffix | 后缀标签 | any | - |
| type | 声明 input 类型，同原生 input 标签的 type 属性 | string | "text" |
| validateStatus | 校验状态，可选 default、error、warning，仅影响展示样式 | string | "default" |
| value | 输入框内容 | string | - |
| onBlur | 输入框失去焦点时的回调 | `(event: FocusEvent) => void` | - |
| onChange | 输入框内容变化时的回调 | `(value: string, event: Event) => void` | - |
| onClear | 点击清除按钮时的回调 | `(event: MouseEvent) => void` | - |
| onCompositionEnd | 输入法组合结束回调 | `(event: CompositionEvent) => void` | - |
| onCompositionStart | 输入法组合开始回调 | `(event: CompositionEvent) => void` | - |
| onCompositionUpdate | 输入法组合更新回调 | `(event: CompositionEvent) => void` | - |
| onEnterPress | 按下回车时的回调 | `(event: KeyboardEvent) => void` | - |
| onFocus | 输入框 focus 时的回调 | `(event: FocusEvent) => void` | - |
| onKeyDown | keydown 回调 | `(event: KeyboardEvent) => void` | - |
| onKeyPress | keypress 回调 | `(event: KeyboardEvent) => void` | - |
| onKeyUp | keyup 回调 | `(event: KeyboardEvent) => void` | - |

### InputApi

`getInputApi` 交出的命令式句柄，对齐 Semi 的 `ref.current.focus()`/`ref.current.blur()`。

| 方法 | 说明 |
| --- | --- |
| focus(options?) | 命令式聚焦；`options.preventScroll` 透传给原生 focus() 的同名选项 |
| blur() | 命令式移出焦点 |

### TextArea

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| aria-describedby | 设置 aria-describedby 属性 | string | - |
| aria-errormessage | 设置 aria-errormessage 属性 | string | - |
| aria-invalid | 设置 aria-invalid 属性 | string | - |
| aria-label | 设置 aria-label 属性 | string | - |
| aria-labelledby | 设置 aria-labelledby 属性 | string | - |
| aria-required | 设置 aria-required 属性 | boolean | - |
| autosize | 是否随内容自动调整高度，可传对象配置最小最大行数 | boolean \| `{ minRows?: number; maxRows?: number }` | false |
| borderless | 无边框模式 | boolean | false |
| class | 类名 | string | - |
| composition | 是否开启输入法模式 | boolean | false |
| cols | 默认列数 | number | - |
| defaultValue | 输入框内容默认值 | string | - |
| disabled | 禁用状态 | boolean | false |
| getTextAreaApi | 交出命令式 API（focus/blur） | `(api: TextAreaApi) => void` | - |
| getValueLength | 自定义计算字符串长度，用于 maxLength 截断判断与 maxCount 计数展示 | `(value: string) => number` | - |
| maxCount | 设置字数限制并显示字数统计 | number | - |
| maxLength | 最大输入长度 | number | - |
| placeholder | 占位提示文字 | string | - |
| readonly | 只读 | boolean | false |
| resize | 是否允许用户拖拽调整尺寸，可选 none、both、horizontal、vertical | string | - |
| rows | 默认行数 | number | 4 |
| showClear | 支持清除 | boolean | false |
| showLineNumber | 显示行号 | boolean | false |
| style | 外层容器样式 | object | - |
| textareaStyle | textarea 元素自身的样式，可用于设置高度等 | object | - |
| value | 输入框内容 | string | - |
| onBlur | 失去焦点时的回调 | `(event: FocusEvent) => void` | - |
| onChange | 内容变化时的回调 | `(value: string, event: Event) => void` | - |
| onClear | 点击清除按钮时的回调 | `(event: MouseEvent) => void` | - |
| onCompositionEnd | 输入法组合结束回调 | `(event: CompositionEvent) => void` | - |
| onCompositionStart | 输入法组合开始回调 | `(event: CompositionEvent) => void` | - |
| onCompositionUpdate | 输入法组合更新回调 | `(event: CompositionEvent) => void` | - |
| onEnterPress | 按下回车的回调（Shift+Enter 不触发） | `(event: KeyboardEvent) => void` | - |
| onFocus | focus 时的回调 | `(event: FocusEvent) => void` | - |
| onKeyDown | keydown 回调 | `(event: KeyboardEvent) => void` | - |
| onKeyPress | keypress 回调 | `(event: KeyboardEvent) => void` | - |
| onKeyUp | keyup 回调 | `(event: KeyboardEvent) => void` | - |
| onResize | autosize 导致高度变化时触发 | `(size: { height: number }) => void` | - |

> `showLineNumber` 支持行号显示。`resize` 仅当显式传入时生效，未传时保留默认的 `vertical` 拖拽调整行为。

### TextAreaApi

`getTextAreaApi` 交出的命令式句柄，与 Input 的 `InputApi` 同一模式。

| 方法 | 说明 |
| --- | --- |
| focus(options?) | 命令式聚焦；`options.preventScroll` 透传给原生 focus() 的同名选项 |
| blur() | 命令式移出焦点 |

### InputGroup

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| children | 支持的输入控件 | any | - |
| size | 统一尺寸 | `MaybeTracked<'small' \| 'default' \| 'large'>` | default |
| disabled | 子项未显式配置时继承 | `MaybeTracked<boolean>` | - |
| label | 组标签，详见下表 | InputGroupLabelProps | - |
| labelPosition | 标签位置 | `'left' \| 'top'` | left |
| onFocus / onBlur | 子控件未提供对应回调时使用 | `(event: FocusEvent) => void` | - |
| class / style | 外层类名 / 样式 | string / object | - |
| aria-label | 无可见标签时的组名称 | string | - |

### InputGroupLabelProps

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| text / children | 标签内容，text 优先 | any | - |
| align | 对齐方式 | `'left' \| 'right'` | left |
| class / style | 标签类名 / 样式 | string / object | - |
| disabled | 标签禁用外观，默认跟随组 | `MaybeTracked<boolean>` | - |
| id | label 元素标识 | string | - |
| name | 关联原生输入框 id | string | - |
| required | 显示必填星号；原生校验由子控件配置 | boolean | false |
| optional | 显示随 locale 更新的可选提示 | boolean | false |
| width | 标签宽度；数值按 px 处理 | number \| string | - |
| extra | 补充说明 | any | - |

## Accessibility

### ARIA

- `validateStatus="error"` 时输入框携带 `aria-invalid="true"`。
- 可通过 `aria-label` 描述输入框用途。
- 密码模式下的眼睛切换按钮、清除按钮均为可聚焦的 `<button>` 元素。

## 设计变量

- `--lotus-height-control-large` / `-default` / `-small`（三档高度）
- `--lotus-color-border`（默认边框色）
- `--lotus-color-primary`（聚焦态边框色）
- `--lotus-color-warning` / `--lotus-color-danger`（校验状态边框色）
- `--lotus-color-disabled-bg` / `--lotus-color-disabled-text`（禁用态）
