import { track } from 'ripple';
import { IconBriefStroked, IconClear, IconAlertCircle } from '@lotus/icons';
import { isImageFile, type ChatAttachment } from '@lotus/foundation/show/chat';
import { formatFileSize } from '@lotus/foundation/input/upload';
import { Image } from '../image/index.tsrx';
import { Progress } from '../../feedback/progress/index.tsrx';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

/** 文件附件卡片（对齐 Semi FileAttachment）：图标 + 文件名 + 类型 · 大小，整体是新窗口打开的链接。 */
export function FileAttachment({ url, name, size, type }: { url?: string; name?: string; size?: string | number; type?: string }) @{
    <a href={url} target="_blank" rel="noreferrer" class="lotus-chat-attachment-file">
        <IconBriefStroked class="lotus-chat-attachment-file-icon" />
        <div class="lotus-chat-attachment-file-info">
            <span class="lotus-chat-attachment-file-title">{name}</span>
            <span class="lotus-chat-attachment-file-metadata">
                <span class="lotus-chat-attachment-file-type">{type}</span>
                {type ? ' · ' : ''}
                {typeof size === 'number' ? formatFileSize(size) : size}
            </span>
        </div>
    </a>
}

/** 图片附件（对齐 Semi ImageAttachment）：60×60 可预览缩略图。 */
export function ImageAttachment({ src }: { src: string }) @{
    <Image class="lotus-chat-attachment-img" width={60} height={60} src={src} alt="" />
}

function fileSuffix(name: string | undefined, mime: string | undefined): string | undefined {
    const suffix = name?.includes('.') ? name.split('.').pop() : undefined;
    return suffix ?? mime?.split('/').pop();
}

/** 输入框里的附件列表：缩略图 / 文件卡片 + 移除按钮 + 上传进度 / 失败标记。 */
export function Attachment({ attachments: attachmentsProp, onRemove }: { attachments: MaybeTracked<ChatAttachment[]>; onRemove: (item: ChatAttachment) => void }) @{
    const attachments = track(() => resolveProp(attachmentsProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    @if (attachments.value.length > 0) {
        <div class="lotus-chat-attachment">
            @for (const item of attachments.value; key item.uid) {
                <div class="lotus-chat-attachment-item">
                    @if (isImageFile(item.name, (item.fileInstance as { type?: string } | undefined)?.type)) {
                        <ImageAttachment src={item.url ?? ''} />
                    } @else {
                        <FileAttachment
                            url={item.url}
                            name={item.name}
                            size={item.size}
                            type={fileSuffix(item.name, (item.fileInstance as { type?: string } | undefined)?.type)}
                        />
                    }
                    <button type="button" class="lotus-chat-attachment-clear" aria-label={`${locale.value.Chat.removeAttachment} ${item.name ?? ''}`} onClick={() => onRemove(item)}>
                        <IconClear />
                    </button>
                    @if (item.status === 'uploading' && item.percent !== undefined && item.percent !== 100) {
                        <Progress class="lotus-chat-attachment-process" percent={track(() => item.percent ?? 0)} type="circle" size="small" width={30} aria-label={item.name} />
                    }
                    @if (item.status === 'uploadFail' || item.status === 'validateFail') {
                        <span class="lotus-chat-attachment-fail" role="img" aria-label={locale.value.Chat.uploadFailed}>
                            <IconAlertCircle />
                        </span>
                    }
                </div>
            }
        </div>
    }
}
