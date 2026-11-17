/**
 * 预览大图的缩放/旋转/拖拽平移纯数学计算，移植自 Semi 的
 * previewImageFoundation.ts（calcBoundingRectSize/getExtremeTranslate/
 * getSafeTranslate），用 lotus 语言习惯重新表达为独立纯函数模块（不
 * 依赖 Foundation 基类，没有内部状态，方便单测）。
 *
 * 滚轮缩放时以鼠标所在点为锚点（对齐 Semi changeZoom 的四种旋转角公式），
 * 按钮/滑条缩放以图片中心为锚点。
 */

export interface BoundingRectSize {
  width: number;
  height: number;
}

export interface Translate {
  x: number;
  y: number;
}

/** 旋转 rotation 度后，图片实际占据的包围盒尺寸（旋转 90/270 度时宽高互换）。 */
export function calcBoundingRectSize(width: number, height: number, rotation: number): BoundingRectSize {
  const angleInRadians = (rotation * Math.PI) / 180;
  const sinTheta = Math.abs(Math.sin(angleInRadians));
  const cosTheta = Math.abs(Math.cos(angleInRadians));
  return {
    width: width * cosTheta + height * sinTheta,
    height: width * sinTheta + height * cosTheta,
  };
}

/** 缩放值钳制到 [min, max] 区间，非法输入（NaN/Infinity）回退到 min。 */
export function clampZoom(zoom: number, min: number, max: number): number {
  if (typeof zoom !== 'number' || !Number.isFinite(zoom)) return min;
  return Math.min(max, Math.max(min, zoom));
}

/** 某一轴上允许拖拽的最大偏移量：图片包围盒比容器大出来的那一半。 */
export function getExtremeTranslate(
  boundWidth: number,
  boundHeight: number,
  containerWidth: number,
  containerHeight: number,
): Translate {
  return {
    x: (boundWidth - containerWidth) / 2,
    y: (boundHeight - containerHeight) / 2,
  };
}

/**
 * 把拖拽产生的平移值钳制到合法范围：图片某一轴比容器小时该轴不允许
 * 拖拽（固定为 0，图片居中显示）；比容器大时限制在 [-extreme, extreme]
 * 区间内，防止把图片拖出可视区域。
 */
export function clampTranslate(
  boundWidth: number,
  boundHeight: number,
  containerWidth: number,
  containerHeight: number,
  translateX: number,
  translateY: number,
): Translate {
  const extreme = getExtremeTranslate(boundWidth, boundHeight, containerWidth, containerHeight);
  const canDragHorizontal = boundWidth > containerWidth;
  const canDragVertical = boundHeight > containerHeight;

  return {
    x: canDragHorizontal ? Math.min(Math.max(translateX, -extreme.x), extreme.x) : 0,
    y: canDragVertical ? Math.min(Math.max(translateY, -extreme.y), extreme.y) : 0,
  };
}

/**
 * 缩放变化时同步缩放平移量（保持图片中心位置不变的比例缩放），
 * 再钳制回合法范围。
 */
export function recalcTranslateOnZoom(
  prevZoom: number,
  nextZoom: number,
  prevTranslate: Translate,
  originalWidth: number,
  originalHeight: number,
  rotation: number,
  containerWidth: number,
  containerHeight: number,
): Translate {
  const scale = nextZoom / (prevZoom || 1);
  const nextBound = calcBoundingRectSize(originalWidth * nextZoom, originalHeight * nextZoom, rotation);
  return clampTranslate(
    nextBound.width,
    nextBound.height,
    containerWidth,
    containerHeight,
    prevTranslate.x * scale,
    prevTranslate.y * scale,
  );
}

/**
 * 以鼠标位置为锚点缩放时的新平移量（对齐 Semi changeZoom）。offsetX/offsetY 是鼠标相对
 * 未旋转图片左上角的偏移，width/height 是缩放前图片的显示尺寸。旋转角只支持 90 的倍数。
 */
export function calcZoomTranslateAtPoint(
  prevZoom: number,
  nextZoom: number,
  prevTranslate: Translate,
  width: number,
  height: number,
  rotation: number,
  offsetX: number,
  offsetY: number,
): Translate {
  const k = 1 - nextZoom / (prevZoom || 1);
  let angle = rotation % 360;
  if (angle < 0) angle += 360;
  switch (angle) {
    case 90:
      return { x: (0.5 * height - offsetY) * k + prevTranslate.x, y: (offsetX - 0.5 * width) * k + prevTranslate.y };
    case 180:
      return { x: (0.5 * width - offsetX) * k + prevTranslate.x, y: (0.5 * height - offsetY) * k + prevTranslate.y };
    case 270:
      return { x: (offsetY - 0.5 * height) * k + prevTranslate.x, y: (0.5 * width - offsetX) * k + prevTranslate.y };
    default:
      return { x: (offsetX - 0.5 * width) * k + prevTranslate.x, y: (offsetY - 0.5 * height) * k + prevTranslate.y };
  }
}

/** 自适应缩放比例：图片（含旋转后的包围盒）四周各留 40px 放进容器（对齐 Semi _getAdaptationZoom）。 */
export function calcAdaptationZoom(
  originalWidth: number,
  originalHeight: number,
  rotation: number,
  containerWidth: number,
  containerHeight: number,
): number {
  if (!originalWidth || !originalHeight || !containerWidth || !containerHeight) return 1;
  const bound = calcBoundingRectSize(originalWidth, originalHeight, rotation);
  return Number(Math.min((containerWidth - 80) / bound.width, (containerHeight - 80) / bound.height).toFixed(2));
}

/**
 * 打开预览后要预加载的图片，按"右 1、左 1、右 2、左 2……"交替排列并去重
 * （对齐 Semi getPreloadImagArr）。
 */
export function getPreloadList(srcList: string[], currentIndex: number, gap: number, infinite: boolean): string[] {
  const len = srcList.length;
  if (len === 0 || gap < 1) return [];
  const begin = currentIndex - gap;
  const end = currentIndex + gap;
  const doubled = srcList.concat(srcList);
  let left: string[];
  let right: string[];
  if (gap >= Math.floor(len / 2)) {
    if (infinite) {
      left = doubled.slice(Math.max(begin + len, 0), currentIndex + len);
      right = doubled.slice(currentIndex + 1, Math.min(end + 1, 2 * len));
    } else {
      left = srcList.slice(0, currentIndex);
      right = srcList.slice(currentIndex + 1);
    }
  } else if (infinite) {
    left = doubled.slice(begin + len, currentIndex + len);
    right = doubled.slice(currentIndex + 1, end + 1);
  } else if (begin >= 0 && end < len) {
    left = srcList.slice(begin, currentIndex);
    right = srcList.slice(currentIndex + 1, end + 1);
  } else if (begin < 0) {
    left = srcList.slice(0, currentIndex);
    right = srcList.slice(currentIndex + 1, 2 * gap + 1);
  } else {
    right = srcList.slice(currentIndex + 1);
    left = srcList.slice(Math.max(len - 2 * gap - 1, 0), currentIndex);
  }
  left.reverse();
  const merged: string[] = [];
  const n = Math.max(left.length, right.length);
  for (let i = 0; i < n; i++) {
    if (i < right.length) merged.push(right[i]!);
    if (i < left.length) merged.push(left[i]!);
  }
  return Array.from(new Set(merged)).filter((src) => src !== srcList[currentIndex]);
}

/** 默认下载文件名：取 URL 最后一段并去掉查询串（对齐 Semi handleDownload）。 */
export function getDownloadName(src: string): string {
  return src.slice(src.lastIndexOf('/') + 1).split('?')[0] ?? src;
}
