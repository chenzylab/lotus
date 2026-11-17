import { describe, it, expect } from 'vitest';
import { flattenRows, toggleExpandedRow, collectAllExpandableRowKeys } from './expand.js';

describe('flattenRows', () => {
  it('无展开：只返回顶层行', () => {
    const data = [{ id: 'a' }, { id: 'b' }];
    const result = flattenRows(data, { rowKey: (r: any) => r.id, childrenKey: 'children', expandedRowKeys: new Set(), hasExpandedRowRender: false });
    expect(result.map((r) => r.key)).toEqual(['a', 'b']);
  });

  it('树形数据展开：递归打平子行', () => {
    const data = [{ id: 'a', children: [{ id: 'a1' }, { id: 'a2' }] }];
    const result = flattenRows(data, { rowKey: (r: any) => r.id, childrenKey: 'children', expandedRowKeys: new Set(['a']), hasExpandedRowRender: false });
    expect(result.map((r) => r.key)).toEqual(['a', 'a1', 'a2']);
    expect(result[1]!.level).toBe(1);
  });

  it('树形数据未展开：不打平子行', () => {
    const data = [{ id: 'a', children: [{ id: 'a1' }] }];
    const result = flattenRows(data, { rowKey: (r: any) => r.id, childrenKey: 'children', expandedRowKeys: new Set(), hasExpandedRowRender: false });
    expect(result.map((r) => r.key)).toEqual(['a']);
    expect(result[0]!.hasChildren).toBe(true);
  });

  it('expandedRowRender 场景：无子节点时插入合成展开内容行', () => {
    const data = [{ id: 'a' }];
    const result = flattenRows(data, { rowKey: (r: any) => r.id, childrenKey: 'children', expandedRowKeys: new Set(['a']), hasExpandedRowRender: true });
    expect(result).toHaveLength(2);
    expect(result[1]!.isExpandedContent).toBe(true);
    expect(result[1]!.key).toBe('a__expanded');
  });

  it('hasExpandedRowRender=false 且无子节点：展开态不产生额外行', () => {
    const data = [{ id: 'a' }];
    const result = flattenRows(data, { rowKey: (r: any) => r.id, childrenKey: 'children', expandedRowKeys: new Set(['a']), hasExpandedRowRender: false });
    expect(result).toHaveLength(1);
  });

  it('displayNone 默认 false（普通行/真实展开行都可见）', () => {
    const data = [{ id: 'a', children: [{ id: 'a1' }] }];
    const result = flattenRows(data, { rowKey: (r: any) => r.id, childrenKey: 'children', expandedRowKeys: new Set(['a']), hasExpandedRowRender: false });
    expect(result.every((r) => r.displayNone === false)).toBe(true);
  });

  it('keepDOM：树形数据收起时仍打平子行，但标记 displayNone', () => {
    const data = [{ id: 'a', children: [{ id: 'a1' }, { id: 'a2' }] }];
    const result = flattenRows(data, {
      rowKey: (r: any) => r.id,
      childrenKey: 'children',
      expandedRowKeys: new Set(),
      hasExpandedRowRender: false,
      keepDOM: true,
    });
    expect(result.map((r) => r.key)).toEqual(['a', 'a1', 'a2']);
    expect(result[0]!.displayNone).toBe(false);
    expect(result[1]!.displayNone).toBe(true);
    expect(result[2]!.displayNone).toBe(true);
  });

  it('keepDOM：expandedRowRender 收起时仍插入合成展开内容行，标记 displayNone', () => {
    const data = [{ id: 'a' }];
    const result = flattenRows(data, {
      rowKey: (r: any) => r.id,
      childrenKey: 'children',
      expandedRowKeys: new Set(),
      hasExpandedRowRender: true,
      keepDOM: true,
    });
    expect(result).toHaveLength(2);
    expect(result[1]!.isExpandedContent).toBe(true);
    expect(result[1]!.displayNone).toBe(true);
  });

  it('keepDOM：真实展开时 displayNone 为 false', () => {
    const data = [{ id: 'a', children: [{ id: 'a1' }] }];
    const result = flattenRows(data, {
      rowKey: (r: any) => r.id,
      childrenKey: 'children',
      expandedRowKeys: new Set(['a']),
      hasExpandedRowRender: false,
      keepDOM: true,
    });
    expect(result[1]!.displayNone).toBe(false);
  });
});

describe('toggleExpandedRow', () => {
  it('未展开 -> 展开', () => {
    expect(toggleExpandedRow(new Set(), 'a')).toEqual(new Set(['a']));
  });

  it('已展开 -> 收起', () => {
    expect(toggleExpandedRow(new Set(['a']), 'a')).toEqual(new Set());
  });
});

describe('collectAllExpandableRowKeys', () => {
  it('只收集有子节点的行 key，叶子节点不收集', () => {
    const data = [
      { id: 'a', children: [{ id: 'a1' }, { id: 'a2' }] },
      { id: 'b' },
    ];
    const keys = collectAllExpandableRowKeys(data, (r: any) => r.id, 'children');
    expect(keys).toEqual(['a']);
  });

  it('多层嵌套：每一层含子节点的行都收集', () => {
    const data = [
      { id: 'a', children: [{ id: 'a1', children: [{ id: 'a1a' }] }] },
    ];
    const keys = collectAllExpandableRowKeys(data, (r: any) => r.id, 'children');
    expect(keys).toEqual(['a', 'a1']);
  });

  it('无数据返回空数组', () => {
    expect(collectAllExpandableRowKeys([], (r: any) => r.id, 'children')).toEqual([]);
  });
});
