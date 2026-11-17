import { describe, it, expect } from 'vitest';
import {
  isImageFile,
  buildSendContent,
  appendDivider,
  deleteMessageById,
  toggleLike,
  toggleDislike,
  resetLastMessage,
  getUploadFlags,
  isSendDisabled,
  shouldSendOnEnter,
  isGenerating,
  shouldAutoScroll,
  shouldShowBackBottom,
  messageText,
  isContinueSend,
  getActionFlags,
  contentClassNames,
  type ChatMessage,
} from './chat-message.js';

const m = (over: Partial<ChatMessage>): ChatMessage => ({ id: 'x', role: 'assistant', ...over });

describe('isImageFile', () => {
  it('按 MIME 或后缀判断', () => {
    expect(isImageFile('a.bin', 'image/png')).toBe(true);
    expect(isImageFile('photo.JPG', undefined)).toBe(true);
    expect(isImageFile('doc.pdf', 'application/pdf')).toBe(false);
  });
});

describe('buildSendContent', () => {
  it('无附件时原样返回文本', () => {
    expect(buildSendContent('hi', [])).toBe('hi');
  });
  it('有附件时组装多模态：文本在前，图片转 image_url，其余转 file_url', () => {
    const content = buildSendContent('看看', [
      { uid: '1', name: 'a.png', url: 'u1' },
      { uid: '2', name: 'b.pdf', url: 'u2', size: '3KB', fileInstance: { type: 'application/pdf' } },
    ]);
    expect(content).toEqual([
      { type: 'text', text: '看看' },
      { type: 'image_url', image_url: { url: 'u1' } },
      { type: 'file_url', file_url: { url: 'u2', name: 'b.pdf', size: '3KB', type: 'application/pdf' } },
    ]);
  });
  it('只有附件没有文本时不插入空文本片段', () => {
    expect(buildSendContent('', [{ uid: '1', name: 'a.png', url: 'u' }])).toEqual([{ type: 'image_url', image_url: { url: 'u' } }]);
  });
});

describe('appendDivider', () => {
  it('末尾追加分隔线', () => {
    const next = appendDivider([m({ id: 'a' })], 'd', 1);
    expect(next?.[1]).toEqual({ id: 'd', role: 'divider', createAt: 1 });
  });
  it('末尾已是分隔线时返回 null；空列表可以追加', () => {
    expect(appendDivider([m({ role: 'divider' })], 'd')).toBeNull();
    expect(appendDivider([], 'd')).toHaveLength(1);
  });
});

describe('点赞 / 点踩（对齐 Semi：操作一方总是清掉另一方）', () => {
  const chats = [m({ id: 'a', like: false, dislike: true })];
  it('toggleLike 切换 like 并清 dislike', () => {
    expect(toggleLike(chats, 'a')[0]).toMatchObject({ like: true, dislike: false });
  });
  it('toggleDislike 切换 dislike 并清 like', () => {
    expect(toggleDislike([m({ id: 'a', like: true })], 'a')[0]).toMatchObject({ like: false, dislike: true });
  });
  it('deleteMessageById 按 id 删除且不改原数组', () => {
    const src = [m({ id: 'a' }), m({ id: 'b' })];
    expect(deleteMessageById(src, 'a').map((x) => x.id)).toEqual(['b']);
    expect(src).toHaveLength(2);
  });
});

describe('resetLastMessage', () => {
  it('最后一条换新 id、清空内容、状态置 loading，其余不变', () => {
    const next = resetLastMessage([m({ id: 'a' }), m({ id: 'b', content: 'old', status: 'complete' })], 'n', 5);
    expect(next[0].id).toBe('a');
    expect(next[1]).toMatchObject({ id: 'n', content: '', status: 'loading', createAt: 5, role: 'assistant' });
  });
  it('空列表原样返回', () => {
    expect(resetLastMessage([], 'n')).toEqual([]);
  });
});

describe('getUploadFlags', () => {
  it('缺省全部开启；布尔值统一应用；对象缺省项为 true', () => {
    expect(getUploadFlags()).toEqual({ dragUpload: true, clickUpload: true, pasteUpload: true });
    expect(getUploadFlags(false)).toEqual({ dragUpload: false, clickUpload: false, pasteUpload: false });
    expect(getUploadFlags({ dragUpload: false })).toEqual({ dragUpload: false, clickUpload: true, pasteUpload: true });
  });
});

describe('isSendDisabled', () => {
  it('显式 canSend 优先', () => {
    expect(isSendDisabled({ content: '', attachments: [], canSend: true })).toBe(false);
    expect(isSendDisabled({ content: 'x', attachments: [], canSend: false })).toBe(true);
  });
  it('生成中、无内容、或附件未上传成功时禁用', () => {
    expect(isSendDisabled({ content: 'x', attachments: [], disableSend: true })).toBe(true);
    expect(isSendDisabled({ content: '', attachments: [] })).toBe(true);
    expect(isSendDisabled({ content: '', attachments: [{ uid: '1', status: 'uploading' }] })).toBe(true);
    expect(isSendDisabled({ content: '', attachments: [{ uid: '1', status: 'success' }] })).toBe(false);
  });
});

