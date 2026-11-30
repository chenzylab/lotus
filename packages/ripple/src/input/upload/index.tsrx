import { track, untrack, effect } from 'ripple';
import { formatFileSize,
    UploadFoundation,
    isImageFile,
    type UploadState,
    type FileItem,
    type ListType,
    type UploadTrigger,
    type BeforeUploadResult,
} from '@lotus/foundation/input/upload';
import { Progress } from '../../feedback/progress/index.tsrx';
import { IconButton } from '../../basic/icon-button/index.tsrx';
import { Modal } from '../../show/modal/index.tsrx';
import { Cropper } from '../../show/cropper/index.tsrx';
import { IconUpload, IconUploadError, IconClose, IconFile, IconRefresh } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { ListType, UploadTrigger, FileItem };

export interface UploadHeaders {
    [key: string]: string;
}

export interface CustomRequestArgs {
    file: File;
    fileName: string;
    data?: Record<string, unknown>;
    headers?: UploadHeaders;
    action: string;
    withCredentials?: boolean;
    onProgress: (percent: number) => void;
    onSuccess: (response: unknown) => void;
    onError: (message?: string) => void;
}

export type ValidateStatus = 'default' | 'error' | 'warning' | 'success';
export type PromptPosition = 'left' | 'right' | 'bottom';

export interface AfterUploadResult {
    autoRemove?: boolean;
    status?: FileItem['status'];
    validateMessage?: string;
    name?: string;
    url?: string;
}

/** `crop` 传对象形式时的配置（对齐 Semi CropProps）。 */
export interface CropProps {
    aspectRatio?: number;
    shape?: 'rect' | 'round' | 'roundRect';
    minZoom?: number;
    maxZoom?: number;
    zoomStep?: number;
    /** 输出图片质量，0-1，默认 0.92（对齐 Semi）。 */
    quality?: number;
    fill?: string;
    modalTitle?: string;
    modalOkText?: string;
    modalCancelText?: string;
}

export interface RenderFileItemProps {
    fileInstance?: File;
    name: string;
    percent: number;
    size: number;
    status: FileItem['status'];
    uid: string;
    url?: string;
    validateMessage?: string;
    /** 文件在当前列表中的位置（从 0 开始），对齐 Semi renderPicInfo 默认展示 index+1 编号。 */
    index: number;
    onRemove: () => void;
    onRetry: () => void;
    onReplace: () => void;
    onPreviewClick: () => void;
}

/** picture 卡片专属的自定义渲染点：`renderPicClose` 携带的参数（对齐 Semi）。 */
export interface RenderPicCloseProps {
    className: string;
    remove: () => void;
}

/** 命令式 API（对齐 Semi Upload 的 ref 方法），通过 `getUploadApi` 拿到。 */
export interface UploadApi {
    /** 插入文件（走与选择文件相同的 accept/limit/大小校验与上传流程）；index 缺省追加到末尾。 */
    insert: (files: File[], index?: number) => void;
    /** uploadTrigger='custom' 时手动开始上传所有待上传（wait）的文件。 */
    upload: () => void;
    /** 打开系统文件选择框。 */
    openFileDialog: () => void;
    /** 移除指定文件（会走 beforeRemove）。 */
    remove: (file: FileItem) => void;
}

