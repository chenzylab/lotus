import { track, effect, untrack } from 'ripple';
import {
    ChatFoundation,
    getUploadFlags,
    isGenerating,
    isSendDisabled,
    shouldAutoScroll,
    shouldShowBackBottom,
    messageText,
    type ChatState,
    type ChatMessage,
    type ChatContent,
    type ChatAttachment,
    type ChatMode,
    type SendHotKey,
    type EnableUploadProps,
} from '@lotus/foundation/show/chat';
import { animateValue } from '@lotus/foundation/base/animate-value';
import { IconChevronDown, IconDisc } from '@lotus/icons';
import { Button } from '../../basic/button/index.tsrx';
import { Divider } from '../../basic/divider/index.tsrx';
import { Toast } from '../../feedback/toast/index.tsrx';
import type { UploadProps, UploadApi } from '../../input/upload/index.tsrx';
import type { TooltipProps } from '../tooltip/index.tsrx';
import type { MarkdownRenderProps, MarkdownComponents } from '../markdown-render/index.tsrx';
import { ChatBox, type ChatBoxItem, type ChatRoleConfig, type ChatRoleMeta, type ChatBoxRenderConfig } from './chat-box.tsrx';
import type { RenderActionProps } from './chat-box-action.tsrx';
import { Hint, type RenderHintBox } from './hint.tsrx';
import { InputBox, type RenderInputAreaProps } from './input-box.tsrx';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type {
    ChatMessage,
    ChatContent,
    ChatAttachment,
    ChatRoleConfig,
    ChatRoleMeta,
    ChatBoxRenderConfig,
    RenderActionProps,
    RenderInputAreaProps,
    RenderHintBox,
    SendHotKey,
    EnableUploadProps,
};

/** 命令式 API（对齐 Semi Chat 的 ref 方法），通过 `getChatApi` 拿到。 */
export interface ChatApi {
    /** 重新生成最后一条消息。 */
    resetMessage: () => void;
    /** 清空上下文（追加分隔线）。 */
    clearContext: () => void;
    scrollToBottom: (animation?: boolean) => void;
    /** 以用户身份发送一条消息。 */
    sendMessage: (content: string, attachment?: ChatAttachment[]) => void;
}

export interface ChatProps {
    /** 消息数组，传入即受控（对齐 Semi）；需要持续响应外部更新时传 `track()` 容器。 */
    chats?: MaybeTracked<ChatMessage[]>;
    /** 非受控初始消息（lotus 扩展）。 */
    defaultChats?: ChatMessage[];
    roleConfig?: ChatRoleConfig;
    align?: 'leftRight' | 'leftAlign';
    mode?: ChatMode;
    /** 是否转义用户消息里的 HTML 标签，避免被 Markdown 渲染吞掉。 */
    escapeHtml?: boolean;
    chatBoxRenderConfig?: ChatBoxRenderConfig;
    customMarkDownComponents?: MarkdownComponents;
    markdownRenderProps?: Omit<MarkdownRenderProps, 'raw'>;
    renderDivider?: (message: ChatMessage) => any;
    hints?: MaybeTracked<string[]>;
    renderHintBox?: RenderHintBox;
    hintStyle?: Record<string, any>;
    hintCls?: string;
    placeholder?: string;
    sendHotKey?: SendHotKey;
    /** 显式控制能否发送；不传时按"有内容且附件都已上传成功、且不在生成中"判断。 */
    canSend?: MaybeTracked<boolean | undefined>;
    /** 最后一条生成中时显示"停止"按钮，并禁止发送。 */
    showStopGenerate?: boolean;
    showClearContext?: boolean;
    enableUpload?: boolean | EnableUploadProps;
    uploadProps?: Partial<UploadProps>;
    uploadTipProps?: Partial<TooltipProps>;
    renderInputArea?: (props: RenderInputAreaProps) => any;
    inputBoxStyle?: Record<string, any>;
    inputBoxCls?: string;
    topSlot?: any;
    bottomSlot?: any;
    onChatsChange?: (chats: ChatMessage[]) => void;
    onMessageSend?: (content: string, attachment: ChatAttachment[]) => void;
    onInputChange?: (props: { value: string; attachment: ChatAttachment[] }) => void;
    onMessageCopy?: (message: ChatMessage) => void;
    onMessageGoodFeedback?: (message: ChatMessage) => void;
    onMessageBadFeedback?: (message: ChatMessage) => void;
    onMessageReset?: (message: ChatMessage) => void;
    onMessageDelete?: (message: ChatMessage) => void;
    onHintClick?: (hint: string) => void;
    onClear?: () => void;
    onStopGenerator?: (event: MouseEvent) => void;
    getChatApi?: (api: ChatApi) => void;
    style?: Record<string, any>;
    class?: string;
}

