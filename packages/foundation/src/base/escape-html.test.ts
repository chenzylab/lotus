import { describe, it, expect } from 'vitest';
import { escapeHtmlInMarkdown } from './escape-html.js';

describe('escapeHtmlInMarkdown', () => {
  it('普通文本里的 < 转义', () => {
    expect(escapeHtmlInMarkdown('用 <AgentChat /> 组件')).toBe('用 &lt;AgentChat /> 组件');
  });
  it('行内代码保持原样，代码外照常转义', () => {
    expect(escapeHtmlInMarkdown('a `<b>` <c>')).toBe('a `<b>` &lt;c>');
  });
  it('多反引号行内代码按相同数量配对', () => {
    expect(escapeHtmlInMarkdown('``x ` <y>`` <z>')).toBe('``x ` <y>`` &lt;z>');
  });
  it('未闭合的反引号当普通文本，后续 < 仍转义', () => {
    expect(escapeHtmlInMarkdown('` <a>')).toBe('` &lt;a>');
  });
  it('围栏代码块内部不转义，闭合后恢复转义', () => {
    const src = '```html\n<div>\n```\n<p>';
    expect(escapeHtmlInMarkdown(src)).toBe('```html\n<div>\n```\n&lt;p>');
  });
  it('~~~ 围栏同样生效，且关闭围栏需不短于开启长度', () => {
    const src = '~~~~\n<a>\n~~~\n<b>\n~~~~\n<c>';
    expect(escapeHtmlInMarkdown(src)).toBe('~~~~\n<a>\n~~~\n<b>\n~~~~\n&lt;c>');
  });
});
