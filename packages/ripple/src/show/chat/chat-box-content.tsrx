import { track, effect } from 'ripple';
import { IconTick, IconCopyStroked } from '@lotus/icons';
import { escapeHtmlInMarkdown } from '@lotus/foundation/base/escape-html';
import { contentClassNames, type ChatMessage, type ChatMode } from '@lotus/foundation/show/chat';
import { MarkdownRender, type MarkdownRenderProps, type MarkdownComponents } from '../markdown-render/index.tsrx';
import { CodeHighlight } from '../code-highlight/index.tsrx';
import { FileAttachment, ImageAttachment } from './attachment.tsrx';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

/**
 * 消息里的代码（对齐 Semi chatBox/code.tsx）：围栏代码块带顶栏（语言名 + 复制，复制后 2 秒显示"已复制"），
 * 行内代码沿用 MarkdownRender 的行内样式。作为 MarkdownRender `components.code` 使用。
 */
export function ChatCode({ className, children }: { className?: string; children?: any }) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    const language = className?.startsWith('language-') ? className.split('-').pop() : undefined;
    const text = typeof children === 'string' ? children.replace(/\n$/, '') : String(children ?? '');
    const copied = track<boolean>(false);
    let timer: ReturnType<typeof setTimeout> | undefined;

    function handleCopy() {
        void navigator.clipboard?.writeText(text);
        copied.value = true;
        if (timer) clearTimeout(timer);
        timer = setTimeout(() => { copied.value = false; }, 2000);
    }
    effect(() => () => { if (timer) clearTimeout(timer); });

    @if (language) {
        <div class="lotus-chat-chatBox-content-code">
            <div class="lotus-chat-chatBox-content-code-topSlot">
                <span class="lotus-chat-chatBox-content-code-topSlot-type">{language}</span>
                <span class="lotus-chat-chatBox-content-code-topSlot-copy" aria-live="polite">
                    @if (copied.value) {
                        <span class="lotus-chat-chatBox-content-code-topSlot-copy-wrapper">
                            <IconTick />
                            {locale.value.Chat.copied}
                        </span>
                    } @else {
                        <button type="button" class="lotus-chat-chatBox-content-code-topSlot-copy-wrapper lotus-chat-chatBox-content-code-topSlot-toCopy" onClick={handleCopy}>
                            <IconCopyStroked />
                            {locale.value.Chat.copy}
                        </button>
                    }
                </span>
            </div>
            <CodeHighlight code={text} language={language} lineNumber={false} />
        </div>
    } @else {
        <code class="lotus-markdown-render-simple-code">{text}</code>
    }
}

export interface ChatBoxContentBaseProps {
    mode: ChatMode;
    escapeHtml: boolean;
    customMarkDownComponents?: MarkdownComponents;
    markdownRenderProps?: Omit<MarkdownRenderProps, 'raw'>;
}

function fileType(name: string | undefined, mime: string | undefined): string | undefined {
    return (name?.includes('.') ? name.split('.').pop() : undefined) ?? mime?.split('/').pop();
}

/** 消息内容本体（不含外层气泡容器）：loading 动画 / Markdown 文本 / 多模态片段。 */
export function ChatBoxContentInner({ message: messageProp, escapeHtml, customMarkDownComponents, markdownRenderProps }: ChatBoxContentBaseProps & { message: MaybeTracked<ChatMessage> }) @{
    const message = track(() => resolveProp(messageProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    const components: MarkdownComponents = { code: ChatCode, ...customMarkDownComponents };
    // 只转义用户输入（对齐 Semi：escapeHtml && role === user）
    const shouldEscape = track(() => escapeHtml && message.value.role === 'user');
    const toRaw = (text: string | undefined) => (shouldEscape.value ? escapeHtmlInMarkdown(text ?? '') : text ?? '');

    @if (message.value.status === 'loading') {
        <span class="lotus-chat-chatBox-content-loading" role="status" aria-label={locale.value.ChatMessage.generating}>
            <span class="lotus-chat-chatBox-content-loading-item" />
        </span>
    } @else if (typeof message.value.content === 'string') {
        <MarkdownRender {...markdownRenderProps} raw={track(() => toRaw(message.value.content as string))} components={components} />
    } @else if (Array.isArray(message.value.content)) {
        <>
            @for (const item of message.value.content; index i) {
                @if (item.type === 'text') {
                    <MarkdownRender {...markdownRenderProps} raw={track(() => toRaw(item.text))} components={components} />
                } @else if (item.type === 'image_url' && item.image_url) {
                    <ImageAttachment src={item.image_url.url} />
                } @else if (item.type === 'file_url' && item.file_url) {
                    <FileAttachment url={item.file_url.url} name={item.file_url.name} size={item.file_url.size} type={fileType(item.file_url.name, item.file_url.type)} />
                }
            }
        </>
    }
}

/** 带气泡容器的默认内容节点。 */
export function ChatBoxContent(props: ChatBoxContentBaseProps & { message: MaybeTracked<ChatMessage> }) @{
    const message = track(() => resolveProp(props.message));
    const classes = track(() => contentClassNames(props.mode, message.value.role, message.value.status, 'lotus-chat-chatBox').join(' '));
    <div class={classes.value}>
        <ChatBoxContentInner {...props} />
    </div>
}
