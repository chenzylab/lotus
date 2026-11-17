/**
 * 可变行高虚拟滚动的纯算法层，对齐 Semi Table 的 `virtualized.itemSize`
 * 函数形式（react-window VariableSizeList 的等价实现思路：用累计高度
 * 前缀和数组做二分查找定位可见区间，而不是固定行高场景下的整除计算）。
 * 与 virtual-list.ts 的固定行高实现并列，不合并成一个「可选变长」的重
 * 载——两者的核心数据结构（单一 itemHeight vs 前缀和数组）差异大，
 * 合并会让固定行高这条已验证的高频路径承担不必要的分支判断成本。
 */

export interface VariableVirtualRange {
  startIndex: number;
  endIndex: number;
  totalHeight: number;
  offsetY: number;
}

export interface VariableVirtualListOptions {
  itemCount: number;
  /** 每项的实际高度，按 index 查询——对齐 Semi itemSize(index, row) 签名，
   * row 上下文（expandedRow/sectionRow）由调用方在闭包里自行处理。 */
  getItemHeight: (index: number) => number;
  containerHeight: number;
  scrollTop: number;
  overscan?: number;
}

/** 累计高度前缀和：prefixHeights[i] 是第 0..i-1 项的高度总和（即第 i 项的
 * 起始像素偏移量），长度为 itemCount + 1，末项是总高度。 */
export function buildPrefixHeights(itemCount: number, getItemHeight: (index: number) => number): number[] {
  const prefix = new Array(itemCount + 1);
  prefix[0] = 0;
  for (let i = 0; i < itemCount; i++) {
    prefix[i + 1] = prefix[i] + getItemHeight(i);
  }
  return prefix;
}

/** 在前缀和数组里二分查找「起始偏移量 <= offset 的最后一项」的下标。 */
function findIndexAtOffset(prefixHeights: number[], offset: number): number {
  let lo = 0;
  let hi = prefixHeights.length - 2;
  if (hi < 0) return 0;
  while (lo < hi) {
    const mid = Math.ceil((lo + hi) / 2);
    if (prefixHeights[mid]! <= offset) lo = mid;
    else hi = mid - 1;
  }
  return lo;
}

/** calcScrollToItemTop 的可变行高版本：align 语义与固定行高版本完全一致，
 * 只是用前缀和数组代替 index * itemHeight 换算每项的起止像素位置。 */
export function calcVariableScrollToItemTop(
  index: number,
  prefixHeights: number[],
  options: { containerHeight: number; scrollTop: number; align?: 'auto' | 'smart' | 'center' | 'end' | 'start' },
): number {
  const itemCount = prefixHeights.length - 1;
  if (itemCount <= 0) return 0;
  const { containerHeight, scrollTop, align = 'auto' } = options;

  const clampedIndex = Math.max(0, Math.min(itemCount - 1, index));
  const itemTop = prefixHeights[clampedIndex]!;
  const itemBottom = prefixHeights[clampedIndex + 1]!;
  const totalHeight = prefixHeights[itemCount]!;
  const maxScrollTop = Math.max(0, totalHeight - containerHeight);

  let target: number;
  switch (align) {
    case 'start':
      target = itemTop;
      break;
    case 'end':
      target = itemBottom - containerHeight;
      break;
    case 'center':
      target = itemTop - containerHeight / 2 + (itemBottom - itemTop) / 2;
      break;
    case 'auto':
    case 'smart':
    default: {
      if (itemTop >= scrollTop && itemBottom <= scrollTop + containerHeight) {
        target = scrollTop;
      } else if (itemTop < scrollTop) {
        target = itemTop;
      } else {
        target = itemBottom - containerHeight;
      }
      break;
    }
  }

  return Math.max(0, Math.min(maxScrollTop, target));
}

export function calcVariableVirtualRange(
  prefixHeights: number[],
  options: Pick<VariableVirtualListOptions, 'itemCount' | 'containerHeight' | 'scrollTop' | 'overscan'>,
): VariableVirtualRange {
  const { itemCount, containerHeight, scrollTop, overscan = 3 } = options;
  const totalHeight = prefixHeights[itemCount] ?? 0;

  if (itemCount === 0) {
    return { startIndex: 0, endIndex: -1, totalHeight: 0, offsetY: 0 };
  }

  const rawStart = findIndexAtOffset(prefixHeights, scrollTop);
  const rawEnd = findIndexAtOffset(prefixHeights, scrollTop + containerHeight);

  const startIndex = Math.max(0, rawStart - overscan);
  const endIndex = Math.min(itemCount - 1, rawEnd + overscan);

  return { startIndex, endIndex, totalHeight, offsetY: prefixHeights[startIndex]! };
}
