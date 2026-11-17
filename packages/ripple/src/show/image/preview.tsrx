import { track, effect, untrack } from 'ripple';

import { PreviewInner, type PreviewBaseProps } from './preview-inner.tsrx';
import { ImagePreviewContext, type ImagePreviewContextValue } from './image-preview-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface ImagePreviewProps extends PreviewBaseProps {
    /** 组内的 Image；点击任意一张打开预览并可在组内切换。 */
    children?: any;
    /** 预览图片地址；与 children 里的 Image 合并，src 在前。 */
    src?: MaybeTracked<string | string[]>;
    /** 受控显隐。需要持续响应外部状态时传 `track()` 容器本身。 */
    visible?: MaybeTracked<boolean>;
    defaultVisible?: boolean;
    /** 受控的当前图片下标。 */
    currentIndex?: MaybeTracked<number>;
    defaultCurrentIndex?: number;
    /** src 传入的图片在预览层顶部显示的标题（组内 Image 的标题取各自 preview.previewTitle）。 */
    previewTitle?: any;
    /** 组内图片是否懒加载。 */
    lazyLoad?: boolean;
    /** 懒加载的 IntersectionObserver rootMargin。 */
    lazyLoadMargin?: string;
    onVisibleChange?: (visible: boolean) => void;
    onChange?: (index: number) => void;
    /** 包裹组内图片的容器 class 与样式。 */
    class?: string;
    style?: Record<string, any>;
}

let previewGroupIdCounter = 0;

/**
 * 图片预览（对齐 Semi ImagePreview）：既可以包住多张 Image 组成预览组，也可以只传 src 单独使用。
 */
export function ImagePreview(props: ImagePreviewProps) @{
    const {
        children,
        src,
        visible: visibleProp,
        defaultVisible = false,
        currentIndex: currentIndexProp,
        defaultCurrentIndex = 0,
        previewTitle,
        lazyLoad = true,
        lazyLoadMargin = '0px 100px 100px 0px',
        onVisibleChange,
        onChange,
        class: className,
        style,
        ...previewProps
    } = props;
    const visibleControlled = visibleProp !== undefined;
    const indexControlled = currentIndexProp !== undefined;
    const innerVisible = track<boolean>(defaultVisible);
    const innerIndex = track<number>(defaultCurrentIndex);
    const isVisible = track<boolean>(() => (visibleControlled ? !!resolveProp(visibleProp) : innerVisible.value));
    const activeIndex = track<number>(() => (indexControlled ? resolveProp(currentIndexProp) ?? 0 : innerIndex.value));

    const registered = track<Array<{ src: string; title?: any }>>([]);
    const srcList = track<string[]>(() => {
        const external = resolveProp(src);
        const head = Array.isArray(external) ? external : typeof external === 'string' ? [external] : [];
        return [...head, ...registered.value.map((item) => item.src)];
    });
    const titles = track<any[]>(() => {
        const external = resolveProp(src);
        const headLength = Array.isArray(external) ? external.length : typeof external === 'string' ? 1 : 0;
        const head = new Array(headLength).fill(previewTitle);
        return [...head, ...registered.value.map((item) => item.title)];
    });

    function headLength(): number {
        const external = untrack(() => resolveProp(src));
        return Array.isArray(external) ? external.length : typeof external === 'string' ? 1 : 0;
    }

    function register(itemSrc: string, title?: any): number {
        const list = untrack(() => registered.value);
        const existing = list.findIndex((item) => item.src === itemSrc);
        if (existing !== -1) return headLength() + existing;
        registered.value = [...list, { src: itemSrc, title }];
        return headLength() + list.length;
    }

    function setVisible(next: boolean) {
        if (!visibleControlled) innerVisible.value = next;
        if (onVisibleChange) onVisibleChange(next);
    }

    function setIndex(index: number) {
        if (!indexControlled) innerIndex.value = index;
        if (onChange) onChange(index);
    }

    function openAt(index: number) {
        setIndex(index);
        setVisible(true);
    }

    // 懒加载：组内 img 进入容器可视区域（含 rootMargin）后才把 data-src 设为 src
    const groupId = `lotus-image-preview-group-${++previewGroupIdCounter}`;
    let groupNode: HTMLElement | null = null;
    let observer: IntersectionObserver | null = null;
    const pending = new Set<HTMLImageElement>();
    function ensureObserver(): IntersectionObserver | null {
        if (observer || typeof IntersectionObserver === 'undefined') return observer;
        observer = new IntersectionObserver((entries) => {
            for (const entry of entries) {
                const img = entry.target as HTMLImageElement;
                const dataSrc = img.dataset.src;
                if (entry.isIntersecting && dataSrc) {
                    img.src = dataSrc;
                    img.removeAttribute('data-src');
                    observer?.unobserve(img);
                    pending.delete(img);
                }
            }
        }, { root: groupNode, rootMargin: lazyLoadMargin });
        for (const img of pending) observer.observe(img);
        return observer;
    }
    function observe(img: HTMLImageElement): () => void {
        pending.add(img);
        if (groupNode) ensureObserver()?.observe(img);
        return () => {
            pending.delete(img);
            observer?.unobserve(img);
        };
    }
    effect(() => () => { observer?.disconnect(); observer = null; });

    const contextTracked = track<ImagePreviewContextValue>(() => ({ register, openAt, lazyLoad, observe }));
    ImagePreviewContext.set(contextTracked);

    <>
        <div
            id={groupId}
            class={['lotus-image-preview-group', className ?? ''].filter(Boolean).join(' ')}
            style={style}
            ref={(node: HTMLElement) => { groupNode = node; if (lazyLoad) ensureObserver(); }}
        >
            {children}
        </div>

        <PreviewInner
            {...previewProps}
            srcList={srcList}
            titles={titles}
            currentIndex={activeIndex}
            visible={isVisible}
            onVisibleChange={setVisible}
            onIndexChange={setIndex}
        />
    </>
}
