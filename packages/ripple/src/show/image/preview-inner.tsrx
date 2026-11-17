import { track, effect, untrack, Portal } from 'ripple';

import {
    PreviewFoundation,
    initialPreviewState,
    getPreloadList,
    getDownloadName,
    type PreviewState,
    type PreviewRatio,
} from '@lotus/foundation/show/image';
import {
    IconClose,
    IconPlus,
    IconMinus,
    IconRotate,
    IconDownload,
    IconChevronLeft,
    IconChevronRight,
    IconArrowLeft,
    IconArrowRight,
    IconWindowAdaptionStroked,
    IconRealSizeStroked,
} from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';
import { Tooltip } from '../tooltip/index.tsrx';
import { Slider } from '../../input/slider/index.tsrx';
import { Spin } from '../../feedback/spin/index.tsrx';

export type { PreviewRatio };

/** renderPreviewMenu 收到的参数（对齐 Semi MenuProps）。 */
export interface PreviewMenuProps {
    min: number;
    max: number;
    step: number;
    curPage: number;
    totalNum: number;
    zoom: number;
    ratio: PreviewRatio;
    disabledPrev: boolean;
    disabledNext: boolean;
    disabledZoomIn: boolean;
    disabledZoomOut: boolean;
    disableDownload: boolean;
    onDownload: () => void;
    onNext: () => void;
    onPrev: () => void;
    onZoomIn: () => void;
    onZoomOut: () => void;
    onRatioClick: () => void;
    onRotateLeft: () => void;
    onRotateRight: () => void;
}

/** ImagePreview 与 Image 的 preview 对象共用的预览配置（对齐 Semi PreviewProps 中与弹层相关的部分）。 */
export interface PreviewBaseProps {
    /** 是否显示右上角关闭按钮。 */
    closable?: boolean;
    /** 点击遮罩空白处（未拖动）是否关闭。 */
    maskClosable?: boolean;
    closeOnEsc?: boolean;
    /** 缩放步长，0.1 表示 10%。 */
    zoomStep?: number;
    minZoom?: number;
    maxZoom?: number;
    /** 每张图首次打开时的缩放比例，之后按适应/原始尺寸计算。 */
    initialZoom?: number;
    /** 是否首尾循环切换。 */
    infinite?: boolean;
    /** 底部操作按钮是否显示 Tooltip。 */
    showTooltip?: boolean;
    prevTip?: string;
    nextTip?: string;
    zoomInTip?: string;
    zoomOutTip?: string;
    rotateTip?: string;
    downloadTip?: string;
    adaptiveTip?: string;
    originTip?: string;
    /** 打开后是否预加载相邻图片。 */
    preLoad?: boolean;
    /** 预加载当前图片前后各几张。 */
    preLoadGap?: number;
    /** 鼠标在图片区域静止多久（ms）后隐藏顶部/底部操作区。 */
    viewerVisibleDelay?: number;
    /** 禁用下载：下载按钮置灰，图片右键菜单被阻止。 */
    disableDownload?: boolean;
    zIndex?: number;
    crossOrigin?: 'anonymous' | 'use-credentials';
    /** 预览层的 class 与样式。 */
    previewCls?: string;
    previewStyle?: Record<string, any>;
    renderLeftIcon?: any | ((index: number) => any);
    renderRightIcon?: any | ((index: number) => any);
    renderCloseIcon?: any | (() => any);
    /** 自定义顶部标题区，参数为当前图片的标题。 */
    renderHeader?: (title: any) => any;
    /** 自定义底部操作区。 */
    renderPreviewMenu?: (props: PreviewMenuProps) => any;
    /** 预览层挂载容器，默认 document.body；指定后不锁定 body 滚动。 */
    getPopupContainer?: () => HTMLElement;
    onClose?: () => void;
    onZoomIn?: (zoom: number) => void;
    onZoomOut?: (zoom: number) => void;
    onPrev?: (index: number) => void;
    onNext?: (index: number) => void;
    onRatioChange?: (type: PreviewRatio) => void;
    onRotateLeft?: (angle: number) => void;
    onDownload?: (src: string, index: number) => void;
    onDownloadError?: (src: string) => void;
    /** 自定义下载文件名。 */
    setDownloadName?: (src: string) => string;
}

