import { describe, it, expect } from 'vitest';
import { PreviewFoundation, initialPreviewState, type PreviewState } from './preview-foundation.js';
import type { Adapter } from '../../base/adapter.js';

function setup(options = {}, patch: Partial<PreviewState> = {}) {
  let state: PreviewState = { ...initialPreviewState(), containerWidth: 1080, containerHeight: 880, ...patch };
  const adapter: Adapter<PreviewState> = {
    getState: () => state,
    setState: (p) => { state = { ...state, ...p }; },
  };
  return { foundation: new PreviewFoundation(adapter, options), get: () => state };
}

describe('PreviewFoundation', () => {
  it('图片加载完成后按适应容器计算缩放：四周各留 40px', () => {
    const { foundation, get } = setup();
    foundation.handleImageLoaded(2000, 1000);
    // min((1080-80)/2000, (880-80)/1000) = 0.5
    expect(get().zoom).toBe(0.5);
    expect(get().loading).toBe(false);
  });

  it('切到原始尺寸 zoom=1，切回适应重新计算', () => {
    const { foundation, get } = setup();
    foundation.handleImageLoaded(2000, 1000);
    foundation.setRatio('realSize');
    expect(get().zoom).toBe(1);
    foundation.setRatio('adaptation');
    expect(get().zoom).toBe(0.5);
  });

  it('initialZoom 只在每张图首次加载时生效一次', () => {
    const { foundation, get } = setup({ initialZoom: 2 });
    foundation.handleImageLoaded(2000, 1000);
    expect(get().zoom).toBe(2);
    foundation.setRatio('adaptation');
    expect(get().zoom).toBe(0.5);
    foundation.handleImageLoaded(2000, 1000);
    expect(get().zoom).toBe(0.5);
  });

  it('zoomIn/zoomOut 按 zoomStep 增减并钳制在 [minZoom, maxZoom]', () => {
    const { foundation, get } = setup({ zoomStep: 0.1, maxZoom: 0.7 });
    foundation.handleImageLoaded(2000, 1000);
    expect(foundation.zoomIn()).toBe(0.6);
    expect(foundation.zoomIn()).toBe(0.7);
    expect(foundation.zoomIn()).toBeNull();
    expect(get().zoom).toBe(0.7);
    expect(foundation.zoomOut()).toBe(0.6);
  });

  it('滚轮超出范围时不变（对齐 Semi，不做钳制）', () => {
    const { foundation, get } = setup({ zoomStep: 0.3, maxZoom: 0.7 });
    foundation.handleImageLoaded(2000, 1000);
    expect(foundation.handleWheel(-1)).toBeNull();
    expect(get().zoom).toBe(0.5);
    expect(foundation.handleWheel(1)).toBe(0.2);
  });

  it('旋转后按旋转后的包围盒重新适配', () => {
    const { foundation, get } = setup();
    foundation.handleImageLoaded(2000, 1000);
    expect(foundation.rotate('left')).toBe(-90);
    // 包围盒 1000x2000：min(1000/1000, 800/2000) = 0.4
    expect(get().zoom).toBe(0.4);
  });

  it('图片小于容器时不能拖拽，放大后可以且平移量被钳制', () => {
    const { foundation, get } = setup();
    foundation.handleImageLoaded(2000, 1000);
    expect(foundation.canDrag()).toBe(false);
    foundation.handleDrag(100, 100);
    expect(get().translate).toEqual({ x: 0, y: 0 });
    foundation.setRatio('realSize');
    expect(foundation.canDrag()).toBe(true);
    foundation.handleDrag(10000, 10000);
    // 极值 = (2000-1080)/2, (1000-880)/2
    expect(get().translate).toEqual({ x: 460, y: 60 });
  });

  it('switchImage 首尾循环并重置旋转与比例', () => {
    const { foundation, get } = setup();
    foundation.handleImageLoaded(2000, 1000);
    foundation.rotate('right');
    foundation.setRatio('realSize');
    expect(foundation.switchImage('prev', 3)).toBe(2);
    expect(get()).toMatchObject({ currentIndex: 2, rotation: 0, ratio: 'adaptation', loading: true });
    expect(foundation.switchImage('next', 3)).toBe(0);
  });

  it('以鼠标位置为锚点缩放：锚点在图片中心时平移不变', () => {
    const { foundation, get } = setup();
    foundation.handleImageLoaded(2000, 1000);
    foundation.setRatio('realSize');
    foundation.setZoom(2, { offsetX: 1000, offsetY: 500 });
    expect(get().translate).toEqual({ x: 0, y: 0 });
    foundation.setZoom(1);
    foundation.setZoom(2, { offsetX: 1500, offsetY: 500 });
    // 锚点在中心右侧 500px，放大一倍后向左平移 500px
    expect(get().translate.x).toBe(-500);
  });
});
