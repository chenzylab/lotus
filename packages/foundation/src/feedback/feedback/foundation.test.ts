import { describe, it, expect, vi } from 'vitest';
import {
  FeedbackFoundation,
  initialFeedbackState,
  canSubmitFeedback,
  type FeedbackState,
} from './foundation.js';

function setup(initial: Partial<FeedbackState> = {}) {
  let state: FeedbackState = { ...initialFeedbackState(), ...initial };
  const foundation = new FeedbackFoundation({
    getState: () => state,
    setState: (patch) => {
      state = { ...state, ...patch };
    },
  });
  return { foundation, state: () => state };
}

describe('FeedbackFoundation', () => {
  it('空值禁用，数值零与非空选择可提交', () => {
    for (const value of [null, '', []]) expect(canSubmitFeedback(value)).toBe(false);
    for (const value of [0, ' ', ['a'], { emoji: '😞' }])
      expect(canSubmitFeedback(value)).toBe(true);
  });

  it('非受控修改写入并通知；受控修改仅通知', () => {
    const { foundation, state } = setup();
    const notify = vi.fn();
    foundation.change('first', false, notify);
    expect(state().value).toBe('first');
    foundation.change('rejected', true, notify);
    expect(state().value).toBe('first');
    expect(notify.mock.calls).toEqual([['first'], ['rejected']]);
  });

  it('切换表情清除旧原因，差评输入保留表情', () => {
    const { foundation, state } = setup();
    foundation.change({ emoji: '😞' }, false);
    foundation.changeReason('慢');
    expect(state().value).toEqual({ emoji: '😞', text: '慢' });
    foundation.change({ emoji: '😃' }, false);
    expect(state().value).toEqual({ emoji: '😃' });
  });

  it('同步提交/取消成功清空内部值，不发送额外值变化通知', () => {
    const { foundation, state } = setup({ value: 'feedback' });
    const submit = vi.fn();
    foundation.invoke('confirm', submit);
    expect(submit).toHaveBeenCalledOnce();
    expect(state().value).toBeNull();
    foundation.change('next', false);
    foundation.invoke('cancel');
    expect(state().value).toBeNull();
  });

  it('异步提交等待期间防止重复提交和取消，成功后清空', async () => {
    const { foundation, state } = setup({ value: ['a'] });
    let resolve!: () => void;
    const action = vi.fn(
      () =>
        new Promise<void>((done) => {
          resolve = done;
        }),
    );
    const pending = foundation.invoke('confirm', action);
    foundation.invoke('confirm', action);
    foundation.invoke('cancel', action);
    expect(action).toHaveBeenCalledOnce();
    expect(state().confirmLoading).toBe(true);
    expect(state().value).toEqual(['a']);
    resolve();
    await pending;
    expect(state().value).toBeNull();
    expect(state().confirmLoading).toBe(false);
  });

  it.each(['confirm', 'cancel'] as const)(
    '异步 %s 失败保留值并退出加载，允许重试',
    async (kind) => {
      const { foundation, state } = setup({ value: 'keep' });
      await expect(
        foundation.invoke(kind, () => Promise.reject(new Error('failed'))),
      ).rejects.toThrow('failed');
      expect(state()).toEqual({ value: 'keep', confirmLoading: false, cancelLoading: false });
      foundation.invoke(kind);
      expect(state().value).toBeNull();
    },
  );

  it('同步异常不清空输入', () => {
    const { foundation, state } = setup({ value: 'keep' });
    expect(() =>
      foundation.invoke('confirm', () => {
        throw new Error('sync');
      }),
    ).toThrow('sync');
    expect(state().value).toBe('keep');
  });

  it('卸载后异步完成不再写入宿主状态', async () => {
    const { foundation, state } = setup({ value: 'keep' });
    let resolve!: () => void;
    const pending = foundation.invoke(
      'confirm',
      () =>
        new Promise<void>((done) => {
          resolve = done;
        }),
    );
    foundation.destroy();
    resolve();
    await pending;
    expect(state().value).toBe('keep');
  });
});
