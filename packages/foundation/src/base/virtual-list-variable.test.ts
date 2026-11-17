import { describe, it, expect } from 'vitest';
import { buildPrefixHeights, calcVariableVirtualRange, calcVariableScrollToItemTop } from './virtual-list-variable.js';

describe('buildPrefixHeights', () => {
  it('累计高度前缀和：等高场景等价于 index * height', () => {
    const prefix = buildPrefixHeights(5, () => 40);
    expect(prefix).toEqual([0, 40, 80, 120, 160, 200]);
  });

  it('不等高场景：按每项实际高度累加', () => {
    const heights = [30, 50, 20, 60];
    const prefix = buildPrefixHeights(4, (i) => heights[i]!);
    expect(prefix).toEqual([0, 30, 80, 100, 160]);
  });

  it('空列表返回单元素 [0]', () => {
    expect(buildPrefixHeights(0, () => 40)).toEqual([0]);
  });
});

describe('calcVariableVirtualRange', () => {
  it('itemCount 为 0 时返回空区间', () => {
    const prefix = buildPrefixHeights(0, () => 40);
    const range = calcVariableVirtualRange(prefix, { itemCount: 0, containerHeight: 300, scrollTop: 0 });
    expect(range).toEqual({ startIndex: 0, endIndex: -1, totalHeight: 0, offsetY: 0 });
  });

  it('滚动到顶部：从第 0 项开始，overscan 不越界', () => {
    const heights = Array.from({ length: 20 }, () => 40);
    const prefix = buildPrefixHeights(20, (i) => heights[i]!);
    const range = calcVariableVirtualRange(prefix, { itemCount: 20, containerHeight: 200, scrollTop: 0, overscan: 3 });
    expect(range.startIndex).toBe(0);
    expect(range.offsetY).toBe(0);
    expect(range.totalHeight).toBe(800);
  });

  it('滚动到中间：起止下标随不等高内容正确定位', () => {
    // 索引 0..4 高度分别为 100,20,20,20,100，累计 [0,100,120,140,160,260]
    const heights = [100, 20, 20, 20, 100];
    const prefix = buildPrefixHeights(5, (i) => heights[i]!);
    // 容器高度 60，滚动到 110（落在第 1 项范围 [100,120) 内）
    const range = calcVariableVirtualRange(prefix, { itemCount: 5, containerHeight: 60, scrollTop: 110, overscan: 0 });
    expect(range.startIndex).toBe(1);
    // 110 + 60 = 170，落在第 4 项范围 [160,260) 内
    expect(range.endIndex).toBe(4);
    expect(range.offsetY).toBe(100);
  });

  it('overscan 会扩大可见区间但不越界', () => {
    const heights = Array.from({ length: 10 }, () => 30);
    const prefix = buildPrefixHeights(10, (i) => heights[i]!);
    const range = calcVariableVirtualRange(prefix, { itemCount: 10, containerHeight: 60, scrollTop: 150, overscan: 5 });
    expect(range.startIndex).toBeGreaterThanOrEqual(0);
    expect(range.endIndex).toBeLessThanOrEqual(9);
  });

  it('滚动到底部：endIndex 不超过 itemCount - 1', () => {
    const heights = Array.from({ length: 10 }, () => 30);
    const prefix = buildPrefixHeights(10, (i) => heights[i]!);
    const range = calcVariableVirtualRange(prefix, { itemCount: 10, containerHeight: 100, scrollTop: 300, overscan: 3 });
    expect(range.endIndex).toBe(9);
  });
});

describe('calcVariableScrollToItemTop', () => {
  const heights = [100, 20, 20, 20, 100];
  const prefix = buildPrefixHeights(5, (i) => heights[i]!);

  it('align=start：目标行顶对齐容器顶', () => {
    expect(calcVariableScrollToItemTop(3, prefix, { containerHeight: 60, scrollTop: 0, align: 'start' })).toBe(140);
  });

  it('align=end：目标行底对齐容器底', () => {
    expect(calcVariableScrollToItemTop(0, prefix, { containerHeight: 60, scrollTop: 200, align: 'end' })).toBe(40);
  });

  it('align=auto：已在可视区间内不滚动', () => {
    expect(calcVariableScrollToItemTop(1, prefix, { containerHeight: 60, scrollTop: 100, align: 'auto' })).toBe(100);
  });

  it('align=auto：目标行在可视区间上方时滚动到其顶部', () => {
    expect(calcVariableScrollToItemTop(0, prefix, { containerHeight: 60, scrollTop: 150, align: 'auto' })).toBe(0);
  });

  it('结果被 clamp 到 [0, maxScrollTop]', () => {
    const result = calcVariableScrollToItemTop(4, prefix, { containerHeight: 60, scrollTop: 0, align: 'start' });
    expect(result).toBeLessThanOrEqual(260 - 60);
  });

  it('itemCount 为 0 时返回 0', () => {
    expect(calcVariableScrollToItemTop(0, [0], { containerHeight: 60, scrollTop: 0 })).toBe(0);
  });
});
