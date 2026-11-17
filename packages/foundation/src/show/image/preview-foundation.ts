import { Foundation, type Adapter } from '../../base/adapter.js';
import {
  calcBoundingRectSize,
  calcAdaptationZoom,
  calcZoomTranslateAtPoint,
  clampZoom,
  clampTranslate,
  recalcTranslateOnZoom,
  type Translate,
} from './preview-math.js';

/** 预览图尺寸模式：adaptation 适应容器，realSize 原始尺寸（对齐 Semi RatioType）。 */
export type PreviewRatio = 'adaptation' | 'realSize';

export interface PreviewState {
  currentIndex: number;
  /** 相对图片原始尺寸的缩放比例（1 = 原始尺寸）。 */
  zoom: number;
  rotation: number;
  ratio: PreviewRatio;
  translate: Translate;
  originalWidth: number;
  originalHeight: number;
  containerWidth: number;
  containerHeight: number;
  /** 当前图片是否还在加载。 */
  loading: boolean;
}

export interface PreviewOptions {
  minZoom?: number;
  maxZoom?: number;
  zoomStep?: number;
  /** 每张图首次加载完成时使用的缩放比例，之后按 ratio 计算。 */
  initialZoom?: number;
}

const DEFAULT_MIN_ZOOM = 0.1;
const DEFAULT_MAX_ZOOM = 5;
const DEFAULT_ZOOM_STEP = 0.1;

export function initialPreviewState(currentIndex = 0): PreviewState {
  return {
    currentIndex,
    zoom: 1,
    rotation: 0,
    ratio: 'adaptation',
    translate: { x: 0, y: 0 },
    originalWidth: 0,
    originalHeight: 0,
    containerWidth: 0,
    containerHeight: 0,
    loading: true,
  };
}

/**
 * 图片预览的缩放/旋转/平移/切换状态机，对齐 Semi previewInnerFoundation + previewImageFoundation：
 * 打开或切换图片后以"适应容器"展示；比例按钮在适应/原始尺寸间切换；滚轮以鼠标位置为锚点缩放。
 */
export class PreviewFoundation extends Foundation<PreviewState> {
  private options: Required<Omit<PreviewOptions, 'initialZoom'>> & { initialZoom?: number };
  /** initialZoom 只在每个 src 第一次加载时生效一次。 */
  private initialZoomAppliedFor = new Set<number>();

  constructor(adapter: Adapter<PreviewState>, options: PreviewOptions = {}) {
    super(adapter);
    this.options = {
      minZoom: options.minZoom ?? DEFAULT_MIN_ZOOM,
      maxZoom: options.maxZoom ?? DEFAULT_MAX_ZOOM,
      zoomStep: options.zoomStep ?? DEFAULT_ZOOM_STEP,
      initialZoom: options.initialZoom,
    };
  }

  /** 打开预览：重置旋转/比例，标记重新加载。 */
  open(currentIndex: number): void {
    this.initialZoomAppliedFor.clear();
    this.setState({ currentIndex, rotation: 0, ratio: 'adaptation', translate: { x: 0, y: 0 }, loading: true });
  }

  handleImageLoaded(naturalWidth: number, naturalHeight: number): void {
    this.setState({ originalWidth: naturalWidth, originalHeight: naturalHeight, loading: false });
    this.initializeImage(true);
  }

  handleImageError(): void {
    this.setState({ loading: false });
  }

  handleContainerResize(width: number, height: number): void {
    this.setState({ containerWidth: width, containerHeight: height });
    if (this.getState().originalWidth) this.initializeImage();
  }

  /** 按 initialZoom / ratio 重新计算缩放并居中。 */
  initializeImage(fromLoad = false): void {
    const state = this.getState();
    const { initialZoom, minZoom, maxZoom } = this.options;
    let zoom: number;
    if (fromLoad && typeof initialZoom === 'number' && Number.isFinite(initialZoom) && initialZoom > 0
      && !this.initialZoomAppliedFor.has(state.currentIndex)) {
      this.initialZoomAppliedFor.add(state.currentIndex);
      zoom = initialZoom;
    } else if (state.ratio === 'adaptation') {
      zoom = calcAdaptationZoom(state.originalWidth, state.originalHeight, state.rotation, state.containerWidth, state.containerHeight);
    } else {
      zoom = 1;
    }
    this.setState({ zoom: clampZoom(zoom, minZoom, maxZoom), translate: { x: 0, y: 0 } });
  }

