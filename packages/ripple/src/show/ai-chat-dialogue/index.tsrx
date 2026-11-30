import { track, effect, untrack } from 'ripple';
import {
    AiChatDialogueFoundation,
    nextAiMessageId,
    isAnyMessageStreaming,
    type AiChatDialogueState,
    type AiChatMessage,
    type AiContentItem,
} from '@lotus/foundation/show/ai-chat-dialogue';
import type { AiDialogueContentRendererMap, AiAnnotationClickHandler } from './content-renderer.js';
import { DialogueBox, type DialogueRoleConfig } from './dialogue-box.tsrx';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { DialogueRoleConfig };
export { AiChatStep } from './step.tsrx';
export type { AiChatStepProps } from './step.tsrx';
export { AiChatAnnotation } from './annotation.tsrx';
export type { AiChatAnnotationProps } from './annotation.tsrx';
export type { AiDialogueContentRenderer, AiDialogueContentRendererMap, AiAnnotationClickHandler } from './content-renderer.js';
export { ReasoningBlock as AiChatReasoningBlock } from './reasoning-block.tsrx';
export type { ReasoningBlockProps as AiChatReasoningBlockProps } from './reasoning-block.tsrx';
export * from '@lotus/foundation/show/ai-chat-dialogue';

export interface AiChatDialogueApi {
    selectAll: () => void;
    deselectAll: () => void;
    scrollToBottom: () => void;
    scrollToTop: () => void;
}

export interface AiChatDialogueProps {
    /** 消息数组，传入即受控（对齐 Semi 完全受控模式）。 */
    chats?: MaybeTracked<AiChatMessage[]>;
    defaultChats?: AiChatMessage[];
    roleConfig?: DialogueRoleConfig;
    align?: 'leftRight' | 'leftAlign';
    mode?: 'bubble' | 'noBubble' | 'userBubble';
    hints?: string[];
    selecting?: MaybeTracked<boolean>;
    showReset?: boolean;
    showReference?: boolean;
    disabledFileItemClick?: boolean;
    messageEditRender?: (message: AiChatMessage) => any;
    renderHintBox?: (args: { content: string; index: number; onHintClick: () => void }) => any;
    onChatsChange?: (chats: AiChatMessage[]) => void;
    onHintClick?: (hint: string) => void;
    onSelect?: (selectedIds: string[]) => void;
    onMessageCopy?: (message: AiChatMessage) => void;
    onMessageDelete?: (message: AiChatMessage) => void;
    onMessageReset?: (message: AiChatMessage) => void;
    onMessageEdit?: (message: AiChatMessage, content: string) => void;
    onMessageGoodFeedback?: (message: AiChatMessage) => void;
    onMessageBadFeedback?: (message: AiChatMessage) => void;
    onReferenceClick?: (message: AiChatMessage) => void;
    onAnnotationClick?: AiAnnotationClickHandler;
    renderDialogueContentItem?: AiDialogueContentRendererMap;
    onFileClick?: (item: AiContentItem) => void;
    onImageClick?: (item: AiContentItem) => void;
    getAiChatDialogueApi?: (api: AiChatDialogueApi) => void;
    style?: Record<string, any>;
    class?: string;
    'aria-label'?: string;
}

/**
 * AiChatDialogue：AI 对话消息流展示（不含输入框——Semi 把输入框拆成独立的
 * AIChatInput 组件，两者配对但互相独立，本组件只负责渲染 `chats`）。
 * Foundation 是与 lotus 已有 Chat 组件不共享基类的独立轻量状态机（数据模型
 * 分叉太大：ContentItem[] 多块 vs 纯文本），streaming/reasoning 归约完全
 * 下沉到组件生命周期之外的纯函数（adapter-streaming.ts），供 SSE 事件处理器
 * 直接调用。命令式 API（selectAll/deselectAll/scrollToBottom/scrollToTop）
 * 通过 getAiChatDialogueApi 回调交出（对齐 Cropper 的 getCropperApi 既有模式，
 * Ripple 没有 ref 转发到自定义实例的机制）。
 */
