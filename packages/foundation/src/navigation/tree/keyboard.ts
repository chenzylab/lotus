import type { FlatTreeNode } from './tree-data.js';

/**
 * Tree 键盘导航（WAI-ARIA Tree View 模式）：根据当前聚焦节点与按键，算出要执行的动作。
 * 纯函数，只依赖摊平后的可见节点列表；渲染层负责落实焦点移动/展开/选中。
 * Semi Tree 没有键盘导航，lotus 按 a11y 验收标准补齐。
 */
export type TreeKeyboardAction =
  | { type: 'focus'; key: string }
  | { type: 'expand'; key: string }
  | { type: 'collapse'; key: string }
  | { type: 'select'; key: string };

export function getTreeKeyboardAction(
  nodes: FlatTreeNode[],
  currentKey: string | null,
  key: string,
  isExpanded: (key: string) => boolean,
  canExpand: (node: FlatTreeNode) => boolean = (node) => node.hasChildren,
): TreeKeyboardAction | null {
  if (nodes.length === 0) return null;
  const index = currentKey === null ? -1 : nodes.findIndex((n) => n.key === currentKey);
  const current = index >= 0 ? nodes[index]! : null;

  switch (key) {
    case 'ArrowDown': {
      const next = nodes[index + 1];
      return next ? { type: 'focus', key: next.key } : null;
    }
    case 'ArrowUp': {
      if (index <= 0) return index === -1 ? { type: 'focus', key: nodes[0]!.key } : null;
      return { type: 'focus', key: nodes[index - 1]!.key };
    }
    case 'Home':
      return { type: 'focus', key: nodes[0]!.key };
    case 'End':
      return { type: 'focus', key: nodes[nodes.length - 1]!.key };
    case 'ArrowRight': {
      if (!current || !canExpand(current)) return null;
      if (!isExpanded(current.key)) return { type: 'expand', key: current.key };
      const child = nodes[index + 1];
      return child && child.level === current.level + 1 ? { type: 'focus', key: child.key } : null;
    }
    case 'ArrowLeft': {
      if (!current) return null;
      if (canExpand(current) && isExpanded(current.key)) return { type: 'collapse', key: current.key };
      for (let i = index - 1; i >= 0; i--) {
        if (nodes[i]!.level === current.level - 1) return { type: 'focus', key: nodes[i]!.key };
      }
      return null;
    }
    case 'Enter':
    case ' ':
      return current && !current.disabled ? { type: 'select', key: current.key } : null;
    default:
      return null;
  }
}
