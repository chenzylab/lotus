import { track } from 'ripple';
import { IconDeleteStroked, IconChainStroked, IconArrowUp } from '@lotus/icons';
import type { ChatAttachment, SendHotKey } from '@lotus/foundation/show/chat';
import { Button } from '../../basic/button/index.tsrx';
import { TextArea, type TextAreaApi } from '../../input/text-area/index.tsrx';
import { Upload, type UploadProps, type UploadApi, type FileItem } from '../../input/upload/index.tsrx';
import { Tooltip, type TooltipProps } from '../tooltip/index.tsrx';
import { Attachment } from './attachment.tsrx';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface RenderInputAreaProps {
    defaultNode: any;
    onSend: () => void;
    onClear: () => void;
    detailProps: { clearContextNode: any; uploadNode: any; inputNode: any; sendNode: any; onClick: () => void };
}

export interface InputBoxProps {
    inputValue: MaybeTracked<string>;
    attachments: MaybeTracked<ChatAttachment[]>;
    sendDisabled: MaybeTracked<boolean>;
    placeholder?: string;
    sendHotKey: SendHotKey;
    showClearContext: boolean;
    clickUpload: boolean;
    pasteUpload: boolean;
    uploadProps?: Partial<UploadProps>;
    uploadTipProps?: Partial<TooltipProps>;
    renderInputArea?: (props: RenderInputAreaProps) => any;
    onInputChange: (value: string) => void;
    onAttachmentsChange: (list: ChatAttachment[]) => void;
    onRemoveAttachment: (item: ChatAttachment) => void;
    onSend: () => void;
    onClear: () => void;
    onPasteFiles: (files: File[]) => void;
    getUploadApi: (api: UploadApi) => void;
    class?: string;
    style?: Record<string, any>;
}

function UploadNode({ uploadProps = {}, attachments, uploadTipProps, onAttachmentsChange, getUploadApi }: Pick<InputBoxProps, 'uploadProps' | 'attachments' | 'uploadTipProps' | 'onAttachmentsChange' | 'getUploadApi'>) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    const { class: uploadClass, onChange, children, renderFileItem, ...rest } = uploadProps;
    function handleChange(list: FileItem[]) {
        if (onChange) onChange(list);
        onAttachmentsChange(list as ChatAttachment[]);
    }
    const trigger = children ?? <Button class="lotus-chat-inputBox-uploadButton" theme="borderless" icon={<IconChainStroked />} aria-label={locale.value.Chat.upload} />;

    @if (uploadTipProps) {
        <Tooltip {...uploadTipProps}>
            <span>
                <Upload
                    {...rest}
                    action={rest.action ?? ''}
                    class={['lotus-chat-inputBox-upload', uploadClass ?? ''].filter(Boolean).join(' ')}
                    fileList={attachments as MaybeTracked<FileItem[]>}
                    showUploadList={false}
                    onChange={handleChange}
                    getUploadApi={getUploadApi}
                    children={trigger}
                />
            </span>
        </Tooltip>
    } @else {
        <Upload
            {...rest}
            action={rest.action ?? ''}
            class={['lotus-chat-inputBox-upload', uploadClass ?? ''].filter(Boolean).join(' ')}
            fileList={attachments as MaybeTracked<FileItem[]>}
            showUploadList={false}
            onChange={handleChange}
            getUploadApi={getUploadApi}
            children={trigger}
        />
    }
}

