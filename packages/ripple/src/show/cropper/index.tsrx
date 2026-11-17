import { track, effect, untrack } from 'ripple';
import {
    computeInitialImageState,
    computeInitialCropperBox,
    resizeImageState,
    resizeCropperBox,
    zoomAtPoint,
    nextWheelZoom,
    moveParamByDir,
    resizeCornerFree,
    rangeForAspectResize,
    resizeCornerAspect,
    flipCornerDir,
    moveCropperBox,
    moveImage,
    computeCropRegion,
    clampCropRegionToCanvas,
    computePreviewLayout,
    type Point,
    type Size,
    type CropperImageState,
    type CropperImageMeta,
    type CropperBoxState,
    type CropperCornerDir,
    type CropperInteractionMode,
} from '@lotus/foundation/show/cropper';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { CropperCornerDir, CropperInteractionMode };
export type CropperShape = 'rect' | 'round' | 'roundRect';

export interface CropperApi {
    /** 命令式取当前裁切结果的 canvas（对齐 Semi 的 ref.current.getCropperCanvas()；
     * Ripple 没有 ref 转发到自定义实例的机制，改用 getCropperApi 回调获取，与 Form 的 getFormApi 同一模式）。 */
    getCropperCanvas: () => HTMLCanvasElement | null;
}

export interface CropperProps {
    src: MaybeTracked<string>;
    shape?: CropperShape;
    aspectRatio?: number;
    defaultAspectRatio?: number;
    zoom?: MaybeTracked<number>;
    onZoomChange?: (zoom: number) => void;
    rotate?: MaybeTracked<number>;
    showResizeBox?: boolean;
    fill?: string;
    maxZoom?: number;
    minZoom?: number;
    zoomStep?: number;
    /** Semi 没有声明式裁切回调（只有命令式 getCropperCanvas 方法），
     * lotus 主动增加：裁切框/缩放/旋转任一变化后即时触发，携带一次性算好的 canvas。 */
    onCrop?: (canvas: HTMLCanvasElement) => void;
    getCropperApi?: (api: CropperApi) => void;
    /** 实时预览容器：组件会往其中插入一张跟随裁切框变化的预览图（对齐 Semi）。 */
    preview?: () => HTMLElement | null;
    /** 裁切框的 class 与样式。 */
    cropperBoxCls?: string;
    cropperBoxStyle?: Record<string, any>;
    /** 透传给主图片 img 的属性（Semi 声明了但未使用，lotus 实际透传）。 */
    imgProps?: Record<string, any>;
    style?: Record<string, any>;
    class?: string;
    'aria-label'?: string;
}

const CORNER_DIRS: CropperCornerDir[] = ['tl', 'tm', 'tr', 'ml', 'mr', 'bl', 'br', 'bm'];
const KEYBOARD_STEP = 4;

function containerSize(node: HTMLElement): Size {
    return { width: node.clientWidth, height: node.clientHeight };
}

