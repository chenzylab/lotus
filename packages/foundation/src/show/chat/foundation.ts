import { Foundation, type Adapter } from '../../base/adapter.js';
import {
  makeUserMessage,
  appendDivider,
  deleteMessageById,
  toggleLike,
  toggleDislike,
  resetLastMessage,
  buildSendContent,
  isSendDisabled,
  nextMessageId,
  type ChatMessage,
  type ChatAttachment,
} from './chat-message.js';

export * from './chat-message.js';

export interface ChatState {
  chats: ChatMessage[];
  inputValue: string;
  attachments: ChatAttachment[];
}

/**
 * Chat 状态机：chats 传入即受控（对齐 Semi），不传时用 defaultChats 非受控（lotus 扩展）。
 * 每个操作都返回变更后的完整数组供 onChatsChange 使用，只在非受控时写回内部 state。
 * 具体数组变换都在 chat-message.ts 纯函数里。
 */
export class ChatFoundation extends Foundation<ChatState> {
  constructor(adapter: Adapter<ChatState>) {
    super(adapter);
  }

  private applyChats(next: ChatMessage[], isControlled: boolean): ChatMessage[] {
    if (!isControlled) this.setState({ chats: next });
    return next;
  }

  syncChats(chats: ChatMessage[]): void {
    this.setState({ chats });
  }

  setInputValue(value: string): void {
    this.setState({ inputValue: value });
  }

  setAttachments(attachments: ChatAttachment[]): void {
    this.setState({ attachments });
  }

  removeAttachment(uid: string): ChatAttachment[] {
    const next = this.getState().attachments.filter((item) => item.uid !== uid);
    this.setState({ attachments: next });
    return next;
  }

  canSend(canSend: boolean | undefined, disableSend: boolean): boolean {
    const { inputValue, attachments } = this.getState();
    return !isSendDisabled({ content: inputValue, attachments, disableSend, canSend });
  }

  /**
   * 发送输入框内容（对齐 Semi InputBox.onSend + Chat.onMessageSend）：清空输入与附件，
   * 追加用户消息。返回追加后的列表与本次发送的原始文本、附件；不可发送时返回 null。
   */
  send(
    canSend: boolean | undefined,
    disableSend: boolean,
    isControlled: boolean,
  ): { chats: ChatMessage[]; content: string; attachments: ChatAttachment[] } | null {
    if (!this.canSend(canSend, disableSend)) return null;
    const { inputValue, attachments } = this.getState();
    this.setState({ inputValue: '', attachments: [] });
    return { ...this.sendContent(inputValue, attachments, isControlled), content: inputValue, attachments };
  }

  /** 直接发送指定内容（命令式 sendMessage 也走这里），不校验输入框状态。 */
  sendContent(input: string, attachments: ChatAttachment[], isControlled: boolean): { chats: ChatMessage[] } {
    const message = makeUserMessage(buildSendContent(input, attachments), nextMessageId(), Date.now());
    return { chats: this.applyChats([...this.getState().chats, message], isControlled) };
  }

  /** 点击提示：作为一条用户消息发送（对齐 Semi onHintClick）。 */
  hintClick(hint: string, isControlled: boolean): ChatMessage[] {
    const message = makeUserMessage(hint, nextMessageId(), Date.now());
    return this.applyChats([...this.getState().chats, message], isControlled);
  }

  /** 清空上下文：末尾追加分隔线；末尾已是分隔线时返回 null。 */
  clearContext(isControlled: boolean): ChatMessage[] | null {
    const next = appendDivider(this.getState().chats, nextMessageId(), Date.now());
    return next ? this.applyChats(next, isControlled) : null;
  }

  deleteMessage(id: string, isControlled: boolean): ChatMessage[] {
    return this.applyChats(deleteMessageById(this.getState().chats, id), isControlled);
  }

  likeMessage(id: string, isControlled: boolean): ChatMessage[] {
    return this.applyChats(toggleLike(this.getState().chats, id), isControlled);
  }

  dislikeMessage(id: string, isControlled: boolean): ChatMessage[] {
    return this.applyChats(toggleDislike(this.getState().chats, id), isControlled);
  }

  resetMessage(isControlled: boolean): ChatMessage[] {
    return this.applyChats(resetLastMessage(this.getState().chats, nextMessageId(), Date.now()), isControlled);
  }
}
