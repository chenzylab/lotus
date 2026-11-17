import { describe, it, expect } from 'vitest';
import { getTreeKeyboardAction } from './keyboard.js';
import type { FlatTreeNode } from './tree-data.js';

const n = (key: string, level: number, hasChildren = false, disabled = false): FlatTreeNode =>
  ({ key, label: key, level, hasChildren, isLeaf: !hasChildren, disabled, data: { key } as any });

// a(展开) > a1, a2(收起)；b
const nodes = [n('a', 0, true), n('a1', 1), n('a2', 1, true), n('b', 0, false, true)];
const expanded = new Set(['a']);
const isExp = (k: string) => expanded.has(k);

describe('getTreeKeyboardAction', () => {
  it('ArrowDown/ArrowUp 在可见节点间移动，边界返回 null', () => {
    expect(getTreeKeyboardAction(nodes, 'a', 'ArrowDown', isExp)).toEqual({ type: 'focus', key: 'a1' });
    expect(getTreeKeyboardAction(nodes, 'b', 'ArrowDown', isExp)).toBeNull();
    expect(getTreeKeyboardAction(nodes, 'a1', 'ArrowUp', isExp)).toEqual({ type: 'focus', key: 'a' });
    expect(getTreeKeyboardAction(nodes, 'a', 'ArrowUp', isExp)).toBeNull();
  });

  it('Home/End 跳到首尾', () => {
    expect(getTreeKeyboardAction(nodes, 'a2', 'Home', isExp)).toEqual({ type: 'focus', key: 'a' });
    expect(getTreeKeyboardAction(nodes, 'a', 'End', isExp)).toEqual({ type: 'focus', key: 'b' });
  });

  it('ArrowRight：收起的父节点展开，已展开则进入第一个子节点，叶子无动作', () => {
    expect(getTreeKeyboardAction(nodes, 'a2', 'ArrowRight', isExp)).toEqual({ type: 'expand', key: 'a2' });
    expect(getTreeKeyboardAction(nodes, 'a', 'ArrowRight', isExp)).toEqual({ type: 'focus', key: 'a1' });
    expect(getTreeKeyboardAction(nodes, 'a1', 'ArrowRight', isExp)).toBeNull();
  });

  it('ArrowLeft：展开的节点收起，否则回到父节点，根节点无动作', () => {
    expect(getTreeKeyboardAction(nodes, 'a', 'ArrowLeft', isExp)).toEqual({ type: 'collapse', key: 'a' });
    expect(getTreeKeyboardAction(nodes, 'a2', 'ArrowLeft', isExp)).toEqual({ type: 'focus', key: 'a' });
    expect(getTreeKeyboardAction(nodes, 'b', 'ArrowLeft', isExp)).toBeNull();
  });

  it('Enter/Space 选中，禁用节点不选中', () => {
    expect(getTreeKeyboardAction(nodes, 'a1', 'Enter', isExp)).toEqual({ type: 'select', key: 'a1' });
    expect(getTreeKeyboardAction(nodes, 'a1', ' ', isExp)).toEqual({ type: 'select', key: 'a1' });
    expect(getTreeKeyboardAction(nodes, 'b', 'Enter', isExp)).toBeNull();
  });

  it('canExpand 可覆盖（loadData 懒加载的未加载节点也可展开）', () => {
    expect(getTreeKeyboardAction(nodes, 'a1', 'ArrowRight', isExp, () => true)).toEqual({ type: 'expand', key: 'a1' });
  });

  it('无当前节点时 ArrowUp 聚焦第一个；空列表返回 null', () => {
    expect(getTreeKeyboardAction(nodes, null, 'ArrowUp', isExp)).toEqual({ type: 'focus', key: 'a' });
    expect(getTreeKeyboardAction([], 'a', 'ArrowDown', isExp)).toBeNull();
  });
});
