import type { AiDialogueContentRendererMap, AiAnnotationClickHandler } from './content-renderer.js';
import { track, untrack } from 'ripple';
import { normalizeAiContent, extractPlainText, type AiChatMessage, type AiContentItem } from '@lotus/foundation/show/ai-chat-dialogue';
import { Avatar } from '../avatar/index.tsrx';
import { Checkbox } from '../../input/checkbox/index.tsrx';
import { ContentItemRenderer } from './content-item-renderer.tsrx';
import { MessageEditor } from './message-editor.tsrx';
import { IconCopy, IconLikeThumb, IconDislikeThumb, IconDelete, IconRefresh, IconEdit, IconShareStroked } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface DialogueRoleMeta {
    name?: string;
    avatar?: string;
}

export type DialogueRoleConfig = Partial<Record<string, DialogueRoleMeta>>;

export interface DialogueBoxProps {
    message: MaybeTracked<AiChatMessage>;
    roleConfig?: DialogueRoleConfig;
    align: 'leftRight' | 'leftAlign';
    mode: 'bubble' | 'noBubble' | 'userBubble';
    selecting: MaybeTracked<boolean>;
    selected: MaybeTracked<boolean>;
    showReset: boolean;
    showReference: boolean;
    messageEditRender?: (message: AiChatMessage) => any;
    onSelectToggle: (id: string) => void;
    onCopy: (message: AiChatMessage) => void;
    onDelete: (message: AiChatMessage) => void;
    onReset: (message: AiChatMessage) => void;
    onLike: (message: AiChatMessage) => void;
    onDislike: (message: AiChatMessage) => void;
    onEditToggle: (message: AiChatMessage) => void;
    onEditSave: (message: AiChatMessage, content: string) => void;
    onReference: (message: AiChatMessage) => void;
    onFileClick?: (item: AiContentItem) => void;
    onImageClick?: (item: AiContentItem) => void;
    onAnnotationClick?: AiAnnotationClickHandler;
    renderDialogueContentItem?: AiDialogueContentRendererMap;
    disabledFileItemClick?: boolean;
}

function roleMeta(role: string, roleConfig?: DialogueRoleConfig): DialogueRoleMeta {
    return roleConfig?.[role] ?? {};
}

function showBubble(mode: DialogueBoxProps['mode'], role: string): boolean {
    if (mode === 'noBubble') return false;
    if (mode === 'userBubble') return role === 'user';
    return true;
}

/**
 * 单条消息渲染：头像/标题/多块内容（ContentItem[] 逐个渲染）/操作栏。
 * `editing=true` 时整体切换成 MessageEditor（或调用方通过 messageEditRender
 * 完全接管）。
 */