export interface UploadProps {
    action: string;
    headers?: UploadHeaders | ((file: FileItem) => UploadHeaders);
    data?: Record<string, unknown> | ((file: FileItem) => Record<string, unknown>);
    name?: string;
    fileName?: string;
    accept?: string;
    multiple?: boolean;
    limit?: number;
    maxSize?: number;
    minSize?: number;
    fileList?: MaybeTracked<FileItem[]>;
    defaultFileList?: FileItem[];
    disabled?: MaybeTracked<boolean>;
    listType?: ListType;
    uploadTrigger?: UploadTrigger;
    /** 挂载后交出命令式 API（Ripple 无 ref 转发到组件实例，用回调交出）。 */
    getUploadApi?: (api: UploadApi) => void;
    draggable?: boolean;
    directory?: boolean;
    capture?: boolean | 'user' | 'environment';
    dragMainText?: string;
    dragSubText?: string;
    dragIcon?: any;
    /** 自定义触发区域内容，替换默认的"点击上传"按钮/拖拽区图标+文案
     * （对齐 Semi children）。传入后 draggable 模式下 dragIcon/dragMainText/
     * dragSubText 不再生效——children 完全接管拖拽区展示。 */
    children?: any;
    showRetry?: boolean;
    showReplace?: boolean;
    showClear?: boolean;
    showTooltip?: boolean;
    showPicInfo?: boolean;
    showUploadList?: boolean;
    picWidth?: string | number;
    picHeight?: string | number;
    itemStyle?: Record<string, any>;
    hotSpotLocation?: 'start' | 'end';
    prompt?: any;
    promptPosition?: PromptPosition;
    validateStatus?: MaybeTracked<ValidateStatus>;
    validateMessage?: any;
    withCredentials?: boolean;
    timeout?: number;
    addOnPasting?: boolean;
    beforeUpload?: (file: File, fileItem: FileItem) => boolean | BeforeUploadResult | Promise<boolean | BeforeUploadResult>;
    beforeRemove?: (file: FileItem, fileList: FileItem[]) => boolean | Promise<boolean>;
    beforeClear?: (fileList: FileItem[]) => boolean | Promise<boolean>;
    transformFile?: (file: File) => FileItem;
    previewFile?: (props: RenderFileItemProps) => any;
    renderFileItem?: (props: RenderFileItemProps) => any;
    /** picture 类型下替换缩略图区域（对齐 Semi renderThumbnail）。 */
    renderThumbnail?: (props: RenderFileItemProps) => any;
    /** picture 类型下替换预览图标，success 状态且非 replace 模式时展示（对齐 Semi renderPicPreviewIcon）。 */
    renderPicPreviewIcon?: (props: RenderFileItemProps) => any;
    /** picture 类型下替换关闭按钮（对齐 Semi renderPicClose）。 */
    renderPicClose?: (props: RenderPicCloseProps) => any;
    /** picture 类型下替换角标信息区域，默认展示文件大小/错误信息（对齐 Semi renderPicInfo；
     * 注意 Semi 默认展示 index+1 编号，lotus 沿用自己既有的"文件大小/错误信息"默认展示，
     * 仅在传入此 prop 时切换为自定义内容，不改变既有默认行为）。 */
    renderPicInfo?: (props: RenderFileItemProps) => any;
    /** list 类型下替换默认的移除按钮操作区（对齐 Semi renderFileOperation）。 */
    renderFileOperation?: (props: RenderFileItemProps) => any;
    /** 文件列表标题区域自定义（对齐 Semi fileListTitle）：传非函数值只替换标题文案，
     * 清空按钮仍由组件渲染；传函数则完全接管整个标题区域（含清空按钮），函数携带
     * `{ fileList, onClear, clearText }`。 */
    fileListTitle?: any | ((props: { fileList: FileItem[]; onClear: () => void; clearText: string }) => any);
    customRequest?: (args: CustomRequestArgs) => void;
    onChange?: (fileList: FileItem[]) => void;
    onSuccess?: (response: unknown, file: FileItem) => void;
    onError?: (error: unknown, file: FileItem) => void;
    onProgress?: (percent: number, file: FileItem) => void;
    onRemove?: (file: FileItem, fileList: FileItem[]) => void;
    onRetry?: (file: FileItem) => void;
    onExceed?: (files: File[]) => void;
    onAcceptInvalid?: (files: File[]) => void;
    onClear?: () => void;
    onDrop?: (event: DragEvent, files: File[], fileList: FileItem[]) => void;
    onFileChange?: (files: File[]) => void;
    onOpenFileDialog?: () => void;
    onPreviewClick?: (file: FileItem) => void;
    onSizeError?: (file: FileItem, fileList: FileItem[]) => void;
    onPastingError?: (error: Error) => void;
    afterUpload?: (args: { response: unknown; file: FileItem; fileList: FileItem[] }) => AfterUploadResult | void;
    /** 开启图片裁剪：选中/拖入/粘贴的图片文件会先弹出裁剪 Modal，确认后用裁剪结果
     * 替换原文件再继续走正常上传流程（对齐 Semi crop）。传 true 用默认配置，
     * 传对象自定义裁剪框形状/缩放范围/输出质量等。多张图片按选中顺序逐张裁剪，
     * 非图片文件不受影响、与裁剪结果一起在队列处理完后统一提交。 */
    crop?: boolean | CropProps;
    /** 每批文件里第一张图片弹出裁剪 Modal 前调用，返回 false（或 reject）则整批文件
     * 跳过裁剪直接走正常上传（对齐 Semi beforeCrop）。 */
    beforeCrop?: (file: File, fileList: File[]) => boolean | Promise<boolean>;
    /** 裁剪流程出错时触发（对齐 Semi onCropError）。 */
    onCropError?: (error: Error) => void;
    /** 透传给裁剪 Modal 的额外 props（对齐 Semi cropModalProps）。 */
    cropModalProps?: Record<string, any>;
    'aria-label'?: string;
    style?: Record<string, any>;
    class?: string;
}


function resolveHeaders(headers: UploadProps['headers'], item: FileItem): UploadHeaders | undefined {
    return typeof headers === 'function' ? headers(item) : headers;
}

function resolveData(data: UploadProps['data'], item: FileItem): Record<string, unknown> | undefined {
    return typeof data === 'function' ? data(item) : data;
}

/** 内置 XHR 上传：FormData 拼装 + headers 设置 + onprogress/onload/onerror 监听。
 * timeout 真正接到 xhr.timeout——Semi 声明了这个 prop 但从未接入 xhr（dead
 * prop），这里主动修正。 */
function xhrUpload(args: CustomRequestArgs, locale: import('@lotus/locale').LocaleShape, timeout?: number) {
    const formData = new FormData();
    if (args.data) {
        for (const key of Object.keys(args.data)) {
            formData.append(key, String(args.data[key]));
        }
    }
    formData.append(args.fileName, args.file);

    const xhr = new XMLHttpRequest();
    xhr.open('POST', args.action, true);
    xhr.withCredentials = !!args.withCredentials;
    if (timeout !== undefined) xhr.timeout = timeout;
    if (args.headers) {
        for (const key of Object.keys(args.headers)) {
            xhr.setRequestHeader(key, args.headers[key]!);
        }
    }
    xhr.upload.onprogress = (event) => {
        if (!event.lengthComputable) return;
        args.onProgress(Math.round((event.loaded / event.total) * 100));
    };
    xhr.onload = () => {
        if (xhr.status >= 200 && xhr.status < 300) {
            let response: unknown = xhr.responseText;
            try { response = JSON.parse(xhr.responseText); } catch { /* 非 JSON 响应，原样返回文本 */ }
            args.onSuccess(response);
        } else {
            args.onError(locale.Upload.uploadFail(xhr.status));
        }
    };
    xhr.onerror = () => args.onError(locale.Upload.networkError);
    xhr.ontimeout = () => args.onError(locale.Upload.networkError);
    xhr.send(formData);
}

export interface UploadFileCardProps {
    item: MaybeTracked<FileItem>;
    index?: MaybeTracked<number>;
    listType?: MaybeTracked<ListType>;
    showRetry?: MaybeTracked<boolean>;
    showReplace?: MaybeTracked<boolean>;
    showTooltip?: MaybeTracked<boolean>;
    showPicInfo?: MaybeTracked<boolean>;
    picWidth?: string | number;
    picHeight?: string | number;
    style?: Record<string, any>;
    class?: string;
    hotSpotLocation?: 'start' | 'end';
    disabled?: MaybeTracked<boolean>;
    renderFileItem?: UploadProps['renderFileItem'];
    previewFile?: UploadProps['previewFile'];
    renderThumbnail?: UploadProps['renderThumbnail'];
    renderPicPreviewIcon?: UploadProps['renderPicPreviewIcon'];
    renderPicClose?: UploadProps['renderPicClose'];
    renderPicInfo?: UploadProps['renderPicInfo'];
    renderFileOperation?: UploadProps['renderFileOperation'];
    onRemove?: (item: FileItem) => void;
    onRetry?: (item: FileItem) => void;
    onReplace?: (item: FileItem) => void;
    onPreviewClick?: (item: FileItem) => void;
    role?: 'group' | 'listitem';
}

