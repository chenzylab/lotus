import { track } from 'ripple';
import { IconThumbUpStroked, IconDeleteStroked, IconCopyStroked, IconLikeThumb, IconRedoStroked } from '@lotus/icons';
import { getActionFlags, type ChatMessage } from '@lotus/foundation/show/chat';
import { Button } from '../../basic/button/index.tsrx';
import { Popconfirm } from '../../feedback/popconfirm/index.tsrx';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface ChatActionHandlers {
    onCopy: (message: ChatMessage) => void;
    onLike: (message: ChatMessage) => void;
    onDislike: (message: ChatMessage) => void;
    onReset: (message: ChatMessage) => void;
    onDelete: (message: ChatMessage) => void;
}

export function CopyAction({ message, onCopy }: { message: MaybeTracked<ChatMessage>; onCopy: ChatActionHandlers['onCopy'] }) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    <Button class="lotus-chat-chatBox-action-btn" theme="borderless" type="tertiary" icon={<IconCopyStroked />} aria-label={locale.value.ChatMessage.copy} onClick={() => onCopy(resolveProp(message))} />
}

export function LikeAction({ message: messageProp, onLike }: { message: MaybeTracked<ChatMessage>; onLike: ChatActionHandlers['onLike'] }) @{
    const message = track(() => resolveProp(messageProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    // 传给 Button 的普通值只在挂载时生效，按状态分支重新挂载以更新图标与 aria-pressed
    @if (message.value.like) {
        <Button class="lotus-chat-chatBox-action-btn" theme="borderless" type="tertiary" icon={<IconLikeThumb />} aria-label={locale.value.ChatMessage.like} aria-pressed="true" onClick={() => onLike(message.value)} />
    } @else {
        <Button class="lotus-chat-chatBox-action-btn" theme="borderless" type="tertiary" icon={<IconThumbUpStroked />} aria-label={locale.value.ChatMessage.like} aria-pressed="false" onClick={() => onLike(message.value)} />
    }
}

export function DislikeAction({ message: messageProp, onDislike }: { message: MaybeTracked<ChatMessage>; onDislike: ChatActionHandlers['onDislike'] }) @{
    const message = track(() => resolveProp(messageProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    @if (message.value.dislike) {
        <Button class="lotus-chat-chatBox-action-btn" theme="borderless" type="tertiary" icon={<IconLikeThumb class="lotus-chat-chatBox-action-icon-flip" />} aria-label={locale.value.ChatMessage.dislike} aria-pressed="true" onClick={() => onDislike(message.value)} />
    } @else {
        <Button class="lotus-chat-chatBox-action-btn" theme="borderless" type="tertiary" icon={<IconThumbUpStroked class="lotus-chat-chatBox-action-icon-flip" />} aria-label={locale.value.ChatMessage.dislike} aria-pressed="false" onClick={() => onDislike(message.value)} />
    }
}

export function ResetAction({ message, onReset }: { message: MaybeTracked<ChatMessage>; onReset: ChatActionHandlers['onReset'] }) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    <Button class="lotus-chat-chatBox-action-btn" theme="borderless" type="tertiary" icon={<IconRedoStroked />} aria-label={locale.value.ChatMessage.reset} onClick={() => onReset(resolveProp(message))} />
}

/** 删除：先弹二次确认（对齐 Semi）。确认框打开期间通过 onOpenChange 通知操作区保持显示。 */
export function DeleteAction({ message, onDelete, onOpenChange }: { message: MaybeTracked<ChatMessage>; onDelete: ChatActionHandlers['onDelete']; onOpenChange?: (open: boolean) => void }) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    <Popconfirm
        title={locale.value.Chat.deleteConfirm}
        position="top"
        onConfirm={() => onDelete(resolveProp(message))}
        onVisibleChange={(visible: boolean) => { if (onOpenChange) onOpenChange(visible); }}
    >
        <span class="lotus-chat-chatBox-action-delete-wrap">
            <Button class="lotus-chat-chatBox-action-btn" theme="borderless" type="tertiary" icon={<IconDeleteStroked />} aria-label={locale.value.ChatMessage.delete} />
        </span>
    </Popconfirm>
}

export interface RenderActionProps {
    message: ChatMessage;
    /** 按顺序排好的默认按钮（复制 / 点赞 / 点踩 / 重新生成 / 删除，按状态取舍）。 */
    defaultActions: any[];
    defaultActionsObj: { copyNode?: any; likeNode?: any; dislikeNode?: any; resetNode?: any; deleteNode: any };
    className: string;
}

/**
 * 消息操作区（对齐 Semi ChatBoxAction）：复制仅在完成时出现；点赞 / 点踩仅非用户消息且完成时出现；
 * 重新生成仅最后一条助手消息；删除始终出现。悬停消息时显示，最后一条助手消息生成结束后常驻。
 */
export function ChatBoxAction({ message: messageProp, isLast, handlers, customRender }: {
    message: MaybeTracked<ChatMessage>;
    isLast: MaybeTracked<boolean>;
    handlers: ChatActionHandlers;
    customRender?: (props: RenderActionProps) => any;
}) @{
    const message = track(() => resolveProp(messageProp));
    const flags = track(() => getActionFlags(message.value, !!resolveProp(isLast)));
    const deleteOpen = track<boolean>(false);
    let hideTimer: ReturnType<typeof setTimeout> | undefined;
    function handleDeleteOpen(open: boolean) {
        // 关闭时稍后再撤销"保持显示"，避免取消按钮关闭确认框时操作区闪动（对齐 Semi 150ms）
        if (hideTimer) clearTimeout(hideTimer);
        if (open) deleteOpen.value = true;
        else hideTimer = setTimeout(() => { deleteOpen.value = false; }, 150);
    }
    const classes = track(() => [
        'lotus-chat-chatBox-action',
        (flags.value.alwaysShow || deleteOpen.value) ? 'lotus-chat-chatBox-action-show' : '',
        !flags.value.finished ? 'lotus-chat-chatBox-action-hidden' : '',
    ].filter(Boolean).join(' '));

    const custom = track<any>(() => {
        if (!customRender) return undefined;
        const f = flags.value;
        const obj: RenderActionProps['defaultActionsObj'] = {
            deleteNode: <DeleteAction message={message} onDelete={handlers.onDelete} onOpenChange={handleDeleteOpen} />,
        };
        const list: any[] = [];
        if (f.copy) { obj.copyNode = <CopyAction message={message} onCopy={handlers.onCopy} />; list.push(obj.copyNode); }
        if (f.feedback) {
            obj.likeNode = <LikeAction message={message} onLike={handlers.onLike} />;
            obj.dislikeNode = <DislikeAction message={message} onDislike={handlers.onDislike} />;
            list.push(obj.likeNode, obj.dislikeNode);
        }
        if (f.reset) { obj.resetNode = <ResetAction message={message} onReset={handlers.onReset} />; list.push(obj.resetNode); }
        list.push(obj.deleteNode);
        return customRender({ message: message.value, defaultActions: list, defaultActionsObj: obj, className: classes.value });
    });

    @if (customRender) {
        <>{custom.value}</>
    } @else {
        <div class={classes.value}>
            @if (flags.value.copy) {
                <CopyAction message={message} onCopy={handlers.onCopy} />
            }
            @if (flags.value.feedback) {
                <>
                    <LikeAction message={message} onLike={handlers.onLike} />
                    <DislikeAction message={message} onDislike={handlers.onDislike} />
                </>
            }
            @if (flags.value.reset) {
                <ResetAction message={message} onReset={handlers.onReset} />
            }
            <DeleteAction message={message} onDelete={handlers.onDelete} onOpenChange={handleDeleteOpen} />
        </div>
    }
}
