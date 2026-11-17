import { describe, expect, it } from 'vitest';
import { ChatFoundation, type ChatState } from './foundation.js';

function createFoundation(initial: Partial<ChatState>) {
  let state: ChatState = { chats: [], inputValue: '', attachments: [], ...initial };
  const foundation = new ChatFoundation({
    getState: () => state,
    setState: (patch) => {
      state = { ...state, ...patch };
    },
  });
  return { foundation, getState: () => state };
}

describe('ChatFoundation', () => {
  it('send：非受控时追加用户消息，清空输入与附件，返回原始文本与附件', () => {
    const att = [{ uid: '1', name: 'a.png', url: 'u', status: 'success' }];
    const { foundation, getState } = createFoundation({ inputValue: 'hi', attachments: att });
    const result = foundation.send(undefined, false, false);
    expect(result?.content).toBe('hi');
    expect(result?.attachments).toEqual(att);
    expect(result?.chats).toHaveLength(1);
    expect(result?.chats[0]).toMatchObject({ role: 'user', content: [{ type: 'text', text: 'hi' }, { type: 'image_url', image_url: { url: 'u' } }] });
    expect(getState()).toMatchObject({ inputValue: '', attachments: [] });
    expect(getState().chats).toEqual(result?.chats);
  });

  it('send：受控时不写 chats，但仍清空输入', () => {
    const { foundation, getState } = createFoundation({ inputValue: 'hi' });
    const result = foundation.send(undefined, false, true);
    expect(result?.chats).toHaveLength(1);
    expect(getState().chats).toEqual([]);
    expect(getState().inputValue).toBe('');
  });

  it('send：不可发送时返回 null 且不清空（空输入 / 生成中 / canSend=false）', () => {
    expect(createFoundation({ inputValue: '' }).foundation.send(undefined, false, false)).toBeNull();
    const busy = createFoundation({ inputValue: 'x' });
    expect(busy.foundation.send(undefined, true, false)).toBeNull();
    expect(busy.getState().inputValue).toBe('x');
    expect(createFoundation({ inputValue: 'x' }).foundation.send(false, false, false)).toBeNull();
  });

  it('hintClick：提示作为用户消息发送', () => {
    const { foundation } = createFoundation({});
    expect(foundation.hintClick('你好', false)[0]).toMatchObject({ role: 'user', content: '你好' });
  });

  it('clearContext：追加分隔线，连续两次只追加一次', () => {
    const { foundation, getState } = createFoundation({ chats: [{ id: 'a', role: 'user', content: 'x' }] });
    expect(foundation.clearContext(false)).toHaveLength(2);
    expect(foundation.clearContext(false)).toBeNull();
    expect(getState().chats.map((c) => c.role)).toEqual(['user', 'divider']);
  });

  it('like / dislike / delete / reset 返回新列表并在非受控时落地', () => {
    const { foundation, getState } = createFoundation({
      chats: [
        { id: 'a', role: 'user', content: 'q' },
        { id: 'b', role: 'assistant', content: 'r', status: 'complete' },
      ],
    });
    expect(foundation.likeMessage('b', false)[1].like).toBe(true);
    expect(foundation.dislikeMessage('b', false)[1]).toMatchObject({ like: false, dislike: true });
    const reset = foundation.resetMessage(false);
    expect(reset[1]).toMatchObject({ status: 'loading', content: '' });
    expect(reset[1].id).not.toBe('b');
    expect(foundation.deleteMessage('a', false).map((c) => c.role)).toEqual(['assistant']);
    expect(getState().chats).toHaveLength(1);
  });

  it('removeAttachment 按 uid 删除', () => {
    const { foundation } = createFoundation({ attachments: [{ uid: '1' }, { uid: '2' }] });
    expect(foundation.removeAttachment('1').map((a) => a.uid)).toEqual(['2']);
  });
});
