---
title: Chat 聊天
category: 展示类
---

对话界面：消息列表（Markdown 渲染、多模态内容、复制 / 点赞 / 点踩 / 重新生成 / 删除）、提示、停止生成、清空上下文、附件上传与输入区。消息数据完全由使用方管理，组件只在用户操作时通过 `onChatsChange` 给出新数组。

## 代码演示

### 如何引入

```tsrx
import { Chat } from '@lotus/ripple';
```

### 基本用法

`chats` 传入即为受控模式，用户发送、删除、点赞等操作后通过 `onChatsChange` 拿到新的完整数组。消息内容按 Markdown 渲染，围栏代码块带语言名和复制按钮。`roleConfig` 按角色配置名称与头像。

```tsrx demo
../../src/demos/show/chat/basic.tsrx
```

### 对齐方式与气泡模式

`align` 控制用户消息是否在右侧；`mode` 控制气泡：`bubble` 全部带气泡，`userBubble` 只有用户消息带气泡，`noBubble` 都不带。

```tsrx demo
../../src/demos/show/chat/mode-align.tsrx
```

### 生成中、停止与清空上下文

最后一条消息 `status` 为 `loading` / `incomplete` 时视为生成中：开启 `showStopGenerate` 后显示"停止"按钮并禁止发送。最后一条助手消息带"重新生成"，点击后被替换为一条 `loading` 消息并回调 `onMessageReset`。`showClearContext` 在输入区左侧显示清空按钮，点击后追加一条分隔线。`hints` 中的提示点击后作为用户消息发送。

```tsrx demo
../../src/demos/show/chat/generate.tsrx
```

### 自定义渲染

`chatBoxRenderConfig` 可以分别替换标题、头像、内容、操作区，或用 `renderFullChatBox` 接管整条消息，每个函数都能拿到默认节点。`renderInputArea` 自定义输入区，`detailProps` 里提供了默认的清空、上传、输入框、发送四个节点。

```tsrx demo
../../src/demos/show/chat/custom-render.tsrx
```

### 附件上传

默认支持点击、拖拽、粘贴三种方式添加附件，可用 `enableUpload` 单独关闭。附件全部上传成功后才能发送，发送的内容会组装成多模态数组（文本、`image_url`、`file_url`）。

```tsrx demo
../../src/demos/show/chat/upload.tsrx
```

## API 参考

### ChatProps

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| align | 对齐方式，`leftRight` 时用户消息在右侧 | `'leftRight' \| 'leftAlign'` | `'leftRight'` |
| bottomSlot | 输入区下方插槽 | any | 无 |
| canSend | 显式控制能否发送；不传时按"有内容、附件都已上传成功、且不在生成中"判断 | boolean | 无 |
| chatBoxRenderConfig | 消息各部分的自定义渲染 | `ChatBoxRenderConfig` | 无 |
| chats | 消息数组，传入即受控；需要持续响应外部更新时传 `track()` 容器 | `ChatMessage[]` | 无 |
| class | 类名 | string | 无 |
| customMarkDownComponents | 覆盖消息 Markdown 的元素渲染，见 MarkdownRender `components` | `MarkdownComponents` | 无 |
| defaultChats | 非受控模式下的初始消息（lotus 扩展） | `ChatMessage[]` | `[]` |
| enableUpload | 附件上传方式开关，布尔值统一控制，对象可分别控制 | `boolean \| { clickUpload?: boolean; dragUpload?: boolean; pasteUpload?: boolean }` | 全部开启 |
| escapeHtml | 是否转义用户消息中的 HTML 标签，避免被 Markdown 渲染吞掉 | boolean | `true` |
| getChatApi | 挂载后交出命令式 API | `(api: ChatApi) => void` | 无 |
| hintCls | 提示区类名 | string | 无 |
| hints | 提示列表，点击后作为用户消息发送 | `string[]` | 无 |
| hintStyle | 提示区样式 | object | 无 |
| inputBoxCls | 输入区类名 | string | 无 |
| inputBoxStyle | 输入区样式 | object | 无 |
| markdownRenderProps | 透传给消息内 MarkdownRender 的参数 | `MarkdownRenderProps` | 无 |
| mode | 气泡模式 | `'bubble' \| 'noBubble' \| 'userBubble'` | `'bubble'` |
| placeholder | 输入框占位文字 | string | 无 |
| renderDivider | 自定义清空上下文的分隔线 | `(message) => any` | 无 |
| renderHintBox | 自定义单条提示 | `(props: { content; index; onHintClick }) => any` | 无 |
| renderInputArea | 自定义输入区 | `(props: RenderInputAreaProps) => any` | 无 |
| roleConfig | 按角色配置名称、头像、颜色 | `Record<string, ChatRoleMeta>` | 无 |
| sendHotKey | 发送快捷键，另一种组合用于换行 | `'enter' \| 'shift+enter'` | `'enter'` |
| showClearContext | 是否显示清空上下文按钮 | boolean | `false` |
| showStopGenerate | 生成中是否显示停止按钮（并禁止发送） | boolean | `false` |
| style | 自定义样式 | object | 无 |
| topSlot | 消息列表上方插槽 | any | 无 |
| uploadProps | 透传给上传组件的参数（`fileList` / `showUploadList` 由组件接管） | `Partial<UploadProps>` | 无 |
| uploadTipProps | 上传按钮的 Tooltip 参数，传入即显示 | `Partial<TooltipProps>` | 无 |
| onChatsChange | 消息数组变化 | `(chats: ChatMessage[]) => void` | 无 |
| onClear | 清空上下文 | `() => void` | 无 |
| onHintClick | 点击提示 | `(hint: string) => void` | 无 |
| onInputChange | 输入内容或附件变化 | `(props: { value: string; attachment: ChatAttachment[] }) => void` | 无 |
| onMessageBadFeedback | 点踩 | `(message) => void` | 无 |
| onMessageCopy | 复制消息（同时写入剪贴板并提示） | `(message) => void` | 无 |
| onMessageDelete | 删除消息（确认后触发） | `(message) => void` | 无 |
| onMessageGoodFeedback | 点赞 | `(message) => void` | 无 |
| onMessageReset | 重新生成 | `(message) => void` | 无 |
| onMessageSend | 发送消息，带原始文本与附件 | `(content: string, attachment: ChatAttachment[]) => void` | 无 |
| onStopGenerator | 点击停止 | `(event: MouseEvent) => void` | 无 |