export function AiChatDialogue({
    chats: chatsProp,
    defaultChats = [],
    roleConfig,
    align = 'leftRight',
    mode = 'bubble',
    hints = [],
    selecting: selectingProp,
    showReset = true,
    showReference = false,
    disabledFileItemClick = false,
    messageEditRender,
    renderHintBox,
    onChatsChange,
    onHintClick,
    onSelect,
    onMessageCopy,
    onMessageDelete,
    onMessageReset,
    onMessageEdit,
    onMessageGoodFeedback,
    onMessageBadFeedback,
    onReferenceClick,
    onAnnotationClick,
    renderDialogueContentItem,
    onFileClick,
    onImageClick,
    getAiChatDialogueApi,
    style,
    class: className,
    'aria-label': ariaLabel,
}: AiChatDialogueProps) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const isControlled = chatsProp !== undefined;

    const state = track<AiChatDialogueState>({
        chats: untrack(() => resolveProp(chatsProp)) ?? defaultChats,
        selecting: untrack(() => resolveProp(selectingProp)) ?? false,
        selectedIds: new Set<string>(),
    });

    const foundation = new AiChatDialogueFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<AiChatDialogueState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });

    effect(() => {
        if (!isControlled) return;
        const next = resolveProp(chatsProp) ?? [];
        if (next === untrack(() => state.value).chats) return;
        untrack(() => foundation.syncChats(next));
    });

    effect(() => {
        const next = resolveProp(selectingProp);
        if (next === undefined) return;
        untrack(() => foundation.setSelecting(next));
    });

    let listEl: HTMLElement | null = null;
    const showBackToBottom = track<boolean>(false);

    // 无障碍：流式生成期间（存在 status === 'in_progress' 的消息）暂时把
    // aria-live 降级为 'off'，不让屏幕阅读器逐 token 打断朗读——ARIA 规范
    // 与主流实践（ChatGPT/Claude 等 AI 对话界面）一致的做法是"生成过程中
    // 抑制播报，生成结束后恢复 polite 并让最终完整内容被读出一次"，而不是
    // 让 role="log" 容器在整段生成期间对每一次 DOM 变动都触发播报——逐字
    // 打断的体验对屏幕阅读器用户而言等同于不可用。这是 a11y-audit 走完整
    // 流程时发现的真实问题，此前只在挂载时常驻 aria-live="polite" 没有
    // 考虑流式场景的特殊性。
    const listAriaLive = track<'polite' | 'off'>(() => (isAnyMessageStreaming(state.value.chats) ? 'off' : 'polite'));

    effect(() => {
        const count = state.value.chats.length;
        const el = untrack(() => listEl);
        if (!el) return;
        if (!untrack(() => showBackToBottom.value)) el.scrollTop = el.scrollHeight;
    });

    function scrollToBottom() {
        listEl?.scrollTo({ top: listEl.scrollHeight, behavior: 'smooth' });
    }

    function scrollToTop() {
        listEl?.scrollTo({ top: 0, behavior: 'smooth' });
    }

    function handleScroll() {
        const el = listEl;
        if (!el) return;
        const distanceToBottom = el.scrollHeight - el.scrollTop - el.clientHeight;
        showBackToBottom.value = distanceToBottom > 80;
    }

    getAiChatDialogueApi?.({
        selectAll: () => { onSelect?.([...foundation.selectAll()]); },
        deselectAll: () => { onSelect?.([...foundation.deselectAll()]); },
        scrollToBottom,
        scrollToTop,
    });

    function handleSelectToggle(id: string) {
        const next = foundation.toggleSelected(id);
        onSelect?.([...next]);
    }

    function handleCopy(message: AiChatMessage) {
        onMessageCopy?.(message);
    }

    function handleDelete(message: AiChatMessage) {
        const next = foundation.handleDelete(message.id, isControlled);
        onChatsChange?.(next);
        onMessageDelete?.(message);
    }

    function handleReset(message: AiChatMessage) {
        const next = foundation.handleReset(message.id, isControlled);
        onChatsChange?.(next);
        onMessageReset?.(message);
    }

    function handleLike(message: AiChatMessage) {
        const next = foundation.handleLike(message.id, isControlled);
        onChatsChange?.(next);
        if (next.find((m) => m.id === message.id)?.like) onMessageGoodFeedback?.(message);
    }

    function handleDislike(message: AiChatMessage) {
        const next = foundation.handleDislike(message.id, isControlled);
        onChatsChange?.(next);
        if (next.find((m) => m.id === message.id)?.dislike) onMessageBadFeedback?.(message);
    }

    function handleEditToggle(message: AiChatMessage) {
        const next = foundation.handleToggleEditing(message.id, isControlled);
        onChatsChange?.(next);
    }

    function handleEditSave(message: AiChatMessage, content: string) {
        const next = foundation.handleCommitEdit(message.id, content, isControlled);
        onChatsChange?.(next);
        onMessageEdit?.(message, content);
    }

    function handleHintClick(hint: string) {
        const next = foundation.handleHintClick(
            hint,
            (content) => ({ id: nextAiMessageId(), role: 'user', content, status: 'completed' }),
            isControlled,
        );
        onChatsChange?.(next);
        onHintClick?.(hint);
    }

    <>
        <div class={['lotus-ai-chat-dialogue', className ?? ''].filter(Boolean).join(' ')} style={style}>
            <div
                class="lotus-ai-chat-dialogue-list"
                role="log"
                aria-live={listAriaLive.value}
                aria-label={ariaLabel ?? locale.value.AiChatDialogue.messageListLabel}
                ref={(node: HTMLElement | null) => { listEl = node; }}
                onScroll={handleScroll}
            >
                @for (const message of state.value.chats; key message.id) {
                    <DialogueBox
                        message={track(() => message)}
                        roleConfig={roleConfig}
                        align={align}
                        mode={mode}
                        selecting={track(() => state.value.selecting)}
                        selected={track(() => state.value.selectedIds.has(message.id))}
                        showReset={showReset}
                        showReference={showReference}
                        messageEditRender={messageEditRender}
                        onSelectToggle={handleSelectToggle}
                        onCopy={handleCopy}
                        onDelete={handleDelete}
                        onReset={handleReset}
                        onLike={handleLike}
                        onDislike={handleDislike}
                        onEditToggle={handleEditToggle}
                        onEditSave={handleEditSave}
                        onReference={(m) => onReferenceClick?.(m)}
                        onFileClick={onFileClick}
                        onImageClick={onImageClick}
                        onAnnotationClick={onAnnotationClick}
                        renderDialogueContentItem={renderDialogueContentItem}
                        disabledFileItemClick={disabledFileItemClick}
                    />
                }
            </div>

            @if (showBackToBottom.value) {
                <button type="button" class="lotus-ai-chat-dialogue-back-bottom" aria-label={locale.value.AiChatDialogue.backToBottom} onClick={scrollToBottom}>↓</button>
            }

            @if (hints.length > 0) {
                <div class="lotus-ai-chat-dialogue-hints" role="group" aria-label={locale.value.AiChatDialogue.suggestionHints}>
                    @for (const hint of hints; index i) {
                        @if (renderHintBox) {
                            <>{renderHintBox({ content: hint, index: i, onHintClick: () => handleHintClick(hint) })}</>
                        } @else {
                            <button type="button" class="lotus-ai-chat-dialogue-hint" onClick={() => handleHintClick(hint)}>
                                {hint}
                            </button>
                        }
                    }
                </div>
            }
        </div>

        <style>
            .lotus-ai-chat-dialogue {
                position: relative;
                display: flex;
                flex-direction: column;
                height: 100%;
                min-height: 0;
            }

            .lotus-ai-chat-dialogue-list {
                flex: 1;
                min-height: 0;
                overflow-y: auto;
                list-style: none;
                margin: 0;
                padding: 12px;
                display: flex;
                flex-direction: column;
                gap: 16px;
            }

            .lotus-ai-chat-dialogue-back-bottom {
                position: absolute;
                inset-inline-end: 16px;
                bottom: 64px;
                width: 32px;
                height: 32px;
                border-radius: 50%;
                border: 1px solid var(--lotus-color-border);
                background: var(--lotus-color-bg-1);
                color: var(--lotus-color-text-1);
                box-shadow: var(--lotus-shadow-elevated);
                cursor: pointer;
            }

            .lotus-ai-chat-dialogue-hints {
                display: flex;
                flex-wrap: wrap;
                gap: 8px;
                padding: 0 12px 12px;
            }

            .lotus-ai-chat-dialogue-hint {
                border: 1px solid var(--lotus-color-border);
                background: var(--lotus-color-bg-0);
                color: var(--lotus-color-text-1);
                border-radius: var(--lotus-border-radius-full);
                padding: 4px 12px;
                font-size: 13px;
                cursor: pointer;
            }

            .lotus-ai-chat-dialogue-hint:hover {
                border-color: var(--lotus-color-primary);
                color: var(--lotus-color-primary);
            }
        </style>
    </>
}