export function Cropper({
    src: srcProp,
    shape = 'rect',
    aspectRatio,
    defaultAspectRatio = 1,
    zoom: zoomProp,
    onZoomChange,
    rotate: rotateProp = 0,
    showResizeBox = true,
    fill = 'rgba(0,0,0,0)',
    maxZoom = 3,
    minZoom = 0.1,
    zoomStep = 0.1,
    onCrop,
    getCropperApi,
    preview,
    cropperBoxCls,
    cropperBoxStyle,
    imgProps,
    style,
    class: className,
    'aria-label': ariaLabel,
}: CropperProps) @{
    const rotate = track(() => resolveProp(rotateProp));
    const src = track(() => resolveProp(srcProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const isZoomControlled = zoomProp !== undefined;

    const loaded = track<boolean>(false);
    const mode = track<CropperInteractionMode>('idle');
    const imgData = track<CropperImageState>({ width: 0, height: 0, centerPoint: { x: 0, y: 0 } });
    const cropperBox = track<CropperBoxState>({ width: 0, height: 0, centerPoint: { x: 0, y: 0 } });
    const zoom = track<number>(untrack(() => resolveProp(zoomProp)) ?? 1);
    const containerEl = track<HTMLElement | null>(null);
    const imgEl = track<HTMLImageElement | null>(null);

    let imgMeta: CropperImageMeta = { originalWidth: 0, originalHeight: 0, scale: 1 };
    let lastContainerSize: Size = { width: 0, height: 0 };
    let dragStart: Point | null = null;
    let cornerDir: CropperCornerDir | null = null;
    let cornerParam: { paramX: number; paramY: number } = { paramX: 0, paramY: 0 };
    let cornerAspectRange: { rangeX: [number, number]; rangeY: [number, number] } | null = null;

    effect(() => {
        if (!isZoomControlled) return;
        const z = resolveProp(zoomProp);
        if (z === undefined || z === untrack(() => zoom.value)) return;
        untrack(() => { zoom.value = z; });
    });

    function buildCropCanvas(): HTMLCanvasElement | null {
        const img = untrack(() => imgEl.value);
        if (!img || !untrack(() => loaded.value)) return null;
        const region = computeCropRegion(untrack(() => imgData.value), untrack(() => cropperBox.value), imgMeta, untrack(() => zoom.value), rotate.value);
        const canvas = document.createElement('canvas');
        const ctx = canvas.getContext('2d');
        if (!ctx) return null;
        canvas.width = region.cropWidth;
        canvas.height = region.cropHeight;
        ctx.fillStyle = fill;
        ctx.fillRect(0, 0, region.cropWidth, region.cropHeight);
        if (!region.intersects) return canvas;

        const rotateCanvas = document.createElement('canvas');
        rotateCanvas.width = region.canvasSize.width;
        rotateCanvas.height = region.canvasSize.height;
        const rotateCtx = rotateCanvas.getContext('2d');
        if (!rotateCtx) return canvas;
        rotateCtx.fillStyle = fill;
        rotateCtx.fillRect(0, 0, region.canvasSize.width, region.canvasSize.height);
        const halfW = region.canvasSize.width / 2;
        const halfH = region.canvasSize.height / 2;
        rotateCtx.translate(halfW, halfH);
        rotateCtx.rotate((rotate.value * Math.PI) / 180);
        rotateCtx.translate(-halfW, -halfH);
        const imgX = (region.canvasSize.width - imgMeta.originalWidth) / 2;
        const imgY = (region.canvasSize.height - imgMeta.originalHeight) / 2;
        rotateCtx.drawImage(img, 0, 0, imgMeta.originalWidth, imgMeta.originalHeight, imgX, imgY, imgMeta.originalWidth, imgMeta.originalHeight);

        const clamped = clampCropRegionToCanvas(region);
        if (clamped.sourceWidth <= 0 || clamped.sourceHeight <= 0) return canvas;
        const pixels = rotateCtx.getImageData(clamped.sourceX, clamped.sourceY, clamped.sourceWidth, clamped.sourceHeight);
        ctx.putImageData(pixels, clamped.pasteX, clamped.pasteY);
        return canvas;
    }

    function emitCrop() {
        if (!onCrop) return;
        const canvas = buildCropCanvas();
        if (canvas) onCrop(canvas);
    }

    getCropperApi?.({ getCropperCanvas: buildCropCanvas });

    function handleContainerRef(node: HTMLElement | null) {
        if (!node) return;
        containerEl.value = node;

        // Ripple 把 wheel 事件默认注册为 passive:true（对齐浏览器/多数框架的滚动性能优化默认值），
        // onWheel={handleWheel} 里的 event.preventDefault() 会被浏览器静默忽略，导致页面跟着滚动。
        // Cropper 必须能阻止默认滚动去实现"滚轮缩放图片"，改为绕过合成事件系统，用 ref 直接挂原生
        // { passive: false } 监听器（踩坑 #72）。
        node.addEventListener('wheel', handleWheel, { passive: false });

        if (typeof ResizeObserver === 'undefined') {
            return () => node.removeEventListener('wheel', handleWheel);
        }
        const observer = new ResizeObserver(() => {
            const el = untrack(() => containerEl.value);
            if (!el || !untrack(() => loaded.value)) return;
            const next = containerSize(el);
            if (next.width === lastContainerSize.width && next.height === lastContainerSize.height) return;
            if (lastContainerSize.width === 0) {
                lastContainerSize = next;
                return;
            }
            const ratio = next.width / lastContainerSize.width;
            lastContainerSize = next;
            imgData.value = resizeImageState(untrack(() => imgData.value), ratio);
            imgMeta = { ...imgMeta, scale: imgMeta.scale * ratio };
            cropperBox.value = resizeCropperBox(untrack(() => cropperBox.value), ratio, next, aspectRatio);
        });
        observer.observe(node);
        return () => {
            node.removeEventListener('wheel', handleWheel);
            observer.disconnect();
        };
    }

    function handleImageLoad(event: Event) {
        const target = event.target as HTMLImageElement;
        const el = untrack(() => containerEl.value);
        if (!el) return;
        const container = containerSize(el);
        lastContainerSize = container;
        const { imgData: nextImgData, meta } = computeInitialImageState(target.naturalWidth, target.naturalHeight, container);
        imgMeta = meta;
        imgData.value = nextImgData;
        cropperBox.value = computeInitialCropperBox(container, aspectRatio || defaultAspectRatio);
        loaded.value = true;
    }

    function setZoom(next: number) {
        zoom.value = next;
        onZoomChange?.(next);
        emitCrop();
    }

    function handleWheel(event: WheelEvent) {
        event.preventDefault();
        const next = nextWheelZoom(untrack(() => zoom.value), event.deltaY, zoomStep, minZoom, maxZoom);
        if (next === null) return;
        const el = untrack(() => containerEl.value);
        if (!el) return;
        const rect = el.getBoundingClientRect();
        const anchor: Point = { x: event.clientX - rect.left, y: event.clientY - rect.top };
        imgData.value = zoomAtPoint(untrack(() => imgData.value), untrack(() => zoom.value), next, anchor);
        setZoom(next);
    }

    function handleBoxMouseDown(event: MouseEvent) {
        const target = event.target as HTMLElement;
        if (target?.dataset?.dir) return;
        event.preventDefault();
        dragStart = { x: event.clientX, y: event.clientY };
        mode.value = 'moving-box';
    }

    function handleCornerMouseDown(dir: CropperCornerDir) {
        return (event: MouseEvent) => {
            event.preventDefault();
            event.stopPropagation();
            cornerDir = dir;
            const el = untrack(() => containerEl.value);
            if (!el) return;
            const container = containerSize(el);
            if (aspectRatio) {
                cornerAspectRange = rangeForAspectResize(untrack(() => cropperBox.value), container, aspectRatio, dir);
                mode.value = 'resizing-corner-aspect';
            } else {
                cornerParam = moveParamByDir(dir);
                mode.value = 'resizing-corner';
            }
        };
    }

    function handleImageMouseDown(event: MouseEvent) {
        if (event.currentTarget !== event.target) return;
        event.preventDefault();
        dragStart = { x: event.clientX, y: event.clientY };
        mode.value = 'moving-image';
    }

    effect(() => {
        const handleMouseMove = (event: MouseEvent) => {
            const currentMode = untrack(() => mode.value);
            const el = untrack(() => containerEl.value);
            if (currentMode === 'idle' || !el) return;
            const rect = el.getBoundingClientRect();

            if (currentMode === 'moving-box' && dragStart) {
                const delta = { x: event.clientX - dragStart.x, y: event.clientY - dragStart.y };
                dragStart = { x: event.clientX, y: event.clientY };
                const container = containerSize(el);
                cropperBox.value = moveCropperBox(untrack(() => cropperBox.value), delta, container);
                return;
            }

            if (currentMode === 'moving-image' && dragStart) {
                const delta = { x: event.clientX - dragStart.x, y: event.clientY - dragStart.y };
                dragStart = { x: event.clientX, y: event.clientY };
                imgData.value = moveImage(untrack(() => imgData.value), delta);
                return;
            }

            if (currentMode === 'resizing-corner' && cornerDir) {
                const offset: Point = { x: event.clientX - rect.left, y: event.clientY - rect.top };
                const { box, param } = resizeCornerFree(untrack(() => cropperBox.value), cornerParam, offset);
                if (box.width === 0 && box.height === 0) {
                    cornerDir = flipCornerDir(cornerDir);
                }
                cornerParam = param;
                cropperBox.value = box;
                return;
            }

            if (currentMode === 'resizing-corner-aspect' && cornerDir && cornerAspectRange && aspectRatio) {
                const pointer: Point = { x: event.clientX - rect.left, y: event.clientY - rect.top };
                cropperBox.value = resizeCornerAspect(untrack(() => cropperBox.value), cornerDir, aspectRatio, cornerAspectRange, pointer);
                return;
            }
        };

        const handleMouseUp = () => {
            const currentMode = untrack(() => mode.value);
            if (currentMode === 'idle') return;
            mode.value = 'idle';
            dragStart = null;
            cornerDir = null;
            cornerAspectRange = null;
            emitCrop();
        };

        document.addEventListener('mousemove', handleMouseMove);
        document.addEventListener('mouseup', handleMouseUp);
        return () => {
            document.removeEventListener('mousemove', handleMouseMove);
            document.removeEventListener('mouseup', handleMouseUp);
        };
    });

    function handleBoxKeyDown(event: KeyboardEvent) {
        const el = untrack(() => containerEl.value);
        if (!el) return;
        let delta: Point | null = null;
        if (event.key === 'ArrowLeft') delta = { x: -KEYBOARD_STEP, y: 0 };
        else if (event.key === 'ArrowRight') delta = { x: KEYBOARD_STEP, y: 0 };
        else if (event.key === 'ArrowUp') delta = { x: 0, y: -KEYBOARD_STEP };
        else if (event.key === 'ArrowDown') delta = { x: 0, y: KEYBOARD_STEP };
        if (!delta) return;
        event.preventDefault();
        const container = containerSize(el);
        cropperBox.value = moveCropperBox(untrack(() => cropperBox.value), delta, container);
        emitCrop();
    }

    // 实时预览：图片加载完成后往 preview() 容器插入一张预览图，之后随裁切框/图片/旋转同步
    let previewImg: HTMLImageElement | null = null;
    let previewContainer: HTMLElement | null = null;
    let previewInitSize: Size = { width: 0, height: 0 };
    effect(() => {
        if (!loaded.value || !preview) return;
        const node = preview();
        if (!node) return;
        const img = document.createElement('img');
        img.src = untrack(() => src.value);
        img.alt = '';
        img.style.transformOrigin = 'center';
        node.appendChild(img);
        node.style.overflow = 'hidden';
        const rect = node.getBoundingClientRect();
        previewInitSize = { width: rect.width, height: rect.height };
        previewImg = img;
        previewContainer = node;
        return () => {
            img.remove();
            previewImg = null;
            previewContainer = null;
        };
    });
    effect(() => {
        const box = cropperBox.value;
        const data = imgData.value;
        const deg = rotate.value;
        const currentSrc = src.value;
        if (!loaded.value || !previewImg || !previewContainer) return;
        if (previewImg.src !== currentSrc) previewImg.src = currentSrc;
        const layout = computePreviewLayout(previewInitSize, box, data, deg);
        if (!layout) return;
        previewImg.style.width = `${layout.img.width}px`;
        previewImg.style.height = `${layout.img.height}px`;
        previewImg.style.transform = layout.img.transform;
        previewContainer.style.width = `${layout.container.width}px`;
        previewContainer.style.height = `${layout.container.height}px`;
    });

    const boxStyle = track<Record<string, any>>(() => ({
        ...cropperBoxStyle,
        width: `${cropperBox.value.width}px`,
        height: `${cropperBox.value.height}px`,
        transform: `translate(${cropperBox.value.centerPoint.x - cropperBox.value.width / 2}px, ${cropperBox.value.centerPoint.y - cropperBox.value.height / 2}px)`,
    }));

    const imgStyle = track<Record<string, any>>(() => ({
        width: `${imgData.value.width}px`,
        height: `${imgData.value.height}px`,
        transform: `translate(${imgData.value.centerPoint.x - imgData.value.width / 2}px, ${imgData.value.centerPoint.y - imgData.value.height / 2}px) rotate(${rotate.value}deg)`,
    }));

    const maskStyle = track<Record<string, any>>(() => {
        const clipTop = cropperBox.value.centerPoint.y - cropperBox.value.height / 2;
        const clipLeft = cropperBox.value.centerPoint.x - cropperBox.value.width / 2;
        return {
            clipPath: `polygon(0 0, 0 100%, ${clipLeft}px 100%, ${clipLeft}px ${clipTop}px, ${clipLeft + cropperBox.value.width}px ${clipTop}px, ${clipLeft + cropperBox.value.width}px ${clipTop + cropperBox.value.height}px, ${clipLeft}px ${clipTop + cropperBox.value.height}px, ${clipLeft}px 100%, 100% 100%, 100% 0)`,
        };
    });

    <>
        <div
            class={['lotus-cropper', `lotus-cropper-${shape}`, className ?? ''].filter(Boolean).join(' ')}
            style={style}
            aria-label={ariaLabel}
            ref={handleContainerRef}
        >
            <img
                {...imgProps}
                class="lotus-cropper-img"
                src={src.value}
                alt={imgProps?.alt ?? ''}
                crossOrigin="anonymous"
                draggable={false}
                style={loaded.value ? imgStyle.value : { display: 'none' }}
                ref={(node: HTMLImageElement | null) => { imgEl.value = node; }}
                onLoad={handleImageLoad}
                onMouseDown={handleImageMouseDown}
                onDragStart={(e: Event) => e.preventDefault()}
            />

            @if (loaded.value) {
                <>
                    <div class="lotus-cropper-mask" style={maskStyle.value} />

                    <div
                        class={['lotus-cropper-box', cropperBoxCls ?? ''].filter(Boolean).join(' ')}
                        style={boxStyle.value}
                        role="group"
                        aria-label={locale.value.Cropper.cropBox}
                        tabIndex={0}
                        onMouseDown={handleBoxMouseDown}
                        onKeyDown={handleBoxKeyDown}
                    >
                        @if (showResizeBox) {
                            @for (const dir of CORNER_DIRS; key dir) {
                                <div
                                    class={`lotus-cropper-corner lotus-cropper-corner-${dir}`}
                                    data-dir={dir}
                                    onMouseDown={handleCornerMouseDown(dir)}
                                />
                            }
                        }
                    </div>
                </>
            }
        </div>

        <style>
            .lotus-cropper {
                position: relative;
                overflow: hidden;
                background: var(--lotus-color-fill-2);
                touch-action: none;
                user-select: none;
            }

            .lotus-cropper-img {
                position: absolute;
                top: 0;
                left: 0;
                transform-origin: center;
                pointer-events: auto;
            }

            .lotus-cropper-mask {
                position: absolute;
                inset: 0;
                background: rgba(0, 0, 0, 0.5);
                pointer-events: none;
            }

            .lotus-cropper-box {
                position: absolute;
                top: 0;
                left: 0;
                box-sizing: border-box;
                border: 1px solid var(--lotus-color-bg-0);
                cursor: move;
            }

            .lotus-cropper-box:focus-visible {
                outline: 2px solid var(--lotus-color-primary);
                outline-offset: 2px;
            }

            .lotus-cropper-rect .lotus-cropper-box {
                border-radius: 0;
            }

            .lotus-cropper-round .lotus-cropper-box {
                border-radius: 50%;
            }

            .lotus-cropper-roundRect .lotus-cropper-box {
                border-radius: var(--lotus-border-radius-medium);
            }

            .lotus-cropper-corner {
                position: absolute;
                width: 10px;
                height: 10px;
                background: var(--lotus-color-bg-0);
                border: 1px solid var(--lotus-color-primary);
                border-radius: 50%;
                z-index: 1;
            }

            .lotus-cropper-corner-tl { top: -5px; left: -5px; cursor: nwse-resize; }
            .lotus-cropper-corner-tm { top: -5px; left: 50%; margin-left: -5px; cursor: ns-resize; }
            .lotus-cropper-corner-tr { top: -5px; right: -5px; cursor: nesw-resize; }
            .lotus-cropper-corner-ml { top: 50%; left: -5px; margin-top: -5px; cursor: ew-resize; }
            .lotus-cropper-corner-mr { top: 50%; right: -5px; margin-top: -5px; cursor: ew-resize; }
            .lotus-cropper-corner-bl { bottom: -5px; left: -5px; cursor: nesw-resize; }
            .lotus-cropper-corner-bm { bottom: -5px; left: 50%; margin-left: -5px; cursor: ns-resize; }
            .lotus-cropper-corner-br { bottom: -5px; right: -5px; cursor: nwse-resize; }
        </style>
    </>
}
