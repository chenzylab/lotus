import { track } from 'ripple';
import { isContinueSend, contentClassNames, type ChatMessage } from '@lotus/foundation/show/chat';
import { Avatar } from '../avatar/index.tsrx';
import { ChatBoxContent, ChatBoxContentInner, type ChatBoxContentBaseProps } from './chat-box-content.tsrx';
import { ChatBoxAction, type ChatActionHandlers, type RenderActionProps } from './chat-box-action.tsrx';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

/** 角色元信息（对齐 Semi Metadata）：头像可以是图片地址或任意节点。 */
export interface ChatRoleMeta {
    name?: string;
    avatar?: any;
    color?: string;
    [key: string]: any;
}

export type ChatRoleConfig = Record<string, ChatRoleMeta>;

export interface ChatBoxRenderConfig {
    renderChatBoxTitle?: (props: { role: ChatRoleMeta; message: ChatMessage; defaultTitle: any }) => any;
    renderChatBoxAvatar?: (props: { role: ChatRoleMeta; message: ChatMessage; defaultAvatar: any }) => any;
    renderChatBoxContent?: (props: { role: ChatRoleMeta; message: ChatMessage; defaultContent: any; className: string }) => any;
    renderChatBoxAction?: (props: RenderActionProps) => any;
    renderFullChatBox?: (props: {
        role: ChatRoleMeta;
        message: ChatMessage;
        defaultNodes: { avatar: any; title: any; content: any; action: any };
        className: string;
    }) => any;
}

export interface ChatBoxItem {
    message: ChatMessage;
    prev?: ChatMessage;
    isLast: boolean;
}

function ChatBoxAvatar({ meta, hidden }: { meta: ChatRoleMeta; hidden: MaybeTracked<boolean> }) @{
    const isSrc = typeof meta.avatar === 'string';
    const isHidden = track(() => !!resolveProp(hidden));
    // class 是传给 Avatar 的普通值，按隐藏状态分支重新挂载才能更新
    @if (isHidden.value) {
        <Avatar class="lotus-chat-chatBox-avatar lotus-chat-chatBox-avatar-hidden" src={isSrc ? meta.avatar : undefined} size="extra-small" color={meta.color as any} alt={meta.name} aria-hidden={true}>
            @if (!isSrc && meta.avatar != null) {
                <>{meta.avatar}</>
            }
        </Avatar>
    } @else {
        <Avatar class="lotus-chat-chatBox-avatar" src={isSrc ? meta.avatar : undefined} size="extra-small" color={meta.color as any} alt={meta.name} aria-hidden={true}>
            @if (!isSrc && meta.avatar != null) {
                <>{meta.avatar}</>
            }
        </Avatar>
    }
}

function ChatBoxTitle({ meta }: { meta: ChatRoleMeta }) @{
    <span class="lotus-chat-chatBox-title">{meta.name}</span>
}

/** 单条消息（对齐 Semi ChatBox）。与上一条同角色连续发言时隐藏头像占位与标题。 */
export function ChatBox({ item: itemProp, align, roleConfig, renderConfig = {}, handlers, contentProps }: {
    item: MaybeTracked<ChatBoxItem>;
    align: 'leftRight' | 'leftAlign';
    roleConfig?: ChatRoleConfig;
    renderConfig?: ChatBoxRenderConfig;
    handlers: ChatActionHandlers;
    contentProps: ChatBoxContentBaseProps;
}) @{
    const item = track(() => resolveProp(itemProp));
    const message = track(() => item.value.message);
    const isLast = track(() => item.value.isLast);
    const continueSend = track(() => isContinueSend(item.value.prev, item.value.message));
    // 角色在同一条消息的生命周期内不变（列表按 id 键控）
    const meta: ChatRoleMeta = roleConfig?.[item.value.message.role] ?? {};
    const containerClass = track(() => ['lotus-chat-chatBox', message.value.role === 'user' && align === 'leftRight' ? 'lotus-chat-chatBox-right' : ''].filter(Boolean).join(' '));

    const avatarNode = <ChatBoxAvatar meta={meta} hidden={continueSend} />;
    const titleNode = <ChatBoxTitle meta={meta} />;
    const actionNode = <ChatBoxAction message={message} isLast={isLast} handlers={handlers} customRender={renderConfig.renderChatBoxAction} />;
    const contentNode = <ChatBoxContent {...contentProps} message={message} />;

    const customAvatar = track<any>(() => (renderConfig.renderChatBoxAvatar ? renderConfig.renderChatBoxAvatar({ role: meta, message: message.value, defaultAvatar: avatarNode }) : undefined));
    const customTitle = track<any>(() => (renderConfig.renderChatBoxTitle ? renderConfig.renderChatBoxTitle({ role: meta, message: message.value, defaultTitle: titleNode }) : undefined));
    const customContent = track<any>(() => {
        if (!renderConfig.renderChatBoxContent) return undefined;
        const className = contentClassNames(contentProps.mode, message.value.role, message.value.status, 'lotus-chat-chatBox').join(' ');
        return renderConfig.renderChatBoxContent({ role: meta, message: message.value, defaultContent: <ChatBoxContentInner {...contentProps} message={message} />, className });
    });
    const customFull = track<any>(() => (renderConfig.renderFullChatBox
        ? renderConfig.renderFullChatBox({
            role: meta,
            message: message.value,
            defaultNodes: { avatar: avatarNode, title: titleNode, content: contentNode, action: actionNode },
            className: containerClass.value,
        })
        : undefined));

    @if (renderConfig.renderFullChatBox) {
        <>{customFull.value}</>
    } @else {
        <div class={containerClass.value} data-role={message.value.role} data-message-id={message.value.id}>
            @if (renderConfig.renderChatBoxAvatar) {
                <>{customAvatar.value}</>
            } @else {
                <ChatBoxAvatar meta={meta} hidden={continueSend} />
            }
            <div class="lotus-chat-chatBox-wrap">
                @if (!continueSend.value) {
                    @if (renderConfig.renderChatBoxTitle) {
                        <>{customTitle.value}</>
                    } @else {
                        <ChatBoxTitle meta={meta} />
                    }
                }
                @if (renderConfig.renderChatBoxContent) {
                    <>{customContent.value}</>
                } @else {
                    <ChatBoxContent {...contentProps} message={message} />
                }
                <ChatBoxAction message={message} isLast={isLast} handlers={handlers} customRender={renderConfig.renderChatBoxAction} />
            </div>
        </div>
    }
}
