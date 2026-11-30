---
title: AiChatDialogue AI 对话
category: 展示类
---

AI 对话消息流展示（不含输入框——lotus 把输入框拆成独立的 `AiChatInput` 组件，两者配对但互相独立，本组件只负责渲染 `chats`）。核心能力是流式内容渲染：`streamingResponseToMessage`/`streamingChatCompletionToMessage` 归约器按 `sequence_number` 顺序处理增量块（含无序缓冲与容错），供外部 SSE 事件处理器直接调用累积成完整消息。

## 代码演示

### 如何引入

```tsrx
import { AiChatDialogue } from '@lotus/ripple';
```

### 基本用法

`chats` 传入即受控，每条消息的 `content` 可以是纯文本或结构化的 `AiContentItem[]`（`reasoning`/`tool_call`/`output_text` 等块）。

```tsrx demo
../../src/demos/show/ai-chat-dialogue/basic.tsrx
```

`AiChatReasoningBlock` 及其 Props、`AiReasoningContentItem` 类型也可从根入口导入，无需创建对话容器。已传 `messageStatus` 且非 completed 时初始展开，未传时初始收起；挂载后的状态更新会刷新标题与文本，但不会覆盖用户的折叠选择。

```tsrx demo
../../src/demos/show/ai-chat-dialogue/reasoning-component.tsrx
```

### 流式响应

用 `streamingResponseToMessage(chunks, state)` 归约器处理 SSE 增量块，返回 `{ message, nextState }`，`nextState` 传入下一次调用形成累积链。

```tsrx demo
../../src/demos/show/ai-chat-dialogue/streaming.tsrx
```

### 任务步骤

`AiChatStep` 展示执行过程，所有步骤初始展开，可分别收起。`steps` 数组引用变化时重新全部展开；仅 `completed` 显示完成状态，其余状态均显示进行中。没有导航 current、action 点击或受控展开 API。

```tsrx demo
../../src/demos/show/ai-chat-dialogue/step.tsrx
```

### 聚合引用摘要

`AiChatAnnotation` 用重叠头像、资料总数和箭头构成聚合入口。只有带 logo 的资料生成头像，头像上限不影响总数或回调。点击、Enter、Space 均回传完整数组；打开预览或链接由业务处理。

```tsrx demo
../../src/demos/show/ai-chat-dialogue/annotation.tsrx
```

### 消息展示与自定义计划

文本块的 `annotations` 会自动聚合于正文之前，过滤 `file_citation` 和 `container_file_citation`，内部头像上限为 15。非流式 Response 转换和流式归约均保留资料字段。

`renderDialogueContentItem` 按内容块 type 注册渲染器，可以覆盖内建类型；tool_call/mcp_call 还可以按工具 name 注册嵌套映射。渲染器接收 `(item, message)` 两个 `MaybeTracked` 容器，交给自定义组件时继续传容器，用 `resolveProp` 读取，以便同一消息更新时内容持续联动。未注册的自定义块不渲染。

```tsrx demo
../../src/demos/show/ai-chat-dialogue/plan.tsrx
```

### 自定义渲染推理内容

`AiChatReasoningBlock.customRenderer` 接收 `{ item, messageStatus }` 容器，可在折叠内容中组合引用摘要与 Markdown。挂载后数据更新不覆盖用户的折叠选择。

```tsrx demo
../../src/demos/show/ai-chat-dialogue/reasoning-annotation.tsrx
```