  /**
   * 设置缩放比例。传入 point（鼠标相对未旋转图片左上角的偏移）时以该点为锚点，否则以中心为锚点。
   * 返回实际生效的缩放比例；未变化时返回 null。
   */
  setZoom(nextZoomRaw: number, point?: { offsetX: number; offsetY: number }): number | null {
    const state = this.getState();
    const nextZoom = clampZoom(nextZoomRaw, this.options.minZoom, this.options.maxZoom);
    if (nextZoom === state.zoom) return null;
    let translate: Translate;
    if (point) {
      const raw = calcZoomTranslateAtPoint(
        state.zoom, nextZoom, state.translate,
        state.originalWidth * state.zoom, state.originalHeight * state.zoom,
        state.rotation, point.offsetX, point.offsetY,
      );
      const bound = calcBoundingRectSize(state.originalWidth * nextZoom, state.originalHeight * nextZoom, state.rotation);
      translate = clampTranslate(bound.width, bound.height, state.containerWidth, state.containerHeight, raw.x, raw.y);
    } else {
      translate = recalcTranslateOnZoom(
        state.zoom, nextZoom, state.translate,
        state.originalWidth, state.originalHeight, state.rotation,
        state.containerWidth, state.containerHeight,
      );
    }
    this.setState({ zoom: nextZoom, translate });
    return nextZoom;
  }

  /** 滚轮：每次一个 zoomStep，超出范围时不变（对齐 Semi onWheel）。返回新的缩放比例或 null。 */
  handleWheel(deltaY: number, point?: { offsetX: number; offsetY: number }): number | null {
    const { zoom } = this.getState();
    const { zoomStep, maxZoom, minZoom } = this.options;
    let next: number | undefined;
    if (deltaY < 0 && zoom + zoomStep <= maxZoom) next = Number((zoom + zoomStep).toFixed(2));
    else if (deltaY > 0 && zoom - zoomStep >= minZoom) next = Number((zoom - zoomStep).toFixed(2));
    return next === undefined ? null : this.setZoom(next, point);
  }

  zoomIn(): number | null {
    return this.setZoom(Number((this.getState().zoom + this.options.zoomStep).toFixed(2)));
  }

  zoomOut(): number | null {
    return this.setZoom(Number((this.getState().zoom - this.options.zoomStep).toFixed(2)));
  }

  /** 旋转 90 度后按当前比例重新适配。返回新的角度。 */
  rotate(direction: 'left' | 'right'): number {
    const rotation = this.getState().rotation + (direction === 'left' ? -90 : 90);
    this.setState({ rotation });
    this.initializeImage();
    return rotation;
  }

  setRatio(ratio: PreviewRatio): void {
    this.setState({ ratio });
    this.initializeImage();
  }

  /** 拖拽平移：传入鼠标位移增量，只在图片超出容器的方向上生效。 */
  handleDrag(deltaX: number, deltaY: number): void {
    const state = this.getState();
    const bound = calcBoundingRectSize(state.originalWidth * state.zoom, state.originalHeight * state.zoom, state.rotation);
    const translate = clampTranslate(
      bound.width, bound.height, state.containerWidth, state.containerHeight,
      state.translate.x + deltaX, state.translate.y + deltaY,
    );
    this.setState({ translate });
  }

  /** 图片是否超出容器、可以拖拽。 */
  canDrag(): boolean {
    const state = this.getState();
    const bound = calcBoundingRectSize(state.originalWidth * state.zoom, state.originalHeight * state.zoom, state.rotation);
    return bound.width > state.containerWidth || bound.height > state.containerHeight;
  }

  /** 切换到上一张/下一张（首尾循环），重置旋转与比例。返回新的下标。 */
  switchImage(direction: 'prev' | 'next', total: number): number {
    const { currentIndex } = this.getState();
    if (total <= 0) return currentIndex;
    const next = (currentIndex + (direction === 'prev' ? -1 : 1) + total) % total;
    this.goTo(next);
    return next;
  }

  goTo(index: number): void {
    if (index === this.getState().currentIndex) return;
    this.setState({ currentIndex: index, rotation: 0, ratio: 'adaptation', translate: { x: 0, y: 0 }, loading: true });
  }
}