function InputArea({ inputValue, attachments, placeholder, sendHotKey, pasteUpload, onInputChange, onRemoveAttachment, onSend, onPasteFiles, onTextAreaApi }: Pick<InputBoxProps, 'inputValue' | 'attachments' | 'placeholder' | 'sendHotKey' | 'pasteUpload' | 'onInputChange' | 'onRemoveAttachment' | 'onSend' | 'onPasteFiles'> & { onTextAreaApi: (api: TextAreaApi) => void }) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    function handleEnterPress(event: KeyboardEvent) {
        if (event.isComposing) return;
        // 'shift+enter' 模式下纯 Enter 换行；'enter' 模式下 Shift+Enter 换行（对齐 Semi onEnterPress）
        if (sendHotKey === 'shift+enter' && !event.shiftKey) return;
        if (sendHotKey === 'enter' && event.shiftKey) return;
        event.preventDefault();
        onSend();
    }

    function handlePaste(event: ClipboardEvent) {
        if (!pasteUpload) return;
        const files: File[] = [];
        for (const item of Array.from(event.clipboardData?.items ?? [])) {
            const file = item.getAsFile();
            if (file) files.push(file);
        }
        if (files.length === 0) return;
        // 粘贴的是文件：阻止默认粘贴，转为上传
        event.preventDefault();
        event.stopPropagation();
        onPasteFiles(files);
    }

    <div class="lotus-chat-inputBox-inputArea">
        <TextArea
            class="lotus-chat-inputBox-textarea"
            value={inputValue}
            placeholder={placeholder ?? locale.value.Chat.placeholder}
            autosize={{ minRows: 1, maxRows: 5 }}
            borderless={true}
            resize="none"
            disabledEnterStartNewLine={sendHotKey === 'enter'}
            onChange={onInputChange}
            onEnterPress={handleEnterPress}
            onPaste={handlePaste}
            getTextAreaApi={onTextAreaApi}
            aria-label={locale.value.Chat.inputLabel}
        />
        <Attachment attachments={attachments} onRemove={onRemoveAttachment} />
    </div>
}

/** 输入区（对齐 Semi InputBox）：清空上下文 + [上传 | 输入框与附件 | 发送]。 */
export function InputBox(props: InputBoxProps) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    const sendDisabled = track(() => !!resolveProp(props.sendDisabled));
    let textAreaApi: TextAreaApi | null = null;
    function focusInput() { textAreaApi?.focus(); }

    const clearNode = <Button class="lotus-chat-inputBox-clearButton" theme="borderless" icon={<IconDeleteStroked />} aria-label={locale.value.Chat.clearContextLabel} onClick={props.onClear} />;
    const uploadNode = props.clickUpload
        ? <UploadNode uploadProps={props.uploadProps} attachments={props.attachments} uploadTipProps={props.uploadTipProps} onAttachmentsChange={props.onAttachmentsChange} getUploadApi={props.getUploadApi} />
        : null;
    const inputNode = <InputArea {...props} onTextAreaApi={(api: TextAreaApi) => { textAreaApi = api; }} />;
    const sendNode = <Button
        class="lotus-chat-inputBox-sendButton"
        theme="solid"
        type="primary"
        disabled={sendDisabled}
        icon={<IconArrowUp class="lotus-chat-inputBox-sendButton-icon" />}
        aria-label={locale.value.Chat.sendLabel}
        onClick={props.onSend}
    />;
    const defaultNode = <div class={['lotus-chat-inputBox', props.class ?? ''].filter(Boolean).join(' ')} style={props.style}>
        <div class="lotus-chat-inputBox-inner" onClick={focusInput}>
            @if (props.showClearContext) {
                <>{clearNode}</>
            }
            <div class="lotus-chat-inputBox-container">
                @if (uploadNode) {
                    <>{uploadNode}</>
                }
                @if (inputNode) {
                    <>{inputNode}</>
                }
                @if (sendNode) {
                    <>{sendNode}</>
                }
            </div>
        </div>
    </div>;

    const custom = track<any>(() => (props.renderInputArea
        ? props.renderInputArea({
            defaultNode,
            onSend: props.onSend,
            onClear: props.onClear,
            detailProps: { clearContextNode: clearNode, uploadNode, inputNode, sendNode, onClick: focusInput },
        })
        : undefined));

    @if (props.renderInputArea) {
        <>{custom.value}</>
    } @else {
        <>{defaultNode}</>
    }
}