interface PreviewInnerProps extends PreviewBaseProps {
    srcList: MaybeTracked<string[]>;
    currentIndex: MaybeTracked<number>;
    visible: MaybeTracked<boolean>;
    titles?: MaybeTracked<any[]>;
    /** 请求关闭/打开，宿主据此更新显隐。 */
    onVisibleChange: (visible: boolean) => void;
    /** 请求切换到指定下标，宿主据此更新 currentIndex。 */
    onIndexChange: (index: number) => void;
}

export function PreviewInner({
    srcList,
    currentIndex,
    visible,
    titles,
    onVisibleChange,
    onIndexChange,
    closable = true,
    maskClosable = true,
    closeOnEsc = true,
    zoomStep = 0.1,
    minZoom = 0.1,
    maxZoom = 5,
    initialZoom,
    infinite = false,
    showTooltip = false,
    prevTip,
    nextTip,
    zoomInTip,
    zoomOutTip,
    rotateTip,
    downloadTip,
    adaptiveTip,
    originTip,
    preLoad = true,
    preLoadGap = 2,
    viewerVisibleDelay = 10000,
    disableDownload = false,
    zIndex = 1070,
    crossOrigin,
    previewCls,
    previewStyle,
    renderLeftIcon,
    renderRightIcon,
    renderCloseIcon,
    renderHeader,
    renderPreviewMenu,
    getPopupContainer,
    onClose,
    onZoomIn,
    onZoomOut,
    onPrev,
    onNext,
    onRatioChange,
    onRotateLeft,
    onDownload,
    onDownloadError,
    setDownloadName,
}: PreviewInnerProps) @{
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    const vis = track<boolean>(() => !!resolveProp(visible));
    const idxProp = track<number>(() => resolveProp(currentIndex) ?? 0);
    const list = track<string[]>(() => resolveProp(srcList) ?? []);
    const titleList = track<any[]>(() => resolveProp(titles) ?? []);
    const isRtl = track<boolean>(() => locale.value.dir === 'rtl');

    // 值形式初始化：下面要写入 state（函数形式是只读 Derived）
    const state = track<PreviewState>({ ...initialPreviewState(untrack(() => idxProp.value)) });
    const viewerVisible = track<boolean>(true);
    const isDragging = track<boolean>(false);
    const foundation = new PreviewFoundation(
        {
            getState: () => untrack(() => state.value),
            setState: (patch: Partial<PreviewState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
        },
        { minZoom, maxZoom, zoomStep, initialZoom },
    );

    let wrapperNode: HTMLElement | null = null;
    let imageNode: HTMLImageElement | null = null;
    let headerNode: HTMLElement | null = null;
    let footerNode: HTMLElement | null = null;
    let prevNode: HTMLElement | null = null;
    let nextNode: HTMLElement | null = null;

    // 打开：重置状态、锁定 body 滚动、开始操作区自动隐藏计时
    let preloadAfterOpen = true;
    let lastDirection: 'prev' | 'next' = 'next';
    const loadedSrc = new Set<string>();
    effect(() => {
        if (!vis.value) return;
        untrack(() => {
            foundation.open(idxProp.value);
            preloadAfterOpen = true;
            viewerVisible.value = true;
        });
        restartViewerTimer();
        let restore: (() => void) | null = null;
        if (!getPopupContainer && typeof document !== 'undefined') {
            const body = document.body;
            const prevOverflow = body.style.overflow;
            const prevWidth = body.style.width;
            if (prevOverflow !== 'hidden') {
                const scrollbar = window.innerWidth - document.documentElement.clientWidth;
                body.style.overflow = 'hidden';
                body.style.width = `calc(${prevWidth || '100%'} - ${scrollbar}px)`;
                restore = () => { body.style.overflow = prevOverflow; body.style.width = prevWidth; };
            }
        }
        return () => {
            clearViewerTimer();
            if (restore) restore();
        };
    });

    // 宿主改了 currentIndex：切换图片
    effect(() => {
        const idx = idxProp.value;
        untrack(() => { if (vis.value) foundation.goTo(idx); });
    });

    // Esc 关闭
    effect(() => {
        if (!vis.value || !closeOnEsc) return;
        const handleKeyDown = (event: KeyboardEvent) => {
            if (event.key !== 'Escape') return;
            event.stopPropagation();
            onVisibleChange(false);
            if (onClose) onClose();
        };
        window.addEventListener('keydown', handleKeyDown);
        return () => window.removeEventListener('keydown', handleKeyDown);
    });

    // 拖拽平移：按下图片后跟踪 window 上的移动
    effect(() => {
        if (!isDragging.value) return;
        let last: { x: number; y: number } | null = null;
        const handleMove = (event: MouseEvent) => {
            if (event.buttons !== 1) { isDragging.value = false; return; }
            if (last) foundation.handleDrag(event.clientX - last.x, event.clientY - last.y);
            last = { x: event.clientX, y: event.clientY };
        };
        const handleUp = () => { isDragging.value = false; };
        window.addEventListener('mousemove', handleMove);
        window.addEventListener('mouseup', handleUp);
        return () => {
            window.removeEventListener('mousemove', handleMove);
            window.removeEventListener('mouseup', handleUp);
        };
    });

    // ---- 操作区自动隐藏（对齐 Semi viewerVisibleDelay）----
    let viewerTimer: ReturnType<typeof setTimeout> | null = null;
    function clearViewerTimer() {
        if (viewerTimer) { clearTimeout(viewerTimer); viewerTimer = null; }
    }
    function restartViewerTimer() {
        clearViewerTimer();
        viewerTimer = setTimeout(() => { viewerVisible.value = false; viewerTimer = null; }, viewerVisibleDelay);
    }
    function inOperationArea(target: EventTarget | null): boolean {
        const node = target as Node | null;
        return [headerNode, footerNode, prevNode, nextNode].some((area) => !!area && !!node && area.contains(node));
    }
    let lastMoveAt = 0;
    function handleWrapperMouseMove(event: MouseEvent) {
        const now = Date.now();
        if (now - lastMoveAt < 50) return;
        lastMoveAt = now;
        if (inOperationArea(event.target)) {
            clearViewerTimer();
            return;
        }
        if (!untrack(() => viewerVisible.value)) viewerVisible.value = true;
        restartViewerTimer();
    }

    // ---- 点击遮罩关闭：按下与抬起位移都不超过 5px 且不在操作区（对齐 Semi handleMouseUp）----
    let mouseDownAt = { x: 0, y: 0 };
    function handleWrapperMouseDown(event: MouseEvent) {
        mouseDownAt = { x: event.clientX, y: event.clientY };
    }
    function handleWrapperMouseUp(event: MouseEvent) {
        if (!maskClosable) return;
        if (footerNode?.contains(event.target as Node) || prevNode?.contains(event.target as Node) || nextNode?.contains(event.target as Node)) return;
        if (headerNode?.querySelector('.lotus-image-preview-header-close')?.contains(event.target as Node)) return;
        if (Math.abs(event.clientX - mouseDownAt.x) > 5 || Math.abs(event.clientY - mouseDownAt.y) > 5) return;
        onVisibleChange(false);
    }

    function handleWrapperRef(node: HTMLElement | null) {
        wrapperNode = node;
        if (!node) return;
        // wheel 用非 passive 监听才能 preventDefault，阻止触控板双指缩放整页
        const handleWheel = (event: WheelEvent) => {
            event.preventDefault();
            const point = imageNode && event.target === imageNode ? { offsetX: event.offsetX, offsetY: event.offsetY } : undefined;
            const before = untrack(() => state.value.zoom);
            const next = foundation.handleWheel(event.deltaY, point);
            if (next !== null) notifyZoom(next, before);
        };
        node.addEventListener('wheel', handleWheel, { passive: false });
        return () => node.removeEventListener('wheel', handleWheel);
    }

    function handleContainerRef(node: HTMLElement | null) {
        if (!node) return;
        const measure = () => foundation.handleContainerResize(node.clientWidth, node.clientHeight);
        measure();
        if (typeof ResizeObserver === 'undefined') return;
        const observer = new ResizeObserver(measure);
        observer.observe(node);
        return () => observer.disconnect();
    }

    // ---- 图片加载与预加载 ----
    function preloadImages(srcs: string[]) {
        const queue = srcs.filter((src) => !loadedSrc.has(src));
        if (queue.length === 0) return;
        const img = new Image();
        let i = 0;
        const loadNext = () => {
            i++;
            if (i < queue.length) img.src = queue[i]!;
        };
        img.onload = () => { loadedSrc.add(queue[i]!); loadNext(); };
        img.onerror = loadNext;
        img.src = queue[0]!;
    }
    function runPreload() {
        if (!preLoad || preLoadGap < 1) return;
        const srcs = untrack(() => list.value);
        const idx = untrack(() => state.value.currentIndex);
        if (preloadAfterOpen) {
            preloadAfterOpen = false;
            preloadImages(getPreloadList(srcs, idx, preLoadGap, infinite));
            return;
        }
        // 切换后只按方向再预加载一张（对齐 Semi preloadSingleImage）
        let target = idx + (lastDirection === 'prev' ? -1 : 1) * preLoadGap;
        if (target < 0 || target >= srcs.length) {
            if (!infinite) return;
            target = (target + srcs.length) % srcs.length;
        }
        if (srcs[target]) preloadImages([srcs[target]!]);
    }
    function handleImageLoad(event: Event) {
        const img = event.target as HTMLImageElement;
        loadedSrc.add(img.currentSrc || img.src);
        foundation.handleImageLoaded(img.naturalWidth, img.naturalHeight);
        runPreload();
    }
    function handleImageError() {
        foundation.handleImageError();
        runPreload();
    }
    function handleImageMouseDown(event: MouseEvent) {
        if (event.button !== 0) return;
        if (foundation.canDrag()) isDragging.value = true;
    }
    function handleImageContextMenu(event: MouseEvent) {
        if (disableDownload) {
            event.preventDefault();
            event.stopPropagation();
        }
    }

    // ---- 操作 ----
    const total = track<number>(() => list.value.length);
    const showPrev = track<boolean>(() => total.value > 1 && (infinite || state.value.currentIndex !== 0));
    const showNext = track<boolean>(() => total.value > 1 && (infinite || state.value.currentIndex !== total.value - 1));

    function notifyZoom(next: number, before: number) {
        if (next > before) { if (onZoomIn) onZoomIn(next); } else if (onZoomOut) onZoomOut(next);
    }
    function switchImage(direction: 'prev' | 'next') {
        const n = untrack(() => total.value);
        if (n <= 1) return;
        const cur = untrack(() => state.value.currentIndex);
        const next = (cur + (direction === 'prev' ? -1 : 1) + n) % n;
        lastDirection = direction;
        onIndexChange(next);
        if (direction === 'prev') { if (onPrev) onPrev(next); } else if (onNext) onNext(next);
    }
    function zoomBy(direction: 1 | -1) {
        const before = untrack(() => state.value.zoom);
        const next = direction > 0 ? foundation.zoomIn() : foundation.zoomOut();
        if (next !== null) notifyZoom(next, before);
    }
    let sliderThrottle = 0;
    function handleSliderChange(value: number | [number, number]) {
        const now = Date.now();
        if (now - sliderThrottle < 50) return;
        sliderThrottle = now;
        const before = untrack(() => state.value.zoom);
        const next = foundation.setZoom(Number(((value as number) / 100).toFixed(2)));
        if (next !== null) notifyZoom(next, before);
    }
    function toggleRatio() {
        const type: PreviewRatio = untrack(() => state.value.ratio) === 'adaptation' ? 'realSize' : 'adaptation';
        foundation.setRatio(type);
        if (onRatioChange) onRatioChange(type);
    }
    function rotate(direction: 'left' | 'right') {
        const angle = foundation.rotate(direction);
        if (onRotateLeft) onRotateLeft(angle);
    }
    async function download() {
        if (disableDownload) return;
        const idx = untrack(() => state.value.currentIndex);
        const src = untrack(() => list.value[idx]);
        if (!src) return;
        const name = setDownloadName ? setDownloadName(src) : getDownloadName(src);
        try {
            const response = await fetch(src);
            if (!response.ok) throw new Error(String(response.status));
            // tsrx 0.2.4 会把调用参数里的 await 包进非 async 箭头函数，先取到变量里
            const blob = await response.blob();
            const url = URL.createObjectURL(blob);
            const link = document.createElement('a');
            link.href = url;
            link.download = name;
            link.click();
            URL.revokeObjectURL(url);
        } catch {
            if (onDownloadError) onDownloadError(src);
        }
        if (onDownload) onDownload(src, idx);
    }
    function close() {
        onVisibleChange(false);
        if (onClose) onClose();
    }

    const zoomPercent = track<number>(() => Math.round(state.value.zoom * 100));
    const disabledZoomIn = track<boolean>(() => zoomPercent.value >= Math.round(maxZoom * 100));
    const disabledZoomOut = track<boolean>(() => zoomPercent.value <= Math.round(minZoom * 100));
    const currentSrc = track<string>(() => list.value[state.value.currentIndex] ?? '');
    const currentTitle = track<any>(() => titleList.value[state.value.currentIndex]);
    const hideCls = track<string>(() => (viewerVisible.value ? '' : 'lotus-image-preview-hide'));
    const imageStyle = track<Record<string, any>>(() => ({
        width: `${Math.floor(state.value.originalWidth * state.value.zoom)}px`,
        height: `${Math.floor(state.value.originalHeight * state.value.zoom)}px`,
        transform: `translate(${state.value.translate.x}px, ${state.value.translate.y}px) rotate(${state.value.rotation}deg)`,
        visibility: state.value.loading ? 'hidden' : 'visible',
        cursor: isDragging.value ? 'grabbing' : foundation.canDrag() ? 'grab' : 'default',
    }));
    const menuProps = track<PreviewMenuProps>(() => ({
        min: Math.round(minZoom * 100),
        max: Math.round(maxZoom * 100),
        step: Math.round(zoomStep * 100),
        curPage: state.value.currentIndex + 1,
        totalNum: total.value,
        zoom: zoomPercent.value,
        ratio: state.value.ratio,
        disabledPrev: !showPrev.value,
        disabledNext: !showNext.value,
        disabledZoomIn: disabledZoomIn.value,
        disabledZoomOut: disabledZoomOut.value,
        disableDownload,
        onDownload: download,
        onNext: () => switchImage('next'),
        onPrev: () => switchImage('prev'),
        onZoomIn: () => zoomBy(1),
        onZoomOut: () => zoomBy(-1),
        onRatioClick: toggleRatio,
        onRotateLeft: () => rotate('left'),
        onRotateRight: () => rotate('right'),
    }));
    const rtlIconStyle = track<Record<string, any> | undefined>(() => (isRtl.value ? { transform: 'scaleX(-1)' } : undefined));

    function resolvePortalTarget(): HTMLElement | null {
        if (getPopupContainer) return getPopupContainer();
        return typeof document !== 'undefined' ? document.body : null;
    }

    <>
        @if (vis.value) {
            <Portal target={resolvePortalTarget()}>
                <div
                    class={['lotus-image-preview', getPopupContainer ? 'lotus-image-preview-popup' : '', previewCls ?? ''].filter(Boolean).join(' ')}
                    style={{ zIndex, ...previewStyle }}
                    role="dialog"
                    aria-modal="true"
                    aria-label={typeof currentTitle.value === 'string' ? currentTitle.value : locale.value.Image.preview}
                    dir={isRtl.value ? 'rtl' : undefined}
                    ref={handleWrapperRef}
                    onMouseDown={handleWrapperMouseDown}
                    onMouseUp={handleWrapperMouseUp}
                    onMouseMove={handleWrapperMouseMove}
                >
                    <section class={['lotus-image-preview-header', hideCls.value].filter(Boolean).join(' ')} ref={(node: HTMLElement) => { headerNode = node; }}>
                        <section class="lotus-image-preview-header-title">
                            @if (renderHeader) {
                                <>{renderHeader(currentTitle.value)}</>
                            } @else {
                                <>{currentTitle.value}</>
                            }
                        </section>
                        @if (closable) {
                            <button type="button" class="lotus-image-preview-header-close" aria-label={locale.value.Image.close} onClick={close}>
                                @if (renderCloseIcon) {
                                    <>{typeof renderCloseIcon === 'function' ? renderCloseIcon() : renderCloseIcon}</>
                                } @else {
                                    <IconClose />
                                }
                            </button>
                        }
                    </section>

                    <div class="lotus-image-preview-image" ref={handleContainerRef}>
                        <img
                            class="lotus-image-preview-image-img"
                            src={currentSrc.value}
                            alt={typeof currentTitle.value === 'string' ? currentTitle.value : ''}
                            crossOrigin={crossOrigin}
                            style={imageStyle.value}
                            draggable={false}
                            ref={(node: HTMLImageElement) => { imageNode = node; }}
                            onLoad={handleImageLoad}
                            onError={handleImageError}
                            onMouseDown={handleImageMouseDown}
                            onContextMenu={handleImageContextMenu}
                        />
                        @if (state.value.loading) {
                            <div class="lotus-image-preview-image-spin">
                                <Spin size="large" />
                            </div>
                        }
                    </div>

                    @if (showPrev.value) {
                        <button
                            type="button"
                            class={['lotus-image-preview-icon', 'lotus-image-preview-prev', hideCls.value].filter(Boolean).join(' ')}
                            aria-label={prevTip ?? locale.value.Image.prevTip}
                            ref={(node: HTMLElement) => { prevNode = node; }}
                            onClick={() => switchImage('prev')}
                        >
                            @if (renderLeftIcon) {
                                <>{typeof renderLeftIcon === 'function' ? renderLeftIcon(state.value.currentIndex) : renderLeftIcon}</>
                            } @else {
                                <IconArrowLeft style={rtlIconStyle.value} />
                            }
                        </button>
                    }
                    @if (showNext.value) {
                        <button
                            type="button"
                            class={['lotus-image-preview-icon', 'lotus-image-preview-next', hideCls.value].filter(Boolean).join(' ')}
                            aria-label={nextTip ?? locale.value.Image.nextTip}
                            ref={(node: HTMLElement) => { nextNode = node; }}
                            onClick={() => switchImage('next')}
                        >
                            @if (renderRightIcon) {
                                <>{typeof renderRightIcon === 'function' ? renderRightIcon(state.value.currentIndex) : renderRightIcon}</>
                            } @else {
                                <IconArrowRight style={rtlIconStyle.value} />
                            }
                        </button>
                    }

                    <section
                        class={['lotus-image-preview-footer', 'lotus-image-preview-footer-wrapper', renderPreviewMenu ? '' : 'lotus-image-preview-footer-content', hideCls.value].filter(Boolean).join(' ')}
                        ref={(node: HTMLElement) => { footerNode = node; }}
                    >
                        @if (renderPreviewMenu) {
                            <>{renderPreviewMenu(menuProps.value)}</>
                        } @else {
                            <>
                                <Tooltip content={prevTip ?? locale.value.Image.prevTip} condition={showTooltip} zIndex={zIndex + 1}>
                                    <button type="button" class="lotus-image-preview-footer-btn" aria-label={prevTip ?? locale.value.Image.prevTip} disabled={!showPrev.value} onClick={() => switchImage('prev')}>
                                        <IconChevronLeft style={rtlIconStyle.value} />
                                    </button>
                                </Tooltip>
                                <div class="lotus-image-preview-footer-page">{`${state.value.currentIndex + 1}/${total.value}`}</div>
                                <Tooltip content={nextTip ?? locale.value.Image.nextTip} condition={showTooltip} zIndex={zIndex + 1}>
                                    <button type="button" class="lotus-image-preview-footer-btn" aria-label={nextTip ?? locale.value.Image.nextTip} disabled={!showNext.value} onClick={() => switchImage('next')}>
                                        <IconChevronRight style={rtlIconStyle.value} />
                                    </button>
                                </Tooltip>
                                <span class="lotus-image-preview-footer-divider" aria-hidden="true" />
                                <Tooltip content={zoomOutTip ?? locale.value.Image.zoomOutTip} condition={showTooltip} zIndex={zIndex + 1}>
                                    <button type="button" class="lotus-image-preview-footer-btn" aria-label={zoomOutTip ?? locale.value.Image.zoomOutTip} disabled={disabledZoomOut.value} onClick={() => zoomBy(-1)}>
                                        <IconMinus />
                                    </button>
                                </Tooltip>
                                <div class="lotus-image-preview-footer-slider">
                                    <Slider
                                        value={zoomPercent}
                                        min={Math.round(minZoom * 100)}
                                        max={Math.round(maxZoom * 100)}
                                        step={Math.round(zoomStep * 100)}
                                        tipFormatter={(v: number) => `${v}%`}
                                        tooltipVisible={showTooltip ? undefined : false}
                                        aria-label={locale.value.Image.zoomRatio}
                                        onChange={handleSliderChange}
                                    />
                                </div>
                                <Tooltip content={zoomInTip ?? locale.value.Image.zoomInTip} condition={showTooltip} zIndex={zIndex + 1}>
                                    <button type="button" class="lotus-image-preview-footer-btn" aria-label={zoomInTip ?? locale.value.Image.zoomInTip} disabled={disabledZoomIn.value} onClick={() => zoomBy(1)}>
                                        <IconPlus />
                                    </button>
                                </Tooltip>
                                <span class="lotus-image-preview-footer-divider" aria-hidden="true" />
                                <Tooltip
                                    content={state.value.ratio === 'adaptation' ? (originTip ?? locale.value.Image.originTip) : (adaptiveTip ?? locale.value.Image.adaptiveTip)}
                                    condition={showTooltip}
                                    zIndex={zIndex + 1}
                                >
                                    <button
                                        type="button"
                                        class="lotus-image-preview-footer-btn lotus-image-preview-footer-ratio"
                                        aria-label={state.value.ratio === 'adaptation' ? (originTip ?? locale.value.Image.originTip) : (adaptiveTip ?? locale.value.Image.adaptiveTip)}
                                        onClick={toggleRatio}
                                    >
                                        @if (state.value.ratio === 'adaptation') {
                                            <IconRealSizeStroked />
                                        } @else {
                                            <IconWindowAdaptionStroked />
                                        }
                                    </button>
                                </Tooltip>
                                <Tooltip content={rotateTip ?? locale.value.Image.rotateTip} condition={showTooltip} zIndex={zIndex + 1}>
                                    <button type="button" class="lotus-image-preview-footer-btn lotus-image-preview-footer-gap" aria-label={rotateTip ?? locale.value.Image.rotateTip} onClick={() => rotate('left')}>
                                        <IconRotate />
                                    </button>
                                </Tooltip>
                                <Tooltip content={downloadTip ?? locale.value.Image.downloadTip} condition={showTooltip} zIndex={zIndex + 1}>
                                    <button type="button" class="lotus-image-preview-footer-btn lotus-image-preview-footer-gap" aria-label={downloadTip ?? locale.value.Image.downloadTip} disabled={disableDownload} onClick={download}>
                                        <IconDownload />
                                    </button>
                                </Tooltip>
                            </>
                        }
                    </section>
                </div>
            </Portal>
        }

        <style>
            .lotus-image-preview {
                position: fixed;
                inset: 0;
                overflow: hidden;
                background-color: var(--lotus-color-overlay-bg);
                user-select: none;
            }

            .lotus-image-preview-popup {
                position: absolute;
            }

            .lotus-image-preview-hide {
                opacity: 0;
            }

            .lotus-image-preview-header {
                position: absolute;
                inset-block-start: 0;
                inset-inline: 0;
                z-index: 1;
                display: flex;
                align-items: center;
                justify-content: space-between;
                height: 60px;
                padding: 0 24px;
                color: #fff;
                font-size: var(--lotus-font-body-size);
                transition: opacity 300ms;
                pointer-events: none;
            }

            .lotus-image-preview-header-title {
                flex: 1;
            }

            .lotus-image-preview-header-close {
                display: flex;
                align-items: center;
                justify-content: center;
                width: 30px;
                height: 30px;
                padding: 0;
                border: none;
                border-radius: 50%;
                background: transparent;
                color: inherit;
                font-size: 16px;
                cursor: pointer;
                pointer-events: auto;
            }

            .lotus-image-preview-header-close:hover,
            .lotus-image-preview-header-close:focus-visible {
                background-color: rgba(0, 0, 0, 0.75);
            }

            .lotus-image-preview-image {
                position: relative;
                display: flex;
                align-items: center;
                justify-content: center;
                height: 100%;
            }

            .lotus-image-preview-image-img {
                position: absolute;
                z-index: 0;
                user-select: none;
            }

            .lotus-image-preview-image-spin {
                position: absolute;
                top: 50%;
                left: 50%;
                transform: translate(-50%, -50%);
                color: #ccc;
            }

            .lotus-image-preview-icon {
                position: absolute;
                top: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                width: 40px;
                height: 40px;
                padding: 0;
                border: none;
                border-radius: 50%;
                background: rgba(0, 0, 0, 0.75);
                color: #fff;
                font-size: 20px;
                transform: translateY(-50%);
                transition: opacity 300ms;
                cursor: pointer;
            }

            .lotus-image-preview-prev {
                inset-inline-start: 24px;
            }

            .lotus-image-preview-next {
                inset-inline-end: 24px;
            }

            .lotus-image-preview-footer {
                display: flex;
                align-items: center;
                transition: opacity 300ms;
            }

            .lotus-image-preview-footer-wrapper {
                position: absolute;
                bottom: 16px;
                left: 50%;
                transform: translateX(-50%);
            }

            .lotus-image-preview-footer-content {
                height: 48px;
                padding: 0 16px;
                border-radius: var(--lotus-border-radius-medium);
                background: rgba(0, 0, 0, 0.75);
            }

            .lotus-image-preview-footer-btn {
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 0;
                border: none;
                background: transparent;
                color: #fff;
                font-size: 20px;
                cursor: pointer;
            }

            .lotus-image-preview-footer-btn:disabled {
                color: rgba(249, 249, 249, 0.35);
                cursor: default;
            }

            .lotus-image-preview-footer-btn:focus-visible {
                outline: 2px solid var(--lotus-color-primary);
                outline-offset: 2px;
            }

            .lotus-image-preview-footer-page {
                margin: 0 12px;
                color: #fff;
                font-size: var(--lotus-font-h6-size);
                user-select: none;
            }

            .lotus-image-preview-footer-divider {
                width: 1px;
                height: 20px;
                margin: 0 16px;
                background: rgba(255, 255, 255, 0.5);
            }

            .lotus-image-preview-footer-slider {
                width: 132px;
                padding: 0 16px;
            }

            /* 对齐 Semi 预览 footer 的滑条尺寸（2px 轨道、16px 手柄）；轨道底色改为半透明白，
               Semi 沿用 fill-0 在深色遮罩上几乎不可见 */
            .lotus-image-preview-footer-slider :global(.lotus-slider-rail),
            .lotus-image-preview-footer-slider :global(.lotus-slider-track) {
                height: 2px;
            }

            .lotus-image-preview-footer-slider :global(.lotus-slider-rail) {
                background: rgba(255, 255, 255, 0.35);
            }

            .lotus-image-preview-footer-slider :global(.lotus-slider-handle) {
                width: 16px;
                height: 16px;
                margin-inline-start: -8px;
                margin-top: -8px;
            }

            .lotus-image-preview-footer-gap {
                margin-inline-start: 16px;
            }
        </style>
    </>
}