function toRenderFileItemProps(item: FileItem, index: number, handlers: {
    onRemove: () => void;
    onRetry: () => void;
    onReplace: () => void;
    onPreviewClick: () => void;
}): RenderFileItemProps {
    return {
        fileInstance: item.fileInstance,
        name: item.name,
        percent: item.percent,
        size: item.size,
        status: item.status,
        uid: item.uid,
        url: item.url,
        validateMessage: item.validateMessage,
        index,
        ...handlers,
    };
}

function statusLabel(status: FileItem['status'], locale: import('@lotus/locale').LocaleShape): string {
    if (status === 'uploadFail') return locale.Upload.statusUploadFail;
    if (status === 'validateFail') return locale.Upload.statusValidateFail;
    if (status === 'success') return locale.Upload.statusSuccess;
    if (status === 'uploading') return locale.Upload.statusUploading;
    return locale.Upload.statusWaiting;
}

export function UploadFileCard({
    item: itemProp, index: indexProp = 0, listType: listTypeProp = 'list',
    showRetry: retryProp = false, showReplace: replaceProp = false,
    showTooltip: tooltipProp = true, showPicInfo: infoProp = false,
    picWidth, picHeight, style: itemStyle, class: className,
    hotSpotLocation = 'end', disabled: disabledProp = false,
    renderFileItem, previewFile, renderThumbnail, renderPicPreviewIcon, renderPicClose,
    renderPicInfo, renderFileOperation, onRemove, onRetry, onReplace, onPreviewClick,
    role = 'group',
}: UploadFileCardProps) @{
    const item = track(() => resolveProp(itemProp));
    const index = track(() => resolveProp(indexProp));
    const listType = track(() => resolveProp(listTypeProp));
    const showRetry = track(() => !!resolveProp(retryProp));
    const showReplace = track(() => !!resolveProp(replaceProp));
    const showTooltip = track(() => !!resolveProp(tooltipProp));
    const showPicInfo = track(() => !!resolveProp(infoProp));
    const disabled = track(() => !!resolveProp(disabledProp));
    const previewUrl = track('');
    const imageFailed = track(false);
    const sourceFile = track(() => isImageFile(item.value) ? item.value.fileInstance : undefined);
    const sourceUrl = track(() => item.value.url);
    effect(() => {
        const file = sourceFile.value;
        const url = sourceUrl.value;
        const local = !url && file ? URL.createObjectURL(file) : '';
        previewUrl.value = url || local;
        imageFailed.value = false;
        return () => { if (local) URL.revokeObjectURL(local); };
    });
    function remove() { if (!disabled.value) onRemove?.(item.value); }
    function retry() { if (!disabled.value) onRetry?.(item.value); }
    function replace() { if (!disabled.value) onReplace?.(item.value); }
    function preview() { if (!disabled.value) onPreviewClick?.(item.value); }
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const renderProps = track<RenderFileItemProps>(() => toRenderFileItemProps(item.value, index.value, {
        onRemove: remove,
        onRetry: retry,
        onReplace: replace,
        onPreviewClick: preview,
    }));

    <>
    @if (listType.value === 'none') {
        <span hidden />
    } @else if (renderFileItem) {
        <div class={['lotus-upload-file-card-custom', className ?? ''].join(' ')} role={role} style={itemStyle}>
            <span style="display:contents">{renderFileItem(renderProps.value)}</span>
        </div>
    } @else {
    <div
        class={['lotus-upload-file-card', `lotus-upload-file-card-${listType.value}`, `lotus-upload-file-card-${item.value.status}`, className ?? ''].join(' ')}
        role={role}
        style={{ ...(picWidth !== undefined ? { width: typeof picWidth === 'number' ? `${picWidth}px` : picWidth } : {}), ...itemStyle }}
    >
        <button
            type="button"
            disabled={disabled.value}
            aria-label={item.value.name}
            class="lotus-upload-file-thumbnail"
            style={picHeight !== undefined ? { height: typeof picHeight === 'number' ? `${picHeight}px` : picHeight } : undefined}
            title={showTooltip.value ? item.value.name : undefined}
            onClick={preview}
        >
            <>
            @if (renderThumbnail) {
                <span style="display:contents">{renderThumbnail(renderProps.value)}</span>
            } @else if (previewFile) {
                <span class="lotus-upload-preview-slot" style="display:contents">{previewFile(renderProps.value)}</span>
            } @else if (isImageFile(item.value) && previewUrl.value && !imageFailed.value) {
                <img
                    class="lotus-upload-file-thumbnail-img"
                    src={previewUrl.value}
                    alt={item.value.name}
                    onError={() => { imageFailed.value = true; }}
                />
            } @else if (item.value.status === 'uploadFail' || item.value.status === 'validateFail') {
                <IconUploadError />
            } @else {
                <IconFile />
            }
            @if (listType.value === 'picture' && renderPicPreviewIcon && item.value.status === 'success' && !showReplace.value) {
                <span class="lotus-upload-picture-preview-icon" style="display:contents">{renderPicPreviewIcon(renderProps.value)}</span>
            }
            </>
        </button>
        <div class="lotus-upload-file-info">
            <div class="lotus-upload-file-name" title={showTooltip.value ? item.value.name : undefined}>{item.value.name}</div>
            @if (listType.value === 'picture' && showPicInfo.value && renderPicInfo) {
                <span style="display:contents">{renderPicInfo(renderProps.value)}</span>
            } @else if (listType.value !== 'picture' || showPicInfo.value) {
                <div class="lotus-upload-file-meta">
                    <span class="lotus-upload-file-size">{formatFileSize(item.value.size)}</span>
                    @if (item.value.status === 'uploadFail' || item.value.status === 'validateFail') {
                        <span class="lotus-upload-file-error-msg">{item.value.validateMessage ?? statusLabel(item.value.status, locale.value)}</span>
                    }
                </div>
            }
            @if (item.value.status === 'uploading') {
                <Progress
                    percent={track(() => item.value.percent)}
                    type={listType.value === 'picture' ? 'circle' : 'line'}
                    size="small"
                    aria-label={track(() => locale.value.Upload.progress(item.value.name))}
                />
            }
        </div>
        <div class={['lotus-upload-file-actions', `lotus-upload-file-actions-${hotSpotLocation}`].join(' ')}>
            @if (showRetry.value && item.value.status === 'uploadFail') {
                <IconButton
                    icon={<IconRefresh />}
                    theme="borderless"
                    type="tertiary"
                    size="small"
                    disabled={disabled}
                    aria-label={track(() => locale.value.Upload.retry(item.value.name))}
                    onClick={retry}
                />
            }
            @if (showReplace.value) {
                <IconButton
                    icon={<IconUpload />}
                    theme="borderless"
                    type="tertiary"
                    size="small"
                    disabled={disabled}
                    aria-label={track(() => locale.value.Upload.replace(item.value.name))}
                    onClick={replace}
                />
            }
            @if (listType.value === 'picture' && renderPicClose) {
                <span style="display:contents">{renderPicClose({ className: 'lotus-upload-file-close-custom', remove })}</span>
            } @else if (listType.value !== 'picture' && renderFileOperation) {
                <span style="display:contents">{renderFileOperation(renderProps.value)}</span>
            } @else {
                <IconButton
                    icon={<IconClose />}
                    theme="borderless"
                    type="tertiary"
                    size="small"
                    disabled={disabled}
                    aria-label={track(() => locale.value.Upload.remove(item.value.name))}
                    onClick={remove}
                />
            }
        </div>
    </div>
    }

    <style>
        .lotus-upload-file-card {
            display: flex;
            align-items: center;
            gap: var(--lotus-spacing-tight);
            padding: var(--lotus-spacing-tight);
            border: 1px solid var(--lotus-color-border);
            border-radius: var(--lotus-border-radius-small);
            background: var(--lotus-color-bg-1);
        }

        .lotus-upload-file-card-uploadFail,
        .lotus-upload-file-card-validateFail {
            border-color: var(--lotus-color-danger);
        }

        .lotus-upload-file-thumbnail {
            padding: 0;
            border: 0;
            cursor: pointer;
            font: inherit;
            width: var(--lotus-height-control-default);
            height: var(--lotus-height-control-default);
            flex-shrink: 0;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            border-radius: var(--lotus-border-radius-small);
            background: var(--lotus-color-fill-0);
            color: var(--lotus-color-text-2);
        }

        .lotus-upload-file-thumbnail:focus-visible {
            outline: 2px solid var(--lotus-color-primary);
            outline-offset: 2px;
        }
        .lotus-upload-file-thumbnail:disabled { cursor: not-allowed; }
        .lotus-upload-file-thumbnail-img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .lotus-upload-file-info {
            flex: 1;
            min-width: 0;
        }

        .lotus-upload-file-name {
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            font-size: var(--lotus-font-body-size);
            color: var(--lotus-color-text-0);
        }

        .lotus-upload-file-meta {
            display: flex;
            gap: var(--lotus-spacing-tight);
            font-size: var(--lotus-font-label-size);
            color: var(--lotus-color-text-2);
        }

        .lotus-upload-file-error-msg {
            color: var(--lotus-color-danger);
        }

        .lotus-upload-file-actions {
            display: flex;
            align-items: center;
            gap: var(--lotus-spacing-super-tight);
            flex-shrink: 0;
        }

        .lotus-upload-file-actions-start {
            order: -1;
        }

        .lotus-upload-file-card-custom {
            display: contents;
        }

        .lotus-upload-file-card-picture {
            flex-direction: column;
            width: calc(var(--lotus-spacing-loose) * 4);
        }

        .lotus-upload-file-card-picture .lotus-upload-file-thumbnail {
            width: 100%;
            height: calc(var(--lotus-height-control-default) * 2);
        }
    </style>
    </>
}