## API 参考

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| align | 消息对齐方式 | `'leftRight' \| 'leftAlign'` | `'leftRight'` |
| chats | 消息数组，传入即受控 | `AiChatMessage[]` | 无 |
| disabledFileItemClick | 是否禁用文件项点击 | boolean | `false` |
| getAiChatDialogueApi | 获取命令式 API（`selectAll`/`deselectAll`/`scrollToBottom`/`scrollToTop`） | `(api: AiChatDialogueApi) => void` | 无 |
| hints | 空状态下展示的提示语列表 | `string[]` | 无 |
| messageEditRender | 自定义消息编辑态渲染 | `(message) => any` | 无 |
| mode | 消息展示模式 | `'bubble' \| 'noBubble' \| 'userBubble'` | `'bubble'` |
| onAnnotationClick | 点击资料聚合入口，单条 annotation 块也统一回传数组 | `(items: AiAnnotation[]) => void` | 无 |
| renderDialogueContentItem | 按内容 type 或工具 name 覆盖内容渲染 | `AiDialogueContentRendererMap` | 无 |
| onChatsChange | 消息数组变化时的回调（选中态、编辑态等内部交互驱动） | `(chats) => void` | 无 |
| onFileClick | 点击文件项的回调 | `(item) => void` | 无 |
| onHintClick | 点击提示语的回调 | `(hint) => void` | 无 |
| onImageClick | 点击图片项的回调 | `(item) => void` | 无 |
| onMessageBadFeedback | 点踩回调 | `(message) => void` | 无 |
| onMessageCopy | 复制消息回调 | `(message) => void` | 无 |
| onMessageDelete | 删除消息回调 | `(message) => void` | 无 |
| onMessageEdit | 编辑消息回调 | `(message, content) => void` | 无 |
| onMessageGoodFeedback | 点赞回调 | `(message) => void` | 无 |
| onMessageReset | 重新生成回调 | `(message) => void` | 无 |
| onReferenceClick | 点击引用条回调 | `(message) => void` | 无 |
| onSelect | 选中状态变化回调（`selecting` 模式下） | `(selectedIds) => void` | 无 |
| renderHintBox | 自定义提示语渲染 | `(args) => any` | 无 |
| roleConfig | 角色展示配置（头像/名称） | `DialogueRoleConfig` | 无 |
| selecting | 是否处于多选模式 | boolean | 无 |
| showReference | 是否展示引用条 | boolean | `false` |
| showReset | 是否展示重新生成按钮 | boolean | `true` |

`AiChatMessage` 关键字段：`{ id, role, content?: string | AiContentItem[], status?, like?, dislike?, editing? }`。

**AiChatReasoningBlockProps**

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| item | 推理内容，包含 type: reasoning 及可选 summary/content 字符串数组 | `MaybeTracked<AiReasoningContentItem>` | 必传 |
| messageStatus | 更新标题并决定初始展开状态；未传时初始收起 | `MaybeTracked<AiMessageStatus>` | 无 |

| customRenderer | 自定义折叠内容，接收响应式 item/messageStatus | `(props: Omit<AiChatReasoningBlockProps, 'customRenderer'>) => any` | 无 |

**AiChatStepProps**

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| steps | 任务步骤数组，更新数组后重置为全部展开 | `MaybeTracked<AiChatStepItem[]>` | 必传 |

`AiChatStepItem`：`type?: string`、`status?: string`、`summary?: string`、`actions?: AiChatStepAction[]`。`AiChatStepAction`：`status?: string`、`summary?: string`、`description?: string`、`icon?: unknown`。type 与 action.status 保留在数据中，不参与状态展示。

**AiChatAnnotationProps**

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| annotation | 完整资料数组 | `MaybeTracked<AiAnnotation[]>` | 必传 |
| maxCount | 可见 logo 头像上限，溢出显示 +N | `MaybeTracked<number>` | 必传，无默认值 |
| description | 自定义摘要，空字符串回退为数量及语言文案 | `MaybeTracked<string>` | 数量 + 篇资料 |
| onClick | 原生按钮激活事件和完整资料数组 | `(event: MouseEvent, items: AiAnnotation[]) => void` | 无 |

`AiAnnotation` 的 `type/title/logo/url/detail/start_index/end_index` 均可选，并保留任意业务字段。`AiTextContentItem.annotations?: AiAnnotation[]` 表示文本关联资料；`AiCustomContentItem` 允许自定义 type 与业务载荷。数据、状态和 description 更新时须传 Tracked 容器。

## Accessibility

流式内容更新时的屏幕阅读器体验是本组件的重点无障碍设计：全程 `aria-live="polite"` 会导致每次 token 追加都触发播报（等同逐字打断朗读，不可用）。已按行业最佳实践（生成期间抑制播报、完成后播报一次完整结果）实现——`isAnyMessageStreaming(chats)` 纯函数驱动消息列表的 `aria-live` 在存在 `in_progress` 消息时降级为 `'off'`，全部消息完成后恢复 `'polite'`，已通过 Foundation 单测 + e2e 回归 + 真机验证三阶段状态转换。

## 设计变量

- `--lotus-color-bg-0` / `-bg-1`
- `--lotus-color-text-0` / `-text-1` / `-text-2`
- `--lotus-color-primary`
- `--lotus-color-ai-general`（AI 消息标识渐变色）
- `--lotus-border-radius-medium`