const SCROLL_ANIMATION_TIME = 300;

function CustomDivider({ render, message }: { render: (message: ChatMessage) => any; message: MaybeTracked<ChatMessage> }) @{
    const node = track<any>(() => render(resolveProp(message)));
    <>{node.value}</>
}

export function Chat({
    chats: chatsProp,
    defaultChats = [],
    roleConfig,
    align = 'leftRight',
    mode = 'bubble',
    escapeHtml = true,
    chatBoxRenderConfig,
    customMarkDownComponents,
    markdownRenderProps,
    renderDivider,
    hints: hintsProp,
    renderHintBox,
    hintStyle,
    hintCls,
    placeholder,
    sendHotKey = 'enter',
    canSend: canSendProp,
    showStopGenerate = false,
    showClearContext = false,
    enableUpload,
    uploadProps,
    uploadTipProps,
    renderInputArea,
    inputBoxStyle,
    inputBoxCls,
    topSlot,
    bottomSlot,
    onChatsChange,
    onMessageSend,
    onInputChange,
    onMessageCopy,
    onMessageGoodFeedback,
    onMessageBadFeedback,
    onMessageReset,
    onMessageDelete,
    onHintClick,
    onClear,
    onStopGenerator,
    getChatApi,
    style,
    class: className,
}: ChatProps) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    const isControlled = chatsProp !== undefined;
    const hints = track(() => resolveProp(hintsProp) ?? []);
    const canSend = track(() => resolveProp(canSendProp));
    const uploadFlags = getUploadFlags(enableUpload);

    const state = track<ChatState>({
        chats: untrack(() => resolveProp(chatsProp)) ?? defaultChats,
        inputValue: '',
        attachments: [],
    });
    const foundation = new ChatFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<ChatState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });

    effect(() => {
        if (!isControlled) return;
        const next = resolveProp(chatsProp) ?? [];
        if (next === untrack(() => state.value.chats)) return;
        untrack(() => foundation.syncChats(next));
    });

    const chats = track(() => state.value.chats);
    const items = track<ChatBoxItem[]>(() => chats.value.map((message, i) => ({ message, prev: chats.value[i - 1], isLast: i === chats.value.length - 1 })));
    const generating = track(() => isGenerating(chats.value[chats.value.length - 1]));
    const showStop = track(() => showStopGenerate && generating.value);
    const sendDisabled = track(() => isSendDisabled({
        content: state.value.inputValue,
        attachments: state.value.attachments,
        disableSend: showStopGenerate && generating.value,
        canSend: canSend.value,
    }));

    // ===================== 滚动：自动到底 / 滚轮后停止 / 回到底部 =====================
    let containerEl: HTMLElement | null = null;
    const wheelScroll = track<boolean>(false);
    const backBottomVisible = track<boolean>(false);
    let stopAnimation: (() => void) | null = null;

    function scrollToBottomImmediately() {
        if (containerEl) containerEl.scrollTop = containerEl.scrollHeight;
    }
    function scrollToBottomWithAnimation() {
        const el = containerEl;
        if (!el) return;
        if (stopAnimation) stopAnimation();
        const handle = animateValue({
            from: el.scrollTop,
            to: el.scrollHeight,
            duration: SCROLL_ANIMATION_TIME,
            easing: 'easeInOutCubic',
            onFrame: (value) => { el.scrollTop = value; },
        });
        stopAnimation = typeof handle === 'function' ? handle : null;
    }
    let scrollTimer: ReturnType<typeof setTimeout> | undefined;
    function syncBackBottom() {
        // 对齐 Semi 的 100ms 防抖
        if (scrollTimer) clearTimeout(scrollTimer);
        scrollTimer = setTimeout(() => {
            const el = containerEl;
            if (!el) return;
            const visible = shouldShowBackBottom(el.scrollHeight, el.scrollTop, el.clientHeight);
            if (visible !== untrack(() => backBottomVisible.value)) backBottomVisible.value = visible;
        }, 100);
    }
    function handleWheel() {
        // 用户主动滚动后停止自动滚到底，并显示滚动条（对齐 Semi wheelScroll）
        if (!untrack(() => wheelScroll.value)) wheelScroll.value = true;
    }

    let prevChats = untrack(() => chats.value);
    let prevHintCount = untrack(() => hints.value.length);
    effect(() => {
        const next = chats.value;
        const hintCount = hints.value.length;
        let should = shouldAutoScroll(prevChats, next);
        if (hintCount > prevHintCount) should = true;
        prevChats = next;
        prevHintCount = hintCount;
        if (should && !untrack(() => wheelScroll.value)) {
            // 等本轮渲染把新内容写进 DOM 后再滚
            requestAnimationFrame(scrollToBottomImmediately);
        }
    });
    effect(() => () => {
        if (stopAnimation) stopAnimation();
        if (scrollTimer) clearTimeout(scrollTimer);
    });

    function containerRef(node: HTMLElement | null) {
        containerEl = node;
        if (!node) return;
        scrollToBottomImmediately();
        if (typeof ResizeObserver === 'undefined') return;
        const observer = new ResizeObserver(syncBackBottom);
        observer.observe(node);
        return () => observer.disconnect();
    }

    // ===================== 消息操作 =====================
    function emit(next: ChatMessage[] | null) {
        if (next && onChatsChange) onChatsChange(next);
    }
    function send() {
        const result = foundation.send(canSend.value, showStopGenerate && untrack(() => generating.value), isControlled);
        if (!result) return;
        wheelScroll.value = false;
        emit(result.chats);
        if (onMessageSend) onMessageSend(result.content, result.attachments);
    }
    function clearContext() {
        emit(foundation.clearContext(isControlled));
        if (onClear) onClear();
    }
    function resetMessage(message?: ChatMessage) {
        emit(foundation.resetMessage(isControlled));
        if (onMessageReset && message) onMessageReset(message);
    }
    const handlers = {
        onCopy(message: ChatMessage) {
            if (onMessageCopy) onMessageCopy(message);
            void navigator.clipboard?.writeText(messageText(message.content));
            Toast.success({ content: untrack(() => locale.value.Chat.copySuccess) });
        },
        onLike(message: ChatMessage) {
            if (onMessageGoodFeedback) onMessageGoodFeedback(message);
            emit(foundation.likeMessage(message.id, isControlled));
        },
        onDislike(message: ChatMessage) {
            if (onMessageBadFeedback) onMessageBadFeedback(message);
            emit(foundation.dislikeMessage(message.id, isControlled));
        },
        onReset: (message: ChatMessage) => resetMessage(message),
        onDelete(message: ChatMessage) {
            if (onMessageDelete) onMessageDelete(message);
            emit(foundation.deleteMessage(message.id, isControlled));
        },
    };
    function handleHintClick(hint: string) {
        emit(foundation.hintClick(hint, isControlled));
        if (onHintClick) onHintClick(hint);
    }
    function handleStop(event: MouseEvent) {
        if (onStopGenerator) onStopGenerator(event);
    }

    // ===================== 输入与附件 =====================
    function notifyInput() {
        const { inputValue, attachments } = untrack(() => state.value);
        if (onInputChange) onInputChange({ value: inputValue, attachment: attachments });
    }
    function handleInputChange(value: string) {
        foundation.setInputValue(value);
        notifyInput();
    }
    function handleAttachmentsChange(list: ChatAttachment[]) {
        foundation.setAttachments(list);
        notifyInput();
    }
    function handleRemoveAttachment(item: ChatAttachment) {
        foundation.removeAttachment(item.uid);
        notifyInput();
    }
    let uploadApi: UploadApi | null = null;
    function manualUpload(files: File[]) {
        if (uploadApi && files.length > 0) uploadApi.insert(files);
    }

    // ===================== 拖拽上传 =====================
    const dropAreaVisible = track<boolean>(false);
    // 拖拽源在组件内部（如拖动消息里的图片）时不显示投放区（对齐 Semi dragStatus）
    let innerDragging = false;
    function handleDragOver(event: DragEvent) {
        if (innerDragging) return;
        if (!event.dataTransfer?.types.includes('Files')) return;
        if (!untrack(() => dropAreaVisible.value)) dropAreaVisible.value = true;
    }
    function handleDropAreaDragOver(event: DragEvent) {
        event.preventDefault();
    }
    function handleDrop(event: DragEvent) {
        event.preventDefault();
        event.stopPropagation();
        dropAreaVisible.value = false;
        manualUpload(Array.from(event.dataTransfer?.files ?? []));
    }
    function handleDragLeave(event: DragEvent) {
        event.preventDefault();
        const area = event.currentTarget as HTMLElement;
        if (event.relatedTarget && area.contains(event.relatedTarget as Node)) return;
        setTimeout(() => { dropAreaVisible.value = false; });
    }

    if (getChatApi) {
        getChatApi({
            resetMessage: () => resetMessage(untrack(() => chats.value[chats.value.length - 1])),
            clearContext,
            scrollToBottom: (animation?: boolean) => { if (animation) scrollToBottomWithAnimation(); else scrollToBottomImmediately(); },
            sendMessage: (content: string, attachment: ChatAttachment[] = []) => {
                const result = foundation.sendContent(content, attachment, isControlled);
                wheelScroll.value = false;
                emit(result.chats);
                if (onMessageSend) onMessageSend(content, attachment);
            },
        });
    }

    const contentProps = { mode, escapeHtml, customMarkDownComponents, markdownRenderProps };

    <>
        <div
            class={['lotus-chat', className ?? ''].filter(Boolean).join(' ')}
            style={style}
            onDragOver={uploadFlags.dragUpload ? handleDragOver : undefined}
            onDragStart={uploadFlags.dragUpload ? () => { innerDragging = true; } : undefined}
            onDragEnd={uploadFlags.dragUpload ? () => { innerDragging = false; } : undefined}
        >
            @if (uploadFlags.dragUpload && dropAreaVisible.value) {
                <div class="lotus-chat-dropArea" onDragOver={handleDropAreaDragOver} onDrop={handleDrop} onDragLeave={handleDragLeave}>
                    <span class="lotus-chat-dropArea-text">{locale.value.Chat.dropAreaText}</span>
                </div>
            }
            <div class="lotus-chat-inner">
                <>{topSlot}</>
                <div class="lotus-chat-content">
                    <div
                        class={['lotus-chat-container', wheelScroll.value ? '' : 'lotus-chat-container-scroll-hidden'].filter(Boolean).join(' ')}
                        role="log"
                        aria-label={locale.value.Chat.messageList}
                        ref={containerRef}
                        onScroll={syncBackBottom}
                        onWheel={handleWheel}
                    >
                        @for (const item of items.value; key item.message.id) {
                            @if (item.message.role === 'divider') {
                                @if (renderDivider) {
                                    <CustomDivider render={renderDivider} message={track(() => item.message)} />
                                } @else {
                                    <Divider class="lotus-chat-divider">{locale.value.Chat.clearContext}</Divider>
                                }
                            } @else {
                                <ChatBox
                                    item={track(() => item)}
                                    align={align}
                                    roleConfig={roleConfig}
                                    renderConfig={chatBoxRenderConfig}
                                    handlers={handlers}
                                    contentProps={contentProps}
                                />
                            }
                        }
                        @if (hints.value.length > 0) {
                            <Hint hints={hints} onHintClick={handleHintClick} renderHintBox={renderHintBox} class={hintCls} style={hintStyle} />
                        }
                    </div>
                </div>
                @if (showStop.value) {
                    <span class="lotus-chat-action">
                        <Button class="lotus-chat-action-content lotus-chat-action-stop" type="tertiary" icon={<IconDisc />} onClick={handleStop}>
                            {locale.value.Chat.stop}
                        </Button>
                    </span>
                } @else if (backBottomVisible.value) {
                    <span class="lotus-chat-action">
                        <Button
                            class="lotus-chat-action-content lotus-chat-action-backBottom"
                            type="tertiary"
                            icon={<IconChevronDown />}
                            aria-label={locale.value.Chat.backBottom}
                            onClick={scrollToBottomWithAnimation}
                        />
                    </span>
                }
                <InputBox
                    inputValue={track(() => state.value.inputValue)}
                    attachments={track(() => state.value.attachments)}
                    sendDisabled={sendDisabled}
                    placeholder={placeholder}
                    sendHotKey={sendHotKey}
                    showClearContext={showClearContext}
                    clickUpload={uploadFlags.clickUpload}
                    pasteUpload={uploadFlags.pasteUpload}
                    uploadProps={uploadProps}
                    uploadTipProps={uploadTipProps}
                    renderInputArea={renderInputArea}
                    onInputChange={handleInputChange}
                    onAttachmentsChange={handleAttachmentsChange}
                    onRemoveAttachment={handleRemoveAttachment}
                    onSend={send}
                    onClear={clearContext}
                    onPasteFiles={manualUpload}
                    getUploadApi={(api: UploadApi) => { uploadApi = api; }}
                    class={inputBoxCls}
                    style={inputBoxStyle}
                />
                <>{bottomSlot}</>
            </div>
        </div>

        <style>
            .lotus-chat {
                position: relative;
                display: flex;
                flex-direction: column;
                height: 100%;
                max-width: 800px;
                padding: 12px 0;
                box-sizing: border-box;
                overflow: hidden;
            }

            .lotus-chat-inner {
                display: flex;
                flex-direction: column;
                height: 100%;
                min-height: 0;
            }

            .lotus-chat-dropArea {
                position: absolute;
                inset: 0;
                z-index: 10;
                display: flex;
                align-items: center;
                justify-content: center;
                background: var(--lotus-color-fill-1);
                backdrop-filter: blur(2px);
                border: 5px dotted var(--lotus-color-border);
                border-radius: 16px;
            }

            .lotus-chat-dropArea-text {
                font-size: 48px;
                color: var(--lotus-color-text-1);
                pointer-events: none;
            }

            .lotus-chat-content {
                position: relative;
                flex: 1 1;
                min-height: 0;
                overflow: hidden;
            }

            .lotus-chat-container {
                height: 100%;
                box-sizing: border-box;
                padding: 0 16px;
                overflow: auto;
            }

            .lotus-chat-container-scroll-hidden {
                scrollbar-width: none;
            }

            .lotus-chat-container-scroll-hidden::-webkit-scrollbar {
                display: none;
            }

            .lotus-chat-action {
                position: relative;
                z-index: 1;
            }

            .lotus-chat-action :global(.lotus-chat-action-content) {
                position: absolute;
                bottom: 0;
                left: 50%;
                transform: translateX(-50%);
                display: flex;
                align-items: center;
                justify-content: center;
                background: var(--lotus-color-bg-0);
                border: 1px solid var(--lotus-color-border);
            }

            .lotus-chat-action :global(.lotus-chat-action-content:hover:not(:disabled)) {
                background: var(--lotus-color-tertiary-light-hover);
            }

            .lotus-chat-action :global(.lotus-chat-action-backBottom) {
                width: 42px;
                height: 42px;
                border-radius: 50%;
            }

            .lotus-chat-action :global(.lotus-chat-action-stop) {
                height: 42px;
                border-radius: 21px;
                user-select: none;
            }

            /* 图标尺寸：Semi large = 20px，extra-large = 24px */
            .lotus-chat-action :global(.lotus-chat-action-content .lotus-button-icon),
            .lotus-chat :global(.lotus-chat-inputBox-uploadButton .lotus-button-icon),
            .lotus-chat :global(.lotus-chat-attachment-file-icon) {
                font-size: 24px;
            }

            .lotus-chat :global(.lotus-chat-inputBox-sendButton .lotus-button-icon),
            .lotus-chat :global(.lotus-chat-attachment-clear) {
                font-size: 20px;
            }

            .lotus-chat :global(.lotus-chat-divider) {
                margin: 12px 0;
                color: var(--lotus-color-text-2);
                font-size: var(--lotus-font-size-small);
            }

            /* ---------- 单条消息 ---------- */
            .lotus-chat :global(.lotus-chat-chatBox) {
                display: flex;
                flex-direction: row;
                column-gap: 12px;
                margin: 8px 0;
            }

            .lotus-chat :global(.lotus-chat-chatBox-right) {
                flex-direction: row-reverse;
            }

            .lotus-chat :global(.lotus-chat-chatBox-right .lotus-chat-chatBox-wrap) {
                align-items: flex-end;
            }

            .lotus-chat :global(.lotus-chat-chatBox-avatar) {
                flex-shrink: 0;
                width: 24px;
                height: 24px;
            }

            .lotus-chat :global(.lotus-chat-chatBox-avatar-hidden) {
                visibility: hidden;
            }

            .lotus-chat :global(.lotus-chat-chatBox-wrap) {
                position: relative;
                display: flex;
                flex-direction: column;
                align-items: flex-start;
                row-gap: 8px;
                min-width: 0;
                max-width: calc(100% - 36px);
            }

            .lotus-chat :global(.lotus-chat-chatBox-title) {
                line-height: 20px;
                font-size: var(--lotus-font-size-header-6);
                color: var(--lotus-color-text-0);
                text-overflow: ellipsis;
            }

            /*
             * 操作区：悬停或键盘聚焦时显示，最后一条助手消息常驻。
             * 与 Semi 的差异：Semi 平时用 visibility:hidden，按钮无法获得焦点，键盘用户用不了；
             * 这里平时用 opacity:0，按钮仍可 Tab 聚焦，聚焦时整行显示。生成中仍彻底隐藏。
             */
            .lotus-chat :global(.lotus-chat-chatBox-action) {
                position: relative;
                display: flex;
                align-items: center;
                column-gap: 10px;
                margin: 0 10px;
                opacity: 0;
            }

            .lotus-chat :global(.lotus-chat-chatBox:hover .lotus-chat-chatBox-action),
            .lotus-chat :global(.lotus-chat-chatBox-action:focus-within),
            .lotus-chat :global(.lotus-chat-chatBox-action-show) {
                opacity: 1;
            }

            .lotus-chat :global(.lotus-chat-chatBox-action.lotus-chat-chatBox-action-hidden) {
                visibility: hidden;
            }

            .lotus-chat :global(.lotus-chat-chatBox-action-btn.lotus-button) {
                width: fit-content;
                height: fit-content;
                padding: 0;
                background: transparent;
                color: var(--lotus-color-text-2);
            }

            .lotus-chat :global(.lotus-chat-chatBox-action-btn.lotus-button:hover) {
                background: transparent;
                color: var(--lotus-color-text-0);
            }

            .lotus-chat :global(.lotus-chat-chatBox-action-icon-flip) {
                transform: scaleY(-1);
            }

            .lotus-chat :global(.lotus-chat-chatBox-action-delete-wrap) {
                display: inline-flex;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-bubble),
            .lotus-chat :global(.lotus-chat-chatBox-content-userBubble) {
                max-width: 100%;
                box-sizing: border-box;
                padding: 8px 12px;
                border-radius: var(--lotus-border-radius-large);
                background-color: var(--lotus-color-fill-0);
            }

            .lotus-chat :global(.lotus-chat-chatBox-content) {
                max-width: 100%;
                color: var(--lotus-color-text-0);
            }

            .lotus-chat :global(.lotus-chat-chatBox-content .lotus-typography) {
                color: var(--lotus-color-text-0);
            }

            /* 气泡内 Markdown 首尾元素不留外边距 */
            .lotus-chat :global(.lotus-chat-chatBox-content .lotus-markdown-render > :first-child) {
                margin-top: 0;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content .lotus-markdown-render > :last-child) {
                margin-bottom: 0;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content code) {
                white-space: pre-wrap;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-user) {
                background: var(--lotus-color-primary);
                color: #ffffff;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-user .lotus-typography),
            .lotus-chat :global(.lotus-chat-chatBox-content-user .lotus-typography code),
            .lotus-chat :global(.lotus-chat-chatBox-content-user .lotus-markdown-render ul),
            .lotus-chat :global(.lotus-chat-chatBox-content-user .lotus-markdown-render li),
            .lotus-chat :global(.lotus-chat-chatBox-content-user .lotus-typography a) {
                color: #ffffff;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-error) {
                background: var(--lotus-color-danger-hover);
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-error .lotus-typography) {
                color: #ffffff;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content .lotus-chat-attachment-file),
            .lotus-chat :global(.lotus-chat-chatBox-content .lotus-chat-attachment-img) {
                margin: 4px 4px 4px 0;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content .lotus-chat-attachment-file) {
                background: var(--lotus-color-fill-2);
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-user .lotus-chat-attachment-file) {
                background: var(--lotus-color-bg-0);
            }

            /* 加载中三个圆点 */
            .lotus-chat :global(.lotus-chat-chatBox-content-loading) {
                display: flex;
                align-items: baseline;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-loading-item),
            .lotus-chat :global(.lotus-chat-chatBox-content-loading-item::before),
            .lotus-chat :global(.lotus-chat-chatBox-content-loading-item::after) {
                width: 8px;
                height: 8px;
                border-radius: 50%;
                background-color: var(--lotus-color-text-0);
                animation: lotus-chat-loading-flashing 0.8s infinite alternate ease;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-loading-item) {
                position: relative;
                margin: 6px 18px;
                animation-delay: -0.2s;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-loading-item::before),
            .lotus-chat :global(.lotus-chat-chatBox-content-loading-item::after) {
                content: '';
                position: absolute;
                top: 0;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-loading-item::before) {
                left: -15px;
                animation-delay: -0.4s;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-loading-item::after) {
                left: 15px;
                animation-delay: 0s;
            }

            @keyframes lotus-chat-loading-flashing {
                0% { opacity: 1; }
                50% { opacity: 0.1; }
                to { opacity: 1; }
            }

            @media (prefers-reduced-motion: reduce) {
                .lotus-chat :global(.lotus-chat-chatBox-content-loading-item),
                .lotus-chat :global(.lotus-chat-chatBox-content-loading-item::before),
                .lotus-chat :global(.lotus-chat-chatBox-content-loading-item::after) {
                    animation: none;
                }
            }

            /* 代码块：顶栏 + 代码 */
            .lotus-chat :global(.lotus-chat-chatBox-content-code) {
                overflow: hidden;
                border-radius: var(--lotus-border-radius-large);
            }

            /* 代码块整体暗色（对齐 Semi semi-always-dark）：就地换成暗色主题的变量值，内部 CodeHighlight 配色随之切换 */
            .lotus-chat :global(.lotus-chat-chatBox-content-code) {
                --lotus-color-text-0: #f9f9f9;
                --lotus-color-text-1: rgba(249, 249, 249, 0.8);
                --lotus-color-text-2: rgba(249, 249, 249, 0.6);
                --lotus-color-text-3: rgba(249, 249, 249, 0.35);
                --lotus-color-fill-0: rgba(255, 255, 255, 0.12);
                --lotus-color-fill-1: rgba(255, 255, 255, 0.16);
                --lotus-color-bg-0: #16161a;
                color: var(--lotus-color-text-0);
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-code .lotus-code-highlight pre) {
                background: var(--lotus-color-bg-0);
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-code .lotus-code-highlight pre) {
                margin: 0;
                white-space: pre-wrap;
                word-break: break-all;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-code-topSlot) {
                display: flex;
                align-items: center;
                justify-content: space-between;
                padding: 5px 8px;
                background-color: var(--lotus-palette-tertiary-8);
                color: #ffffff;
                font-size: 12px;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-code-topSlot-copy) {
                display: flex;
                justify-content: flex-end;
                min-width: 150px;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-code-topSlot-copy-wrapper) {
                display: flex;
                align-items: center;
                column-gap: 5px;
                padding: 5px;
                border: none;
                border-radius: var(--lotus-border-radius-large);
                background: transparent;
                color: #ffffff;
                font: inherit;
                line-height: 16px;
                cursor: pointer;
            }

            .lotus-chat :global(.lotus-chat-chatBox-content-code-topSlot-toCopy:hover) {
                background: var(--lotus-palette-tertiary-7);
            }

            /* ---------- 附件 ---------- */
            .lotus-chat :global(.lotus-chat-attachment) {
                display: flex;
                flex-wrap: wrap;
                column-gap: 10px;
                row-gap: 5px;
                margin: 0 12px;
            }

            .lotus-chat :global(.lotus-chat-attachment-item) {
                position: relative;
            }

            .lotus-chat :global(.lotus-chat-attachment-img) {
                vertical-align: top;
                border-radius: var(--lotus-border-radius-medium);
                overflow: hidden;
            }

            .lotus-chat :global(.lotus-chat-attachment-img img) {
                object-fit: cover;
            }

            .lotus-chat :global(.lotus-chat-attachment-clear) {
                position: absolute;
                top: -8px;
                right: -8px;
                display: inline-flex;
                padding: 0;
                border: none;
                background: transparent;
                color: var(--lotus-color-text-2);
                cursor: pointer;
            }

            .lotus-chat :global(.lotus-chat-attachment-process),
            .lotus-chat :global(.lotus-chat-attachment-fail) {
                position: absolute;
                top: 50%;
                left: 50%;
                transform: translate(-50%, -50%);
            }

            .lotus-chat :global(.lotus-chat-attachment-fail) {
                display: inline-flex;
                color: var(--lotus-color-danger);
            }

            .lotus-chat :global(.lotus-chat-attachment-file) {
                display: inline-flex;
                align-items: center;
                column-gap: 5px;
                height: 50px;
                box-sizing: border-box;
                padding: 5px;
                border-radius: var(--lotus-border-radius-medium);
                background: var(--lotus-color-fill-0);
                color: inherit;
                text-decoration: none;
            }

            .lotus-chat :global(.lotus-chat-attachment-file-icon) {
                color: var(--lotus-color-text-2);
            }

            .lotus-chat :global(.lotus-chat-attachment-file-info) {
                display: flex;
                flex-direction: column;
            }

            .lotus-chat :global(.lotus-chat-attachment-file-title) {
                max-width: 90px;
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
                font-size: var(--lotus-font-size-header-6);
                color: var(--lotus-color-text-0);
            }

            .lotus-chat :global(.lotus-chat-attachment-file-metadata) {
                font-size: var(--lotus-font-size-regular);
                color: var(--lotus-color-text-2);
            }

            .lotus-chat :global(.lotus-chat-attachment-file-type) {
                text-transform: uppercase;
            }

            /* ---------- 提示 ---------- */
            .lotus-chat :global(.lotus-chat-hints) {
                display: flex;
                flex-direction: column;
                row-gap: 10px;
                margin: 12px 0 12px 34px;
            }

            .lotus-chat :global(.lotus-chat-hint-item) {
                display: flex;
                align-items: center;
                column-gap: 20px;
                width: fit-content;
                padding: 8px 12px;
                border: 1px solid var(--lotus-color-border);
                border-radius: var(--lotus-border-radius-large);
                background: transparent;
                font: inherit;
                text-align: start;
                cursor: pointer;
            }

            .lotus-chat :global(.lotus-chat-hint-item:hover) {
                background-color: var(--lotus-color-fill-0);
            }

            .lotus-chat :global(.lotus-chat-hint-content) {
                font-size: var(--lotus-font-size-regular);
                color: var(--lotus-color-text-1);
            }

            .lotus-chat :global(.lotus-chat-hint-icon) {
                color: var(--lotus-color-text-2);
            }

            /* ---------- 输入区 ---------- */
            .lotus-chat :global(.lotus-chat-inputBox) {
                padding: 8px 16px;
            }

            .lotus-chat :global(.lotus-chat-inputBox-inner) {
                display: flex;
                align-items: flex-end;
                column-gap: 4px;
            }

            .lotus-chat :global(.lotus-chat-inputBox-container) {
                display: flex;
                flex-grow: 1;
                align-items: flex-end;
                padding: 11px;
                border: 1px solid var(--lotus-color-border);
                border-radius: 16px;
            }

            .lotus-chat :global(.lotus-chat-inputBox-inputArea) {
                display: flex;
                flex-direction: column;
                flex-grow: 1;
                min-width: 0;
            }

            .lotus-chat :global(.lotus-chat-inputBox-textarea) {
                flex-grow: 1;
            }

            .lotus-chat :global(.lotus-chat-inputBox-clearButton.lotus-button) {
                width: 48px;
                height: 48px;
                margin: 4px 0;
                border-radius: 50%;
                color: var(--lotus-color-text-2);
                font-size: 30px;
            }

            .lotus-chat :global(.lotus-chat-inputBox-uploadButton.lotus-button) {
                width: 32px;
                height: 32px;
                color: var(--lotus-color-text-0);
            }

            .lotus-chat :global(.lotus-chat-inputBox-sendButton.lotus-button) {
                width: 32px;
                height: 32px;
                flex-shrink: 0;
            }
        </style>
    </>
}
