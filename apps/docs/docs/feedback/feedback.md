---
title: Feedback 用户反馈
category: 反馈类
---

采集文字、表情、单选、多选或自定义反馈。默认使用底部 SideSheet，也可使用 Modal。

## 代码演示

### 如何引入

```tsrx
import { Feedback, type FeedbackProps, type FeedbackValue } from '@lotus/ripple';
```

### 基本使用

默认 `mode="popup"`、`type="emoji"`。选择 😞 时可以补充原因；再次选择表情会清除原原因。提交与取消由调用方更新 `visible`，回调接收事件；通过 `onValueChange` 保存反馈值。

```tsrx demo
../../src/demos/feedback/feedback/basic.tsrx
```

### 文字类型

`textAreaProps` 支持 TextArea 的属性，包括预填值、最大字数及独立事件。子控件 `onChange` 先于 `onValueChange` 执行。示例还演示提交失败后保留输入、成功后清空，以及切换语言。成功不会自动关闭反馈窗口。

```tsrx demo
../../src/demos/feedback/feedback/text.tsrx
```

### 单选反馈

默认垂直排列，options 使用 lotus 的 `{ value, label }` 对象。数字 `0` 是有效选择。defaultValue 初始化显示与提交判定。

```tsrx demo
../../src/demos/feedback/feedback/radio.tsrx
```

### 多选反馈

使用 CheckboxGroup 配置选项，值为字符串或数字数组。未选择时默认禁用提交。

```tsrx demo
../../src/demos/feedback/feedback/checkbox.tsrx
```

### 自定义反馈内容

`type="custom"` 时消费 children，反馈值由业务维护，通过 `okButtonProps.disabled` 决定是否可提交。

```tsrx demo
../../src/demos/feedback/feedback/custom.tsrx
```

### 模态对话框形式

`mode="modal"` 继承 lotus Modal 的属性。示例包含默认表情反馈和受控文字反馈；向 value 传递 Tracked 容器。按钮覆盖示例自定义 `onClick`，因此提交逻辑由该处理器自行执行。

```tsrx demo
../../src/demos/feedback/feedback/modal.tsrx
```

### 反馈完成提示

完成提示由业务通过 `renderContent`、`footer={null}`、标题及受控 visible 实现。示例在 1500ms 后关闭，关闭后重置展示状态，卸载时清理计时器。

```tsrx demo
../../src/demos/feedback/feedback/thanks.tsrx
```

## API 参考

### FeedbackProps

| 属性               | 说明                                                 | 类型                                                           | 默认值     |
| ------------------ | ---------------------------------------------------- | -------------------------------------------------------------- | ---------- |
| mode               | 容器模式；popup 为底部 SideSheet                     | `'popup' \| 'modal'`                                           | `'popup'`  |
| type               | 反馈类型                                             | `'text' \| 'emoji' \| 'radio' \| 'checkbox' \| 'custom'`       | `'emoji'`  |
| visible            | 受控显隐；响应式更新需传 Tracked 容器                | `MaybeTracked<boolean>`                                        | `false`    |
| onValueChange      | 反馈值变化；子控件回调先执行                         | `(value: FeedbackValue) => void`                               | —          |
| textAreaProps      | text 及负面 emoji 的 TextArea 配置                   | `TextAreaProps`                                                | `{}`       |
| radioGroupProps    | radio 的 RadioGroup 配置，默认纵向                   | `RadioGroupProps`                                              | `{}`       |
| checkboxGroupProps | checkbox 的 CheckboxGroup 配置，默认纵向             | `CheckboxGroupProps`                                           | `{}`       |
| renderContent      | 包装或替换默认内容，所有 type 可用；可读取响应式状态 | `(content: any) => any`                                        | —          |
| children           | custom 内容                                          | any                                                            | —          |
| onOk               | 提交事件；Promise 等待期间显示 loading               | `(event: MouseEvent) => void \| Promise<any>`                  | —          |
| onCancel           | 取消/关闭事件；Esc 可产生 KeyboardEvent              | `(event: MouseEvent \| KeyboardEvent) => void \| Promise<any>` | —          |
| okButtonProps      | 最后展开的提交按钮配置                               | `Partial<ButtonProps>`                                         | `{}`       |
| cancelButtonProps  | 最后展开的取消按钮配置                               | `Partial<ButtonProps>`                                         | `{}`       |
| footer             | 自定义操作区；null/false 隐藏；支持 Tracked 内容     | any                                                            | 默认按钮组 |
| title              | 标题，支持 Tracked 内容                              | any                                                            | —          |
| afterClose         | 关闭动画结束后执行                                   | `() => void`                                                   | —          |

`FeedbackValue = string | number | Array<string | number> | FeedbackEmojiResult`；`FeedbackEmojiResult = { emoji?: string; text?: string }`。无顶层 value/defaultValue、disabled 或 loading 属性。

两种模式均支持容器原有的 class、style、bodyStyle、maskStyle、visible、title、footer、children、closable、closeIcon、closeOnEsc、maskClosable、mask、motion、keepDOM、width、height、zIndex、size、getPopupContainer、aria-label。

| 模式  | 额外继承属性                                                                                                                                                                  | 默认差异                                                                                         |
| ----- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| popup | afterVisibleChange、headerStyle、disableScroll、placement、canVerticalSetWidth                                                                                                | bottom、mask=false、disableScroll=false、canVerticalSetWidth=true、height=auto；closeOnEsc=false |
| modal | header、icon、modalContentClass、okText、cancelText、okType、hasCancel、confirmLoading、cancelLoading、centered、fullScreen、maskFixed、lazyRender、preventScroll、footerFill | 沿用 Modal，默认按钮文案为 Feedback.submit/cancel；closeOnEsc=true                               |

完整类型为以 mode 区分的 `FeedbackModalProps | FeedbackSideSheetProps`。容器属性细节见 [Modal](/show/modal) 和 [SideSheet](/show/side-sheet)；没有嵌套 ModalProps/SideSheetProps 对象，也不声明 lotus 容器尚未提供的 modalRender/content/direction。

同步回调成功返回或 Promise fulfilled 后清空内部非受控值，不额外发送 `onValueChange(null)`；Promise rejected 保留输入并退出 loading，允许重试。visible 由调用方控制，外部单纯隐藏/重开会保留值。value/defaultValue 应通过相应子控件配置传入；受控 value 继续由调用方维护，成功不会擅自写回外部容器。输入框和选择控件在等待时禁用，默认重复提交/取消会被拦截。

`okButtonProps` / `cancelButtonProps` 可覆盖 disabled、loading 和 onClick；自定义 onClick 会绕过默认回调与清空链。popup 关闭后先调用 afterVisibleChange(false)，再调用 afterClose。

## Accessibility

表情使用有中英文名称的原生 button，支持 Enter/Space，并通过 aria-pressed 表达选择。焦点陷阱、关闭后归还焦点及 Esc 由底层容器处理。TextArea 默认可访问名称和占位、提交/取消文案均消费 Feedback locale，并随 ConfigProvider 更新。

## 设计变量

使用既有 spacing、border-radius、font-h1、color-primary、color-focus-border 与 disabled Token。组件不引入外部运行时依赖。