export function DialogueBox({
    message: messageProp,
    roleConfig,
    align,
    mode,
    selecting: selectingProp,
    selected: selectedProp,
    showReset,
    showReference,
    messageEditRender,
    onSelectToggle,
    onCopy,
    onDelete,
    onReset,
    onLike,
    onDislike,
    onEditToggle,
    onEditSave,
    onReference,
    onFileClick,
    onImageClick,
    onAnnotationClick,
    renderDialogueContentItem,
    disabledFileItemClick = false,
}: DialogueBoxProps) @{
    const message = track(() => resolveProp(messageProp));
    const selecting = track(() => !!resolveProp(selectingProp));
    const selected = track(() => !!resolveProp(selectedProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    // role 在同一条消息生命周期内不变（列表按 id 键控），挂载时读一次即可
    const role = untrack(() => message.value.role);
    const meta = roleMeta(role, roleConfig);
    const isUser = role === 'user';
    const onRight = align === 'leftRight' && isUser;
    const bubble = showBubble(mode, role);
    const contentItems = track<AiContentItem[]>(() => normalizeAiContent(message.value.content));

    function handleCopy() {
        void navigator.clipboard?.writeText(extractPlainText(message.value.content));
        onCopy(message.value);
    }

    <>
        <div
            class={['lotus-ai-dialogue-box', onRight ? 'lotus-ai-dialogue-box-right' : 'lotus-ai-dialogue-box-left'].filter(Boolean).join(' ')}
            data-role={message.value.role}
            data-message-id={message.value.id}
        >
            @if (selecting.value) {
                <Checkbox checked={selected} onChange={() => onSelectToggle(message.value.id)} aria-label={locale.value.AiChatDialogue.selectMessage} />
            }
            <Avatar class="lotus-ai-dialogue-avatar" size="small" src={meta.avatar} isText={!meta.avatar}>
                {meta.name ?? message.value.role}
            </Avatar>
            <div class="lotus-ai-dialogue-body">
                @if (meta.name) {
                    <div class="lotus-ai-dialogue-name">{meta.name}</div>
                }
                @if (message.value.editing) {
                    @if (messageEditRender) {
                        <>{messageEditRender(message.value)}</>
                    } @else {
                        <MessageEditor message={message} onSave={(content) => onEditSave(message.value, content)} onCancel={() => onEditToggle(message.value)} />
                    }
                } @else {
                    <div class={['lotus-ai-dialogue-content', bubble ? 'lotus-ai-dialogue-bubble' : ''].filter(Boolean).join(' ')}>
                        @for (const item of contentItems.value; index i) {
                            <ContentItemRenderer
                                item={track(() => item)}
                                messageStatus={track(() => message.value.status)}
                                onFileClick={onFileClick}
                                onImageClick={onImageClick}
                                onAnnotationClick={onAnnotationClick}
                                renderDialogueContentItem={renderDialogueContentItem}
                                message={message}
                                disabledFileItemClick={disabledFileItemClick}
                            />
                        }
                    </div>
                }
                @if (!message.value.editing) {
                    <div class="lotus-ai-dialogue-actions">
                        <button type="button" class="lotus-ai-dialogue-action" aria-label={locale.value.AiChatDialogue.copy} onClick={handleCopy}><IconCopy /></button>
                        @if (isUser) {
                            <button type="button" class="lotus-ai-dialogue-action" aria-label={locale.value.AiChatDialogue.edit} onClick={() => onEditToggle(message.value)}><IconEdit /></button>
                        }
                        @if (!isUser) {
                            <>
                                <button
                                    type="button"
                                    class={['lotus-ai-dialogue-action', message.value.like ? 'lotus-ai-dialogue-action-active' : ''].filter(Boolean).join(' ')}
                                    aria-label={locale.value.AiChatDialogue.like}
                                    onClick={() => onLike(message.value)}
                                ><IconLikeThumb /></button>
                                <button
                                    type="button"
                                    class={['lotus-ai-dialogue-action', message.value.dislike ? 'lotus-ai-dialogue-action-active' : ''].filter(Boolean).join(' ')}
                                    aria-label={locale.value.AiChatDialogue.dislike}
                                    onClick={() => onDislike(message.value)}
                                ><IconDislikeThumb /></button>
                                @if (showReset) {
                                    <button type="button" class="lotus-ai-dialogue-action" aria-label={locale.value.AiChatDialogue.regenerate} onClick={() => onReset(message.value)}><IconRefresh /></button>
                                }
                            </>
                        }
                        @if (showReference) {
                            <button type="button" class="lotus-ai-dialogue-action" aria-label={locale.value.AiChatDialogue.reference} onClick={() => onReference(message.value)}><IconShareStroked /></button>
                        }
                        <button type="button" class="lotus-ai-dialogue-action" aria-label={locale.value.AiChatDialogue.delete} onClick={() => onDelete(message.value)}><IconDelete /></button>
                    </div>
                }
            </div>
        </div>

        <style>
            .lotus-ai-dialogue-box {
                display: flex;
                gap: 8px;
                align-items: flex-start;
            }

            .lotus-ai-dialogue-box-right {
                flex-direction: row-reverse;
            }

            .lotus-ai-dialogue-body {
                display: flex;
                flex-direction: column;
                gap: 4px;
                max-width: 80%;
                min-width: 0;
            }

            .lotus-ai-dialogue-box-right .lotus-ai-dialogue-body {
                align-items: flex-end;
            }

            .lotus-ai-dialogue-name {
                font-size: 12px;
                color: var(--lotus-color-text-2);
            }

            .lotus-ai-dialogue-content {
                word-break: break-word;
                min-width: 0;
            }

            .lotus-ai-dialogue-bubble {
                background: var(--lotus-color-fill-1);
                border-radius: var(--lotus-border-radius-medium);
                padding: 8px 12px;
            }

            .lotus-ai-dialogue-box-right .lotus-ai-dialogue-bubble {
                background: var(--lotus-color-primary-light-default);
            }

            .lotus-ai-dialogue-actions {
                display: flex;
                gap: 4px;
            }

            .lotus-ai-dialogue-action {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                width: 24px;
                height: 24px;
                border: none;
                background: transparent;
                color: var(--lotus-color-text-2);
                cursor: pointer;
                border-radius: var(--lotus-border-radius-small);
            }

            .lotus-ai-dialogue-action:hover {
                background: var(--lotus-color-fill-1);
                color: var(--lotus-color-text-0);
            }

            .lotus-ai-dialogue-action-active {
                color: var(--lotus-color-primary);
            }
        </style>
    </>
}
