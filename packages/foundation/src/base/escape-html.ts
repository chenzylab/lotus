/**
 * Markdown 文本里的 `<` 转义为 `&lt;`，但保留围栏代码块与行内代码不动
 * （思路参照 Semi semi-foundation/utils/escapeHtml.ts，按 lotus 规范改写）。
 *
 * 用途：MarkdownRender 会丢弃原始 HTML 节点，用户输入里形如 `<AgentChat />`
 * 的文本会整段消失；先转义后它会被当作普通文本显示。
 */
export function escapeHtmlInMarkdown(text: string): string {
  const lines = text.split('\n');
  const out: string[] = [];
  let fenceChar: string | null = null;
  let fenceLen = 0;

  for (const line of lines) {
    if (fenceChar !== null) {
      out.push(line);
      const trimmed = line.trimEnd();
      if (trimmed.length >= fenceLen && trimmed === fenceChar.repeat(trimmed.length)) {
        fenceChar = null;
      }
      continue;
    }
    const fence = line.match(/^(`{3,}|~{3,})/);
    const marker = fence?.[1];
    if (marker) {
      fenceChar = marker.charAt(0);
      fenceLen = marker.length;
      out.push(line);
    } else {
      out.push(escapeOutsideInlineCode(line));
    }
  }
  return out.join('\n');
}

/** 单行内转义 `<`，跳过成对反引号包裹的行内代码（反引号数量需一致）。 */
function escapeOutsideInlineCode(line: string): string {
  const parts: string[] = [];
  let i = 0;
  while (i < line.length) {
    const ch = line[i];
    if (ch === '`') {
      const start = i;
      while (i < line.length && line[i] === '`') i++;
      const closer = line.slice(start, i);
      const closeAt = line.indexOf(closer, i);
      if (closeAt !== -1) {
        parts.push(line.slice(start, closeAt + closer.length));
        i = closeAt + closer.length;
      } else {
        parts.push(closer);
      }
    } else if (ch === '<') {
      parts.push('&lt;');
      i++;
    } else {
      let end = i;
      while (end < line.length && line[end] !== '<' && line[end] !== '`') end++;
      parts.push(line.slice(i, end));
      i = end;
    }
  }
  return parts.join('');
}