/**
 * Upload：文件上传。文件选择/校验/limit 裁剪/状态流转（wait→uploading→
 * success|uploadFail|validateFail）在 Foundation 层，真正的网络 IO
 * （XMLHttpRequest 构造、FormData 拼装、onprogress/onload/onerror 监听）
 * 完全在本组件层发起，Foundation 只提供"收到进度/成功/失败回调后如何迁移
 * 某个文件项状态"的纯状态转换方法——对齐 lotus 既有的 TreeSelect loadData
 * 异步懒加载惯例（真实 IO 副作用下沉到 .tsrx 层，Foundation 不碰网络）。
 *
 * listType 只做三档（'list'/'picture'/'none'）——Semi 没有 'picture-list'。
 * 不做并发队列/pause/abort——Semi 没有，chenzy.design spec 文档声称有但
 * 实际代码未落地，是文档超前于代码的陷阱，不作为已验证能力照搬。
 *
 * 键盘无障碍对齐 chenzy.design 已验证的增强方案（role="button"+tabIndex+
 * onKeyDown Enter/Space+aria-label），不对齐 Semi 原始的键盘空白状态
 * （Semi 拖拽区/触发按钮的 role="button" div 完全没有 onKeyDown）。
 */
export function Upload({
    action,
    headers,
    data,
    name = 'file',
    fileName,
    accept,
    multiple = false,
    limit,
    maxSize,
    minSize,
    fileList: fileListProp,
    defaultFileList = [],
    disabled: disabledProp = false,
    listType = 'list',
    uploadTrigger = 'auto',
    getUploadApi,
    draggable = false,
    directory = false,
    capture,
    dragMainText,
    dragSubText,
    dragIcon,
    children,
    showRetry = true,
    showReplace = false,
    showClear = false,
    showTooltip = true,
    showPicInfo = false,
    showUploadList = true,
    picWidth,
    picHeight,
    itemStyle,
    hotSpotLocation = 'end',
    prompt,
    promptPosition = 'right',
    validateStatus: validateStatusProp = 'default',
    validateMessage,
    withCredentials = false,
    timeout,
    addOnPasting = false,
    beforeUpload,
    beforeRemove,
    beforeClear,
    transformFile,
    previewFile,
    renderFileItem,
    renderThumbnail,
    renderPicPreviewIcon,
    renderPicClose,
    renderPicInfo,
    renderFileOperation,
    fileListTitle,
    customRequest,
    onChange,
    onSuccess,
    onError,
    onProgress,
    onRemove,
    onRetry,
    onExceed,
    onAcceptInvalid,
    onClear,
    onDrop,
    onFileChange,
    onOpenFileDialog,
    onPreviewClick,
    onSizeError,
    onPastingError,
    afterUpload,
    crop,
    beforeCrop,
    onCropError,
    cropModalProps,
    'aria-label': ariaLabel,
    style,
    class: className,
}: UploadProps) @{
    const disabled = track(() => !!resolveProp(disabledProp));
    const validateStatus = track(() => resolveProp(validateStatusProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const isControlled = fileListProp !== undefined;

    const state = track<UploadState>({
        fileList: isControlled ? untrack(() => resolveProp(fileListProp))! : defaultFileList,
        dragAreaStatus: 'default',
    });

    const foundation = new UploadFoundation(
        {
            getState: () => untrack(() => state.value),
            setState: (patch: Partial<UploadState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
        },
        { accept, maxSize, minSize, limit, uploadTrigger },
    );

    effect(() => {
        const next = resolveProp(fileListProp);
        if (next === undefined) return;
        untrack(() => foundation.syncFileList(next));
    });

    // 受控模式下 state.fileList 不再随本地操作更新（只由 fileListProp 同步过来），
    // 因此 onChange 载荷必须显式传入本次操作算出的新列表，不能读 state——否则
    // 受控模式下 onChange 会永远带着"操作之前"的旧值，父组件即使想接受这次变化
    // 也拿不到正确的新列表。
    function emitChange(fileList: FileItem[]) {
        onChange?.(fileList);
    }

    let inputNode: HTMLInputElement | null = null;
    let replaceInputNode: HTMLInputElement | null = null;
    let replaceTargetUid: string | null = null;

    // crop 状态机（对齐 Semi handleCropFiles/handleCropOk/handleCropCancel）：
    // 选中的图片文件先逐张过 Cropper Modal，确认后用裁剪结果（保留原文件名/
    // lastModified）替换原文件，非图片文件原样保留，队列耗尽后把"裁剪结果 +
    // 非图片文件"合并成一批，一次性走 handleFilesSelected/replace 正常流程。
    // 取消裁剪则整批（含已裁剪但未提交的、队列里剩下的、非图片文件）全部丢弃，
    // 不触发任何上传——对齐 Semi closeCropperAndReset 的语义。
    const cropState = track<{
        visible: boolean;
        currentFile: File | null;
        currentSrc: string;
        pendingImages: File[];
        nonImageFiles: File[];
        croppedFiles: File[];
        isReplaceOperation: boolean;
    }>({
        visible: false,
        currentFile: null,
        currentSrc: '',
        pendingImages: [],
        nonImageFiles: [],
        croppedFiles: [],
        isReplaceOperation: false,
    });
    let cropperGetCanvas: (() => HTMLCanvasElement | null) | null = null;

    function isImageFileNative(file: File): boolean {
        return file.type.startsWith('image/');
    }

    function dispatchUpload(files: File[], isReplaceOperation: boolean) {
        if (isReplaceOperation) {
            const file = files[0];
            if (file) applyReplace(file);
        } else {
            handleFilesSelected(files);
        }
    }

    async function shouldCropFile(file: File, files: File[]): Promise<boolean> {
        if (!beforeCrop) return true;
        try {
            const result = await beforeCrop(file, files);
            return result !== false;
        } catch (error) {
            onCropError?.(error as Error);
            return false;
        }
    }

    async function maybeStartCrop(files: File[], isReplaceOperation: boolean): Promise<boolean> {
        if (!crop) return false;
        const imageFiles = files.filter(isImageFileNative);
        const nonImageFiles = files.filter((f) => !isImageFileNative(f));
        if (imageFiles.length === 0) return false;

        const shouldCrop = await shouldCropFile(imageFiles[0]!, files);
        if (!shouldCrop) return false;

        const queue = isReplaceOperation ? [imageFiles[0]!] : imageFiles;
        const [first, ...rest] = queue;
        if (!first) return false;
        cropState.value = {
            visible: true,
            currentFile: first,
            currentSrc: URL.createObjectURL(first),
            pendingImages: rest,
            nonImageFiles: isReplaceOperation ? [] : nonImageFiles,
            croppedFiles: [],
            isReplaceOperation,
        };
        return true;
    }

    function closeCropperAndReset() {
        const cur = untrack(() => cropState.value);
        if (cur.currentSrc) URL.revokeObjectURL(cur.currentSrc);
        cropState.value = {
            visible: false,
            currentFile: null,
            currentSrc: '',
            pendingImages: [],
            nonImageFiles: [],
            croppedFiles: [],
            isReplaceOperation: false,
        };
    }

    async function handleCropOk() {
        const cur = untrack(() => cropState.value);
        try {
            const canvas = (cropperGetCanvas && cropperGetCanvas());
            if (!canvas || !cur.currentFile) throw new Error('Cropper instance not found');
            const cropConfig = typeof crop === 'object' ? crop : {};
            const quality = cropConfig.quality ?? 0.92;
            const type = cur.currentFile.type || 'image/png';
            const blob = await new Promise<Blob>((resolve, reject) => {
                canvas.toBlob((b) => (b ? resolve(b) : reject(new Error('Failed to create blob'))), type, quality);
            });
            const croppedFile = new File([blob], cur.currentFile.name, { type, lastModified: cur.currentFile.lastModified });
            const nextCropped = [...cur.croppedFiles, croppedFile];

            if (cur.pendingImages.length > 0) {
                const [next, ...rest] = cur.pendingImages;
                if (cur.currentSrc) URL.revokeObjectURL(cur.currentSrc);
                cropState.value = { ...cur, currentFile: next!, currentSrc: URL.createObjectURL(next!), pendingImages: rest, croppedFiles: nextCropped };
                return;
            }

            closeCropperAndReset();
            dispatchUpload([...nextCropped, ...cur.nonImageFiles], cur.isReplaceOperation);
        } catch (error) {
            onCropError?.(error as Error);
        }
    }

    function handleCropCancel() {
        closeCropperAndReset();
    }

    function startXhr(item: FileItem) {
        if (!item.fileInstance) return;
        const args: CustomRequestArgs = {
            file: item.fileInstance,
            fileName: fileName ?? name,
            data: resolveData(data, item),
            headers: resolveHeaders(headers, item),
            action,
            withCredentials,
            onProgress: (percent) => {
                const result = foundation.handleProgress(item.uid, percent, isControlled);
                onProgress?.(percent, item);
                if (result) emitChange(result.fileList);
            },
            onSuccess: (response) => {
                const afterResult = afterUpload?.({ response, file: item, fileList: untrack(() => state.value.fileList) }) ?? undefined;
                const result = foundation.handleSuccess(item.uid, response, isControlled, afterResult as any);
                onSuccess?.(response, item);
                if (result) emitChange(result.fileList);
            },
            onError: (message) => {
                const result = foundation.handleError(item.uid, message, isControlled);
                onError?.(message, item);
                if (result) emitChange(result.fileList);
            },
        };
        if (customRequest) customRequest(args);
        else xhrUpload(args, locale.value, timeout);
    }

    async function maybeStartUpload(item: FileItem) {
        if (item.status !== 'uploading') return;
        if (beforeUpload && item.fileInstance) {
            const raw = await beforeUpload(item.fileInstance, item);
            const result = foundation.resolveBeforeUploadResult(raw);
            const applied = foundation.applyBeforeUploadResult(item.uid, result, isControlled);
            if (applied) emitChange(applied.fileList);
            if (!applied || applied.item.status !== 'uploading') return;
            startXhr(applied.item);
            return;
        }
        startXhr(item);
    }

    function manualUpload() {
        const pending = untrack(() => state.value.fileList).filter((item) => item.status === 'wait');
        for (const item of pending) {
            const applied = foundation.markUploading(item.uid, isControlled);
            if (!applied) continue;
            emitChange(applied.fileList);
            maybeStartUpload(applied.item);
        }
    }

    function handleFilesSelected(files: File[], index?: number) {
        if (disabled.value || files.length === 0) return;
        onFileChange?.(files);
        const { matched, rejected } = foundation.filterByAccept(files);
        if (rejected.length > 0) onAcceptInvalid?.(rejected);
        if (matched.length === 0) return;
        const result = foundation.addFiles(matched, isControlled, transformFile);
        if (result.exceeded.length > 0) onExceed?.(files);
        if (index !== undefined && result.added.length > 0) {
            // insert(files, index)：把本次新增项从末尾挪到指定位置
            const addedUids = new Set(result.added.map((item) => item.uid));
            const rest = result.fileList.filter((item) => !addedUids.has(item.uid));
            const at = Math.max(0, Math.min(index, rest.length));
            result.fileList = [...rest.slice(0, at), ...result.added, ...rest.slice(at)];
            if (!isControlled) foundation.syncFileList(result.fileList);
        }
        emitChange(result.fileList);
        for (const invalid of result.sizeInvalid) onSizeError?.(invalid, result.fileList);
        for (const item of result.added) {
            if (item.status === 'uploading') maybeStartUpload(item);
        }
    }

    async function handleFilesSelectedMaybeCrop(files: File[]) {
        if (disabled.value || files.length === 0) return;
        const cropped = await maybeStartCrop(files, false);
        if (!cropped) handleFilesSelected(files);
    }

    function applyReplace(file: File) {
        if (!replaceTargetUid) return;
        const result = foundation.replace(replaceTargetUid, file, isControlled);
        replaceTargetUid = null;
        if (result) emitChange(result.fileList);
        if (result && result.replaced.status === 'uploading') maybeStartUpload(result.replaced);
    }

    function handleInputChange(event: Event) {
        const input = event.target as HTMLInputElement;
        const files = input.files ? Array.from(input.files) : [];
        handleFilesSelectedMaybeCrop(files);
        input.value = '';
    }

    async function handleReplaceInputChange(event: Event) {
        const input = event.target as HTMLInputElement;
        const file = input.files?.[0];
        input.value = '';
        if (!file || !replaceTargetUid) return;
        const cropped = await maybeStartCrop([file], true);
        if (!cropped) applyReplace(file);
    }

    function openFileDialog() {
        if (disabled.value) return;
        if (onOpenFileDialog) onOpenFileDialog();
        inputNode?.click();
    }

    function handleTriggerKeyDown(event: KeyboardEvent) {
        if (event.key !== 'Enter' && event.key !== ' ') return;
        event.preventDefault();
        openFileDialog();
    }

    function handleDragEnter(event: DragEvent) {
        event.preventDefault();
        if (disabled.value) return;
        foundation.setDragAreaStatus('legal');
    }

    function handleDragOver(event: DragEvent) {
        event.preventDefault();
    }

    function handleDragLeave(event: DragEvent) {
        event.preventDefault();
        foundation.setDragAreaStatus('default');
    }

    function handleDrop(event: DragEvent) {
        event.preventDefault();
        foundation.setDragAreaStatus('default');
        if (disabled.value) return;
        const files = event.dataTransfer?.files ? Array.from(event.dataTransfer.files) : [];
        onDrop?.(event, files, untrack(() => state.value.fileList));
        handleFilesSelectedMaybeCrop(files);
    }

    async function handleRemove(item: FileItem) {
        if (beforeRemove) {
            const allowed = await beforeRemove(item, untrack(() => state.value.fileList));
            if (allowed === false) return;
        }
        const nextList = foundation.remove(item.uid, isControlled);
        onRemove?.(item, nextList);
        emitChange(nextList);
    }

    async function handleClear() {
        const currentList = untrack(() => state.value.fileList);
        if (beforeClear) {
            const allowed = await beforeClear(currentList);
            if (allowed === false) return;
        }
        const nextList = foundation.clear(isControlled);
        if (onClear) onClear();
        emitChange(nextList);
    }

    if (getUploadApi) {
        getUploadApi({
            insert: (files: File[], index?: number) => { handleFilesSelected(Array.from(files), index); },
            upload: manualUpload,
            openFileDialog,
            remove: (file: FileItem) => { void handleRemove(file); },
        });
    }

    function handleRetryClick(item: FileItem) {
        const result = foundation.retry(item.uid, isControlled);
        onRetry?.(item);
        if (result) emitChange(result.fileList);
        maybeStartUpload({ ...item, status: 'uploading', percent: 0 });
    }

    function handleReplaceClick(item: FileItem) {
        replaceTargetUid = item.uid;
        replaceInputNode?.click();
    }

    function handlePreviewClick(item: FileItem) {
        onPreviewClick?.(item);
    }

    effect(() => {
        if (!addOnPasting) return;
        const handlePaste = (event: ClipboardEvent) => {
            if (untrack(() => disabled.value)) return;
            const items = event.clipboardData?.items;
            if (!items) return;
            const files: File[] = [];
            for (const clipItem of Array.from(items)) {
                if (clipItem.kind !== 'file') continue;
                const file = clipItem.getAsFile();
                if (file) files.push(file);
            }
            if (files.length === 0) return;
            handleFilesSelectedMaybeCrop(files);
        };
        document.body.addEventListener('paste', handlePaste as EventListener);
        return () => document.body.removeEventListener('paste', handlePaste as EventListener);
    });

    const classes = track<string>(() =>
        ['lotus-upload', `lotus-upload-validate-${validateStatus.value}`, disabled.value ? 'lotus-upload-disabled' : '', className ?? ''].filter(Boolean).join(' '),
    );

    const dragAreaClasses = track<string>(() =>
        ['lotus-upload-drag-area', `lotus-upload-drag-area-${state.value.dragAreaStatus}`].filter(Boolean).join(' '),
    );

    <>
        <div class={classes.value} style={style} aria-label={ariaLabel}>
            <input
                type="file"
                class="lotus-upload-input"
                accept={accept}
                multiple={multiple}
                disabled={disabled.value}
                capture={capture === true ? true : capture || undefined}
                tabIndex={-1}
                onChange={handleInputChange}
                ref={(node: HTMLInputElement) => {
                    inputNode = node;
                    if (directory) {
                        node.setAttribute('webkitdirectory', '');
                        node.setAttribute('directory', '');
                    }
                }}
            />
            <input
                type="file"
                class="lotus-upload-input"
                accept={accept}
                disabled={disabled.value}
                tabIndex={-1}
                onChange={handleReplaceInputChange}
                ref={(node: HTMLInputElement) => { replaceInputNode = node; }}
            />

            @if (promptPosition === 'left' && prompt) {
                <div class="lotus-upload-prompt lotus-upload-prompt-left">{prompt}</div>
            }

            <div class="lotus-upload-trigger-row">
                @if (draggable) {
                    <div
                        class={dragAreaClasses.value}
                        role="button"
                        tabIndex={disabled.value ? -1 : 0}
                        aria-label={ariaLabel ?? locale.value.Upload.dragAreaLabel}
                        aria-disabled={disabled.value}
                        onClick={openFileDialog}
                        onKeyDown={handleTriggerKeyDown}
                        onDragEnter={handleDragEnter}
                        onDragOver={handleDragOver}
                        onDragLeave={handleDragLeave}
                        onDrop={handleDrop}
                    >
                        @if (children) {
                            <span style="display:contents">{children}</span>
                        } @else {
                            <>
                            <div class="lotus-upload-drag-icon">
                                @if (dragIcon) {
                                    <span style="display:contents">{dragIcon}</span>
                                } @else {
                                    <IconUpload />
                                }
                            </div>
                            <div class="lotus-upload-drag-main-text">{dragMainText ?? locale.value.Upload.dragMainText}</div>
                            @if (dragSubText) {
                                <div class="lotus-upload-drag-sub-text">{dragSubText}</div>
                            }
                            </>
                        }
                    </div>
                } @else if (children) {
                    // 自定义触发内容：外层只做点击容器（内部按钮的点击冒泡到这里打开选择框），
                    // 不再声明 role=button 也不可聚焦，避免按钮套按钮；键盘操作由内部可交互元素负责
                    <div class="lotus-upload-trigger lotus-upload-trigger-custom" onClick={openFileDialog}>
                        <span style="display:contents">{children}</span>
                    </div>
                } @else {
                    <div
                        class="lotus-upload-trigger"
                        role="button"
                        tabIndex={disabled.value ? -1 : 0}
                        aria-label={ariaLabel ?? locale.value.Upload.uploadButton}
                        aria-disabled={disabled.value}
                        onClick={openFileDialog}
                        onKeyDown={handleTriggerKeyDown}
                    >
                        <IconUpload />
                        <span>{locale.value.Upload.uploadButton}</span>
                    </div>
                }
                @if (promptPosition === 'right' && prompt) {
                    <div class="lotus-upload-prompt lotus-upload-prompt-right">{prompt}</div>
                }
            </div>

            @if (promptPosition === 'bottom' && prompt) {
                <div class="lotus-upload-prompt lotus-upload-prompt-bottom">{prompt}</div>
            }

            @if (validateStatus.value === 'error' && validateMessage) {
                <div class="lotus-upload-validate-message">{validateMessage}</div>
            }

            @if (showUploadList && listType !== 'none' && state.value.fileList.length > 0) {
                <>
                <div class="lotus-upload-file-list-header">
                    @if (typeof fileListTitle === 'function') {
                        <span style="display:contents">{fileListTitle({ fileList: state.value.fileList, onClear: handleClear, clearText: locale.value.Upload.clear })}</span>
                    } @else {
                        <>
                        <span class="lotus-upload-file-list-title">{fileListTitle ?? locale.value.Upload.fileListLabel}</span>
                        @if (showClear) {
                            <IconButton
                                icon={<IconClose />}
                                theme="borderless"
                                type="tertiary"
                                size="small"
                                disabled={disabled}
                                aria-label={locale.value.Upload.clear}
                                onClick={handleClear}
                            />
                        }
                        </>
                    }
                </div>
                <div class={['lotus-upload-file-list', `lotus-upload-file-list-${listType}`].join(' ')} role="list" aria-label={locale.value.Upload.fileListLabel}>
                    @for (const item of state.value.fileList; index fi; key item.uid) {
                        <UploadFileCard
                            role="listitem"
                            item={track(() => item)}
                            index={track(() => fi)}
                            listType={listType}
                            showRetry={showRetry}
                            showReplace={showReplace}
                            showTooltip={showTooltip}
                            showPicInfo={showPicInfo}
                            picWidth={picWidth}
                            picHeight={picHeight}
                            style={itemStyle}
                            hotSpotLocation={hotSpotLocation}
                            disabled={disabled}
                            renderFileItem={renderFileItem}
                            previewFile={previewFile}
                            renderThumbnail={renderThumbnail}
                            renderPicPreviewIcon={renderPicPreviewIcon}
                            renderPicClose={renderPicClose}
                            renderPicInfo={renderPicInfo}
                            renderFileOperation={renderFileOperation}
                            onRemove={handleRemove}
                            onRetry={handleRetryClick}
                            onReplace={handleReplaceClick}
                            onPreviewClick={handlePreviewClick}
                        />
                    }
                </div>
                </>
            }
        </div>

        @if (crop) {
            <Modal
                {...(cropModalProps ?? {})}
                width={cropModalProps?.width ?? 600}
                height={cropModalProps?.height ?? '500px'}
                title={cropModalProps?.title ?? (typeof crop === 'object' ? crop.modalTitle : undefined) ?? locale.value.Upload.cropTitle}
                visible={track(() => cropState.value.visible)}
                onOk={handleCropOk}
                onCancel={handleCropCancel}
                okText={cropModalProps?.okText ?? (typeof crop === 'object' ? crop.modalOkText : undefined) ?? locale.value.Upload.cropOk}
                cancelText={cropModalProps?.cancelText ?? (typeof crop === 'object' ? crop.modalCancelText : undefined) ?? locale.value.Upload.cropCancel}
                bodyStyle={{ height: '400px', ...(cropModalProps?.bodyStyle ?? {}) }}
            >
                @if (cropState.value.currentSrc) {
                    <Cropper
                        src={track(() => cropState.value.currentSrc)}
                        shape={typeof crop === 'object' ? crop.shape : undefined}
                        aspectRatio={typeof crop === 'object' ? crop.aspectRatio : undefined}
                        minZoom={typeof crop === 'object' ? crop.minZoom : undefined}
                        maxZoom={typeof crop === 'object' ? crop.maxZoom : undefined}
                        zoomStep={typeof crop === 'object' ? crop.zoomStep : undefined}
                        fill={typeof crop === 'object' ? crop.fill : undefined}
                        style={{ width: '100%', height: '100%' }}
                        getCropperApi={(api) => { cropperGetCanvas = api.getCropperCanvas; }}
                    />
                }
            </Modal>
        }

        <style>
            .lotus-upload {
                display: flex;
                flex-direction: column;
                gap: 12px;
            }

            .lotus-upload-input {
                display: none;
            }

            .lotus-upload-trigger-row {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .lotus-upload-prompt {
                font-size: var(--lotus-font-label-size);
                color: var(--lotus-color-text-2);
            }

            .lotus-upload-validate-error .lotus-upload-trigger,
            .lotus-upload-validate-error .lotus-upload-drag-area {
                border-color: var(--lotus-color-danger, #d94711);
            }

            .lotus-upload-validate-message {
                font-size: var(--lotus-font-label-size);
                color: var(--lotus-color-danger, #d94711);
            }

            .lotus-upload-file-list-header {
                display: flex;
                align-items: center;
                justify-content: space-between;
            }

            .lotus-upload-file-list-title {
                font-size: var(--lotus-font-label-size);
                color: var(--lotus-color-text-2);
            }

            .lotus-upload-trigger {
                display: inline-flex;
                align-items: center;
                gap: 6px;
                width: fit-content;
                padding: 6px 16px;
                border: 1px solid var(--lotus-color-border);
                border-radius: var(--lotus-border-radius-small, 4px);
                background: var(--lotus-color-bg-1);
                color: var(--lotus-color-text-0);
                cursor: pointer;
            }

            .lotus-upload-trigger:hover {
                border-color: var(--lotus-color-primary);
                color: var(--lotus-color-primary);
            }

            /* 自定义 children 时触发区只是容器，不加边框与内边距（对齐 Semi upload-add） */
            .lotus-upload-trigger-custom,
            .lotus-upload-trigger-custom:hover {
                padding: 0;
                border: none;
                background: transparent;
                color: inherit;
            }

            .lotus-upload-drag-area {
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                gap: 4px;
                padding: 24px;
                border: 1px dashed var(--lotus-color-border);
                border-radius: var(--lotus-border-radius-small, 4px);
                background: var(--lotus-color-fill-0);
                cursor: pointer;
                text-align: center;
            }

            .lotus-upload-drag-area-legal {
                border-color: var(--lotus-color-primary);
                background: var(--lotus-color-primary-light, rgba(0, 100, 250, 0.05));
            }

            .lotus-upload-drag-icon {
                font-size: 32px;
                color: var(--lotus-color-text-2);
            }

            .lotus-upload-drag-main-text {
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-0);
            }

            .lotus-upload-drag-sub-text {
                font-size: var(--lotus-font-label-size);
                color: var(--lotus-color-text-2);
            }

            .lotus-upload-file-list {
                display: flex;
                flex-direction: column;
                gap: 8px;
            }

            .lotus-upload-file-list-picture {
                flex-direction: row;
                flex-wrap: wrap;
            }

            .lotus-upload-disabled {
                opacity: 0.6;
                pointer-events: none;
            }
        </style>
    </>
}
