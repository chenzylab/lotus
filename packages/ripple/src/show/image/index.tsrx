import { track, effect, untrack } from 'ripple';
import { ImageFoundation, type ImageState } from '@lotus/foundation/show/image';
import { SkeletonImage } from '../../feedback/skeleton/index.tsrx';
import { IconUploadError } from '@lotus/icons';
import { PreviewInner, type PreviewBaseProps } from './preview-inner.tsrx';
import { ImagePreviewContext } from './image-preview-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';
import { toCssSize } from '../../_shared/css-size.js';

/** Image 的 preview 对象：在预览层配置之外，可单独指定预览地址、标题与受控显隐。 */
export interface ImagePreviewOptions extends PreviewBaseProps {
    /** 预览大图地址，默认与缩略图相同。 */
    src?: string;
    previewTitle?: any;
    visible?: MaybeTracked<boolean>;
    onVisibleChange?: (visible: boolean) => void;
}

export interface ImageProps {
    /** 图片地址随外部状态切换时须传 `track()` 容器本身，才能触发重新加载与
     * loading/error 状态重置（见 feedback_ripple_tracked_prop_must_pass_container）。 */
    src?: MaybeTracked<string>;
    alt?: string;
    width?: string | number;
    height?: string | number;
    fallback?: string | any;
    placeholder?: any;
    /** 是否可点击预览；传对象时作为预览配置。 */
    preview?: boolean | ImagePreviewOptions;
    crossOrigin?: 'anonymous' | 'use-credentials';
    /** 自定义下载文件名（在 ImagePreview 组内时以组的配置为准）。 */
    setDownloadName?: (src: string) => string;
    onLoad?: (event: Event) => void;
    onError?: (event: Event) => void;
    onClick?: (event: MouseEvent) => void;
    /** 内部 img 的 class 与样式。 */
    imgCls?: string;
    imgStyle?: Record<string, any>;
    style?: Record<string, any>;
    class?: string;
    'aria-label'?: string;
}

