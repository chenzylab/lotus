import type { AiDialogueContentRendererMap, AiAnnotationClickHandler } from './content-renderer.js';
import { AiChatAnnotation } from './annotation.tsrx';
import { track } from 'ripple';
import { formatFileSize, isTextItem, isMessageItem, isReasoningItem, isToolCallItem, isMCPCallItem, isImageItem, isFileItem, isAnnotationItem, type AiContentItem, type AiMessageContentItem, type AiMessageStatus, type AiChatMessage } from '@lotus/foundation/show/ai-chat-dialogue';
import { MarkdownRender } from '../markdown-render/index.tsrx';
import { ReasoningBlock } from './reasoning-block.tsrx';
import { ToolCallBlock } from './tool-call-block.tsrx';
import { IconFile, IconDownload, IconLink } from '@lotus/icons';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface ContentItemRendererProps {
    item: MaybeTracked<AiContentItem>;
    messageStatus?: MaybeTracked<AiMessageStatus>;
    onFileClick?: (item: AiContentItem) => void;
    onImageClick?: (item: AiContentItem) => void;
    onAnnotationClick?: AiAnnotationClickHandler;
    renderDialogueContentItem?: AiDialogueContentRendererMap;
    message: MaybeTracked<AiChatMessage>;
    disabledFileItemClick?: boolean;
}

/**
 * 单个 ContentItem 按类型分派渲染。文本走 MarkdownRender（自动获得代码块高亮，
 * 见 MarkdownRender 已有的 pre>code → CodeHighlight 转发，不需要额外扩展）；
 * reasoning/tool_call/mcp_call 委托给各自的专用块组件；图片/文件/引用注释
 * 就地渲染卡片。
 */
export function ContentItemRenderer({ item: itemProp, messageStatus: messageStatusProp, onFileClick, onImageClick, onAnnotationClick, renderDialogueContentItem, message, disabledFileItemClick = false }: ContentItemRendererProps) @{
    const item = track(() => resolveProp(itemProp));
    const messageStatus = track(() => resolveProp(messageStatusProp));
    const annotations = track(() => {
        const current = item.value;
        return isTextItem(current) ? (current.annotations ?? []).filter((entry) => entry.type !== 'file_citation' && entry.type !== 'container_file_citation') : [];
    });
    const renderer = track(() => {
        const current = item.value;
        const entry = renderDialogueContentItem?.[current.type];
        if (typeof entry === 'function') return entry;
        if (entry && (isToolCallItem(current) || isMCPCallItem(current))) return entry[current.name];
        return undefined;
    });
    const custom = track(() => renderer.value ? renderer.value(item, message) : undefined);
    <>
        @if (renderer.value) {
            <div class="lotus-ai-content-custom">{custom.value}</div>
        } @else if (isMessageItem(item.value)) {
            // Responses API 输出消息块：逐个渲染内层文本/图片/文件块（对齐 Semi renderMessage）
            @for (const inner of item.value.content; index i) {
                <ContentItemRenderer
                    item={track(() => (item.value as AiMessageContentItem).content[i] ?? inner)}
                    messageStatus={messageStatus}
                    onFileClick={onFileClick}
                    onImageClick={onImageClick}
                    onAnnotationClick={onAnnotationClick}
                    renderDialogueContentItem={renderDialogueContentItem}
                    message={message}
                    disabledFileItemClick={disabledFileItemClick}
                />
            }
        } @else if (isReasoningItem(item.value)) {
            <ReasoningBlock item={item as any} messageStatus={messageStatus} />
        } @else if (isToolCallItem(item.value) || isMCPCallItem(item.value)) {
            <ToolCallBlock item={item as any} />
        } @else if (isImageItem(item.value)) {
            <div class="lotus-ai-content-image" role="button" tabIndex={0} onClick={() => onImageClick?.(item.value)}>
                <img src={item.value.image_url} alt="" />
            </div>
        } @else if (isFileItem(item.value)) {
            <div
                class="lotus-ai-content-file"
                role="button"
                tabIndex={disabledFileItemClick ? -1 : 0}
                onClick={() => { if (!disabledFileItemClick) onFileClick?.(item.value); }}
            >
                <IconFile />
                <div class="lotus-ai-content-file-info">
                    <div class="lotus-ai-content-file-name">{item.value.file_name}</div>
                    <div class="lotus-ai-content-file-size">{formatFileSize(item.value.file_size)}</div>
                </div>
                <IconDownload />
            </div>
        } @else if (isAnnotationItem(item.value)) {
            <button type="button" class="lotus-ai-content-annotation" onClick={() => { if (isAnnotationItem(item.value)) onAnnotationClick?.([item.value]); }}>
                <IconLink />
                <span>{item.value.title ?? item.value.url}</span>
            </button>
        } @else if (isTextItem(item.value)) {
            <div class="lotus-ai-content-text">
                @if (annotations.value.length > 0) {
                    <AiChatAnnotation annotation={annotations} maxCount={15} onClick={(_event, items) => onAnnotationClick?.(items)} />
                }
                <MarkdownRender raw={track(() => isTextItem(item.value) ? item.value.text : '')} />
            </div>
        }

        <style>
            .lotus-ai-content-image img {
                max-width: 100%;
                max-height: 300px;
                border-radius: var(--lotus-border-radius-medium);
                cursor: pointer;
            }

            .lotus-ai-content-file {
                display: flex;
                align-items: center;
                gap: 8px;
                padding: 8px;
                border: 1px solid var(--lotus-color-border);
                border-radius: var(--lotus-border-radius-small);
                cursor: pointer;
                max-width: 280px;
            }

            .lotus-ai-content-file:hover {
                border-color: var(--lotus-color-primary);
            }

            .lotus-ai-content-file-info {
                flex: 1;
                min-width: 0;
            }

            .lotus-ai-content-file-name {
                font-size: 13px;
                color: var(--lotus-color-text-0);
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
            }

            .lotus-ai-content-file-size {
                font-size: 12px;
                color: var(--lotus-color-text-2);
            }

            .lotus-ai-content-annotation {
                display: inline-flex;
                align-items: center;
                gap: 4px;
                font-size: 12px;
                color: var(--lotus-color-primary);
                cursor: pointer;
                margin-top: 4px;
            }

            .lotus-ai-content-annotation:hover {
                text-decoration: underline;
            }
        </style>
    </>
}
