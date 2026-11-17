/**
 * Chat 消息数据结构与纯函数（逻辑对齐 Semi semi-foundation/chat/foundation.ts、
 * inputboxFoundation.ts、chatBoxActionFoundation.ts，按 lotus 规范改写为纯函数）。
 */

export type ChatRole = 'user' | 'assistant' | 'system' | 'divider' | (string & {});
export type ChatMessageStatus = 'loading' | 'incomplete' | 'complete' | 'error';

/** 多模态内容片段（对齐 Semi Content）。 */
export interface ChatContent {
  type: 'text' | 'image_url' | 'file_url';
  text?: string;
  image_url?: { url: string; [key: string]: any };
  file_url?: { url: string; name: string; size?: string | number; type?: string; [key: string]: any };
}

export interface ChatMessage {
  id: string;
  role: ChatRole;
  name?: string;
  content?: string | ChatContent[];
  parentId?: string;
  createAt?: number;
  status?: ChatMessageStatus;
  like?: boolean;
  dislike?: boolean;
  [key: string]: any;
}

/** 输入框里的附件（Upload 的 FileItem 子集）。 */
export interface ChatAttachment {
  uid: string;
  name?: string;
  url?: string;
  size?: string | number;
  status?: string;
  percent?: number;
  fileInstance?: { type?: string } | File;
}

export type SendHotKey = 'enter' | 'shift+enter';

export interface EnableUploadProps {
  pasteUpload?: boolean;
  dragUpload?: boolean;
  clickUpload?: boolean;
}

export const PIC_SUFFIXES = ['png', 'jpg', 'jpeg', 'gif', 'bmp', 'webp'];
/** 距底部超过该距离时显示"回到底部"按钮（对齐 Semi SHOW_SCROLL_GAP）。 */
export const SHOW_SCROLL_GAP = 100;

let idCounter = 0;

/** 生成递增的消息 id（纯计数器，测试可重复）。 */
export function nextMessageId(): string {
  idCounter += 1;
  return `lotus-chat-msg-${idCounter}`;
}

/** 按文件名后缀或 MIME 判断是否图片。 */
export function isImageFile(name: string | undefined, mime: string | undefined): boolean {
  if (mime?.startsWith('image/')) return true;
  const suffix = (name ?? '').split('.').pop()?.toLowerCase() ?? '';
  return PIC_SUFFIXES.includes(suffix);
}

/**
 * 发送内容：没有附件时就是输入文本；有附件时组装成多模态数组
 * （文本在前，图片转 image_url、其余转 file_url）。
 */
export function buildSendContent(input: string, attachments: ChatAttachment[] = []): string | ChatContent[] {
  if (attachments.length === 0) return input;
  const content: ChatContent[] = [];
  if (input) content.push({ type: 'text', text: input });
  for (const item of attachments) {
    const mime = (item.fileInstance as { type?: string } | undefined)?.type;
    if (isImageFile(item.name, mime)) {
      content.push({ type: 'image_url', image_url: { url: item.url ?? '' } });
    } else {
      content.push({ type: 'file_url', file_url: { url: item.url ?? '', name: item.name ?? '', size: item.size, type: mime } });
    }
  }
  return content;
}

export function makeUserMessage(content: string | ChatContent[], id: string, createAt?: number): ChatMessage {
  return { id, role: 'user', content, createAt };
}

export function makeDividerMessage(id: string, createAt?: number): ChatMessage {
  return { id, role: 'divider', createAt };
}

/** 清空上下文：末尾追加分隔线；末尾已经是分隔线时返回 null（不重复追加）。 */
export function appendDivider(chats: ChatMessage[], id: string, createAt?: number): ChatMessage[] | null {
  if (chats[chats.length - 1]?.role === 'divider') return null;
  return [...chats, makeDividerMessage(id, createAt)];
}

export function deleteMessageById(chats: ChatMessage[], id: string): ChatMessage[] {
  return chats.filter((m) => m.id !== id);
}

/** 点赞：切换 like，同时清掉 dislike（对齐 Semi likeMessage）。 */
export function toggleLike(chats: ChatMessage[], id: string): ChatMessage[] {
  return chats.map((m) => (m.id === id ? { ...m, like: !m.like, dislike: false } : m));
}

/** 点踩：切换 dislike，同时清掉 like（对齐 Semi dislikeMessage）。 */
export function toggleDislike(chats: ChatMessage[], id: string): ChatMessage[] {
  return chats.map((m) => (m.id === id ? { ...m, like: false, dislike: !m.dislike } : m));
}

/** 重新生成：最后一条换成新 id、内容清空、状态 loading（对齐 Semi resetMessage）。 */
export function resetLastMessage(chats: ChatMessage[], id: string, createAt?: number): ChatMessage[] {
  const last = chats[chats.length - 1];
  if (!last) return chats;
  return [...chats.slice(0, -1), { ...last, status: 'loading', content: '', id, createAt }];
}