export function Image({
    src,
    alt,
    width,
    height,
    fallback,
    placeholder,
    preview = true,
    crossOrigin,
    setDownloadName,
    onLoad,
    onError,
    onClick,
    imgCls,
    imgStyle,
    style,
    class: className,
    'aria-label': ariaLabel,
}: ImageProps) @{
    const srcValue = track<string | undefined>(() => resolveProp(src));
    const state = track<ImageState>({ loadStatus: 'loading' });
    const previewOptions: ImagePreviewOptions = typeof preview === 'object' && preview ? preview : {};
    const { src: previewSrcOption, previewTitle, visible: previewVisibleProp, onVisibleChange: onPreviewVisibleChange, ...previewInnerProps } = previewOptions;
    const previewControlled = previewVisibleProp !== undefined;
    const innerPreviewVisible = track<boolean>(false);
    const previewVisible = track<boolean>(() => (previewControlled ? !!resolveProp(previewVisibleProp) : innerPreviewVisible.value));

    const foundation = new ImageFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });

    const contextTracked = ImagePreviewContext.get();
    const groupIndex = track<number | null>(null);
    const lazy = !!contextTracked && untrack(() => contextTracked.value.lazyLoad);

    effect(() => {
        if (!contextTracked || !preview) return;
        const s = srcValue.value ?? '';
        const index = untrack(() => contextTracked.value.register(previewSrcOption ?? s, previewTitle));
        untrack(() => { groupIndex.value = index; });
    });

    effect(() => {
        void srcValue.value;
        untrack(() => foundation.resetForNewSrc());
    });

    function handleLoad(event: Event) {
        foundation.handleLoad();
        if (onLoad) onLoad(event);
    }

    function handleError(event: Event) {
        foundation.handleError();
        if (onError) onError(event);
    }

    function setPreviewVisible(next: boolean) {
        if (onPreviewVisibleChange) onPreviewVisibleChange(next);
        if (!previewControlled) innerPreviewVisible.value = next;
    }

    // 对齐 Semi：加载成功后才能预览；在 ImagePreview 组内时打开组的预览层
    function handleClick(event: MouseEvent) {
        if (onClick) onClick(event);
        if (!preview || untrack(() => state.value.loadStatus) !== 'success') return;
        const ctx = untrack(() => contextTracked);
        if (ctx) {
            ctx.value.openAt(untrack(() => groupIndex.value) ?? 0);
            return;
        }
        setPreviewVisible(true);
    }

    function handleImgRef(node: HTMLImageElement | null) {
        if (!node || !lazy || !contextTracked) return;
        return untrack(() => contextTracked.value.observe(node));
    }

    const classes = track<string>(() => ['lotus-image', className ?? ''].filter(Boolean).join(' '));
    const imgClasses = track<string>(() =>
        [
            'lotus-image-img',
            preview && state.value.loadStatus === 'success' ? 'lotus-image-img-preview' : '',
            state.value.loadStatus === 'error' ? 'lotus-image-img-error' : '',
            state.value.loadStatus === 'success' ? '' : 'lotus-image-img-hidden',
            imgCls ?? '',
        ].filter(Boolean).join(' '),
    );

    const wrapperStyle = track<Record<string, any>>(() => ({ ...style, width: toCssSize(width), height: toCssSize(height) }));
    const isFallbackString = track<boolean>(() => typeof fallback === 'string');

    <>
        <div class={classes.value} style={wrapperStyle.value} role={ariaLabel ? 'group' : undefined} aria-label={ariaLabel} onClick={handleClick}>
            @if (state.value.loadStatus === 'loading') {
                <div class="lotus-image-overlay">
                    @if (placeholder !== undefined) {
                        <>{placeholder}</>
                    }
                    @if (placeholder === undefined) {
                        <SkeletonImage style={{ width: '100%', height: '100%' }} />
                    }
                </div>
            }
            @if (state.value.loadStatus === 'error' && fallback !== undefined) {
                <div class="lotus-image-overlay">
                    @if (isFallbackString.value) {
                        <img class="lotus-image-img" src={fallback} alt={alt ?? ''} />
                    }
                    @if (!isFallbackString.value) {
                        <>{fallback}</>
                    }
                </div>
            }
            @if (state.value.loadStatus === 'error' && fallback === undefined) {
                <div class="lotus-image-overlay lotus-image-error">
                    <IconUploadError />
                </div>
            }
            <img
                class={imgClasses.value}
                src={lazy ? undefined : srcValue.value}
                data-src={srcValue.value}
                alt={alt ?? ''}
                style={imgStyle}
                crossOrigin={crossOrigin}
                ref={handleImgRef}
                onLoad={handleLoad}
                onError={handleError}
            />
        </div>

        @if (!contextTracked && preview) {
            <PreviewInner
                {...previewInnerProps}
                crossOrigin={crossOrigin ?? previewInnerProps.crossOrigin}
                setDownloadName={setDownloadName ?? previewInnerProps.setDownloadName}
                srcList={track(() => [previewSrcOption ?? srcValue.value ?? ''])}
                titles={[previewTitle]}
                currentIndex={0}
                visible={previewVisible}
                onVisibleChange={setPreviewVisible}
                onIndexChange={() => {}}
            />
        }

        <style>
            .lotus-image {
                position: relative;
                display: inline-block;
                overflow: hidden;
                background: var(--lotus-color-fill-0);
                border-radius: var(--lotus-border-radius-small);
            }

            .lotus-image-img-preview {
                cursor: zoom-in;
            }

            .lotus-image-img {
                display: block;
                width: 100%;
                height: 100%;
                object-fit: cover;
            }

            .lotus-image-img-hidden {
                position: absolute;
                inset: 0;
                opacity: 0;
                pointer-events: none;
            }

            .lotus-image-overlay {
                width: 100%;
                height: 100%;
                min-width: 48px;
                min-height: 48px;
            }

            .lotus-image-error {
                display: flex;
                align-items: center;
                justify-content: center;
                color: var(--lotus-color-text-2);
                font-size: 24px;
            }
        </style>
    </>
}
