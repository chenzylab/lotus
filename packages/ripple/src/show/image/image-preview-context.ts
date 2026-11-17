import { Context, type Tracked } from 'ripple';

/**
 * ImagePreview 下发给内部 Image 的共享状态：每个 Image 把预览地址与标题注册进有序列表，
 * 点击时按序号打开同一个预览层（对齐 Semi PreviewContext）。
 */
export interface ImagePreviewContextValue {
  /** 注册一张图片，返回它在预览列表中的序号；同一 src 重复注册幂等。 */
  register: (src: string, title?: any) => number;
  openAt: (index: number) => void;
  /** 是否懒加载组内图片（图片进入可视区域后才设置 src）。 */
  lazyLoad: boolean;
  /** 懒加载时登记 img 节点，返回取消登记的函数。 */
  observe: (img: HTMLImageElement) => () => void;
}

export const ImagePreviewContext = new Context<Tracked<ImagePreviewContextValue>>();