/** enableUpload 归一化为点击/拖拽/粘贴三个开关；缺省全部开启（对齐 Semi getUploadProps）。 */
export function getUploadFlags(enableUpload?: boolean | EnableUploadProps): Required<EnableUploadProps> {
  if (typeof enableUpload === 'boolean') {
    return { dragUpload: enableUpload, clickUpload: enableUpload, pasteUpload: enableUpload };
  }
  if (enableUpload && typeof enableUpload === 'object') {
    const { dragUpload = true, clickUpload = true, pasteUpload = true } = enableUpload;
    return { dragUpload, clickUpload, pasteUpload };
  }
  return { dragUpload: true, clickUpload: true, pasteUpload: true };
}

/**
 * 发送按钮是否禁用（对齐 Semi getDisableSend）：显式传了 canSend 时只看它；
 * 否则在生成中、无文本且无附件、或有附件未上传成功时禁用。
 */
export function isSendDisabled(args: { content: string; attachments: ChatAttachment[]; disableSend?: boolean; canSend?: boolean }): boolean {
  const { content, attachments, disableSend, canSend } = args;
  if (typeof canSend === 'boolean') return !canSend;
  if (disableSend) return true;
  if (content.length === 0 && attachments.length === 0) return true;
  return attachments.some((item) => item.status !== 'success');
}

/** 一次 Enter 是否触发发送：'enter' 模式下 Shift+Enter 换行；'shift+enter' 模式下纯 Enter 换行。 */
export function shouldSendOnEnter(hotKey: SendHotKey, shiftKey: boolean): boolean {
  if (hotKey === 'enter') return !shiftKey;
  return shiftKey;
}

/** 最后一条是否仍在生成中（loading / incomplete）。 */
export function isGenerating(message: ChatMessage | undefined): boolean {
  return !!message && (message.status === 'loading' || message.status === 'incomplete');
}

/**
 * chats 更新后是否需要自动滚到底（对齐 Semi componentDidUpdate）：
 * 追加了新的末条消息，或末条仍在生成 / 末条状态发生变化。
 */
export function shouldAutoScroll(prev: ChatMessage[], next: ChatMessage[]): boolean {
  if (prev === next) return false;
  const prevLast = prev[prev.length - 1];
  const nextLast = next[next.length - 1];
  if (next.length > prev.length) return prev.length === 0 || nextLast?.id !== prevLast?.id;
  if (next.length === prev.length && nextLast) {
    return nextLast.status !== 'complete' || nextLast.status !== prevLast?.status;
  }
  return false;
}

/** 是否显示"回到底部"：离底部超过 gap。 */
export function shouldShowBackBottom(scrollHeight: number, scrollTop: number, clientHeight: number, gap = SHOW_SCROLL_GAP): boolean {
  return scrollHeight - scrollTop - clientHeight > gap;
}

/** 复制用的纯文本：字符串直接返回，多模态数组拼接其中的 text。 */
export function messageText(content: ChatMessage['content']): string {
  if (typeof content === 'string') return content;
  if (Array.isArray(content)) return content.map((item) => item.text ?? '').join('');
  return '';
}

/** 与上一条同一角色连续发言时，隐藏头像占位与标题（对齐 Semi continueSend）。 */
export function isContinueSend(prev: ChatMessage | undefined, current: ChatMessage): boolean {
  return !!prev && prev.role === current.role;
}

export interface MessageActionFlags {
  copy: boolean;
  feedback: boolean;
  reset: boolean;
  /** 生成结束（非 loading/incomplete）；未结束时整个操作区隐藏。 */
  finished: boolean;
  /** 最后一条助手消息生成结束后操作区常驻显示，其余悬停才显示。 */
  alwaysShow: boolean;
}

/** 操作区各按钮是否显示（对齐 Semi ChatBoxAction.render）。删除按钮始终显示。 */
export function getActionFlags(message: ChatMessage, isLast: boolean): MessageActionFlags {
  const status = message.status ?? 'complete';
  const complete = status === 'complete';
  const finished = status !== 'loading' && status !== 'incomplete';
  const reset = isLast && message.role === 'assistant';
  return {
    copy: complete,
    feedback: message.role !== 'user' && complete,
    reset,
    finished,
    alwaysShow: reset && finished,
  };
}

export type ChatMode = 'bubble' | 'noBubble' | 'userBubble';

/** 内容区 class（对齐 Semi ChatBoxContent wrapCls）。 */
export function contentClassNames(mode: ChatMode, role: ChatRole, status: ChatMessageStatus | undefined, prefix: string): string[] {
  const isUser = role === 'user';
  const bubble = mode === 'bubble';
  const userBubble = mode === 'userBubble' && isUser;
  const classes = [`${prefix}-content`];
  if (bubble || userBubble) classes.push(`${prefix}-content-${mode}`);
  if ((bubble && isUser) || userBubble) classes.push(`${prefix}-content-user`);
  if (status === 'error' && (bubble || userBubble)) classes.push(`${prefix}-content-error`);
  return classes;
}