describe('shouldSendOnEnter', () => {
  it('enter 模式 Shift+Enter 换行；shift+enter 模式纯 Enter 换行', () => {
    expect(shouldSendOnEnter('enter', false)).toBe(true);
    expect(shouldSendOnEnter('enter', true)).toBe(false);
    expect(shouldSendOnEnter('shift+enter', true)).toBe(true);
    expect(shouldSendOnEnter('shift+enter', false)).toBe(false);
  });
});

describe('isGenerating / shouldAutoScroll / shouldShowBackBottom', () => {
  it('loading 与 incomplete 视为生成中', () => {
    expect(isGenerating(m({ status: 'loading' }))).toBe(true);
    expect(isGenerating(m({ status: 'incomplete' }))).toBe(true);
    expect(isGenerating(m({ status: 'complete' }))).toBe(false);
    expect(isGenerating(undefined)).toBe(false);
  });
  it('追加新末条、末条生成中或状态变化时自动滚动', () => {
    const a = m({ id: 'a', status: 'complete' });
    expect(shouldAutoScroll([a], [a, m({ id: 'b' })])).toBe(true);
    expect(shouldAutoScroll([], [a])).toBe(true);
    expect(shouldAutoScroll([m({ id: 'a', status: 'loading' })], [m({ id: 'a', status: 'incomplete' })])).toBe(true);
    expect(shouldAutoScroll([a], [{ ...a }])).toBe(false);
    expect(shouldAutoScroll([a], [a])).toBe(false);
  });
  it('离底部超过 100px 时显示回到底部', () => {
    expect(shouldShowBackBottom(1000, 0, 500)).toBe(true);
    expect(shouldShowBackBottom(1000, 420, 500)).toBe(false);
  });
});

describe('messageText / isContinueSend', () => {
  it('多模态内容拼接 text', () => {
    expect(messageText('a')).toBe('a');
    expect(messageText([{ type: 'text', text: 'x' }, { type: 'image_url', image_url: { url: 'u' } }, { type: 'text', text: 'y' }])).toBe('xy');
    expect(messageText(undefined)).toBe('');
  });
  it('与上一条同角色才算连续发言', () => {
    expect(isContinueSend(m({ role: 'user' }), m({ role: 'user' }))).toBe(true);
    expect(isContinueSend(m({ role: 'user' }), m({ role: 'assistant' }))).toBe(false);
    expect(isContinueSend(undefined, m({}))).toBe(false);
  });
});

describe('getActionFlags', () => {
  it('完成的助手末条：复制、反馈、重新生成都有，且常驻显示', () => {
    expect(getActionFlags(m({ status: 'complete' }), true)).toEqual({ copy: true, feedback: true, reset: true, finished: true, alwaysShow: true });
  });
  it('用户消息无反馈与重新生成；缺省状态视为 complete', () => {
    expect(getActionFlags(m({ role: 'user' }), true)).toMatchObject({ copy: true, feedback: false, reset: false });
  });
  it('生成中的末条：无复制/反馈，未结束，不常驻', () => {
    expect(getActionFlags(m({ status: 'incomplete' }), true)).toEqual({ copy: false, feedback: false, reset: true, finished: false, alwaysShow: false });
  });
  it('出错的消息：结束但不可复制/反馈', () => {
    expect(getActionFlags(m({ status: 'error' }), false)).toMatchObject({ copy: false, feedback: false, finished: true });
  });
});

describe('contentClassNames', () => {
  const p = 'x';
  it('bubble：所有角色带气泡，用户额外带 -user', () => {
    expect(contentClassNames('bubble', 'assistant', 'complete', p)).toEqual(['x-content', 'x-content-bubble']);
    expect(contentClassNames('bubble', 'user', 'complete', p)).toEqual(['x-content', 'x-content-bubble', 'x-content-user']);
  });
  it('userBubble：只有用户带气泡；noBubble 都不带', () => {
    expect(contentClassNames('userBubble', 'assistant', 'complete', p)).toEqual(['x-content']);
    expect(contentClassNames('userBubble', 'user', 'complete', p)).toEqual(['x-content', 'x-content-userBubble', 'x-content-user']);
    expect(contentClassNames('noBubble', 'user', 'error', p)).toEqual(['x-content']);
  });
  it('出错且有气泡时带 -error', () => {
    expect(contentClassNames('bubble', 'assistant', 'error', p)).toContain('x-content-error');
  });
});