### ChatMessage

| 属性 | 说明 | 类型 |
| --- | --- | --- |
| id | 唯一标识 | string |
| role | 角色，`divider` 表示清空上下文的分隔线 | `'user' \| 'assistant' \| 'system' \| 'divider' \| string` |
| content | 文本（按 Markdown 渲染）或多模态数组 | `string \| ChatContent[]` |
| status | 状态，`loading` 显示加载动画，`error` 显示错误气泡 | `'loading' \| 'incomplete' \| 'complete' \| 'error'` |
| createAt | 创建时间戳 | number |
| like / dislike | 点赞 / 点踩状态 | boolean |

`ChatContent` 为 `{ type: 'text'; text }`、`{ type: 'image_url'; image_url: { url } }` 或 `{ type: 'file_url'; file_url: { url; name; size?; type? } }`。

### ChatRoleMeta

| 属性 | 说明 | 类型 |
| --- | --- | --- |
| name | 显示名称 | string |
| avatar | 头像：字符串视为图片地址，也可以传任意节点 | `string \| any` |
| color | 头像底色 | string |

### ChatBoxRenderConfig

| 属性 | 说明 | 类型 |
| --- | --- | --- |
| renderChatBoxAvatar | 自定义头像 | `(props: { role; message; defaultAvatar }) => any` |
| renderChatBoxTitle | 自定义标题 | `(props: { role; message; defaultTitle }) => any` |
| renderChatBoxContent | 自定义内容，`className` 为默认气泡的类名 | `(props: { role; message; defaultContent; className }) => any` |
| renderChatBoxAction | 自定义操作区 | `(props: { message; defaultActions; defaultActionsObj; className }) => any` |
| renderFullChatBox | 接管整条消息 | `(props: { role; message; defaultNodes: { avatar; title; content; action }; className }) => any` |

### ChatApi

| 方法 | 说明 |
| --- | --- |
| sendMessage(content, attachment?) | 以用户身份发送一条消息 |
| resetMessage() | 重新生成最后一条消息 |
| clearContext() | 清空上下文 |
| scrollToBottom(animation?) | 滚动到底部 |

## Accessibility

- 消息列表是 `role="log"` 区域，加载中的消息有"正在生成"的状态提示。
- 操作区按钮都有可访问名称，点赞 / 点踩带 `aria-pressed`；删除需要在确认框里确认。
- 与 Semi 的差异：Semi 的操作区平时用 `visibility: hidden` 隐藏，按钮无法获得焦点；lotus 平时只把透明度设为 0，键盘 Tab 到按钮时整行显示。
- 提示项、附件移除用原生按钮，可键盘操作；Enter 发送时会跳过输入法组字阶段的回车。
- 加载动画在 `prefers-reduced-motion` 下停止。

## 设计变量

- `--lotus-color-fill-0`：助手消息气泡、提示悬停背景
- `--lotus-color-primary`：用户消息气泡
- `--lotus-color-danger-hover`：错误消息气泡
- `--lotus-color-text-0` / `-text-1` / `-text-2`：标题、正文、图标
- `--lotus-color-border`：输入框、提示、回到底部按钮描边
- `--lotus-palette-tertiary-8`：代码块顶栏
- `--lotus-border-radius-large`：气泡、提示、代码块圆角
