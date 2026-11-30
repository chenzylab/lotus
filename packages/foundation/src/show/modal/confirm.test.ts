import { describe, expect, it, vi } from 'vitest';
import { ModalConfirmFoundation, type ModalConfirmState } from './confirm.js';

function setup() {
  const states: ModalConfirmState[] = [];
  const foundation = new ModalConfirmFoundation((state) => states.push(state));
  return { foundation, states };
}

function deferred() {
  let resolve!: (value?: unknown) => void;
  let reject!: (reason?: unknown) => void;
  const promise = new Promise((yes, no) => { resolve = yes; reject = no; });
  return { promise, resolve, reject };
}

async function settle() { await Promise.resolve(); await Promise.resolve(); }

describe('ModalConfirmFoundation', () => {
  it.each([undefined, false, true, 0, '保留上游同步返回语义'])('同步结果 %s 请求关闭', (result) => {
    const { foundation, states } = setup();
    foundation.invoke('ok', () => result);
    expect(states.at(-1)).toEqual({ visible: false, pending: null });
  });

  it('同步异常传播且不关闭，允许重试', () => {
    const { foundation, states } = setup();
    expect(() => foundation.invoke('ok', () => { throw new Error('失败'); })).toThrow('失败');
    expect(states).toHaveLength(0);
    foundation.invoke('ok');
    expect(states.at(-1)?.visible).toBe(false);
  });

  it.each(['ok', 'cancel'] as const)('%s 等待中显示对应 loading，成功后关闭', async (kind) => {
    const { foundation, states } = setup();
    const task = deferred();
    foundation.invoke(kind, () => task.promise);
    expect(states.at(-1)).toEqual({ visible: true, pending: kind });
    task.resolve(false);
    await settle();
    expect(states.at(-1)).toEqual({ visible: false, pending: null });
  });

  it.each(['ok', 'cancel'] as const)('%s 拒绝被处理，保留弹窗并可重试', async (kind) => {
    const { foundation, states } = setup();
    const task = deferred();
    foundation.invoke(kind, () => task.promise);
    task.reject(new Error('预期拒绝'));
    await settle();
    expect(states.at(-1)).toEqual({ visible: true, pending: null });
    foundation.invoke(kind);
    expect(states.at(-1)?.visible).toBe(false);
  });

  it('等待期间阻止重复确认和取消', async () => {
    const { foundation } = setup();
    const task = deferred();
    const callback = vi.fn();
    foundation.invoke('ok', () => task.promise);
    foundation.invoke('ok', callback);
    foundation.invoke('cancel', callback);
    expect(callback).not.toHaveBeenCalled();
    task.reject();
    await settle();
    foundation.invoke('cancel', callback);
    expect(callback).toHaveBeenCalledOnce();
  });

  it('destroy 不等待在途 Promise，迟到结果不写状态', async () => {
    const { foundation, states } = setup();
    const task = deferred();
    foundation.invoke('ok', () => task.promise);
    foundation.close();
    const count = states.length;
    task.resolve();
    await settle();
    expect(states).toHaveLength(count);
    expect(states.at(-1)?.visible).toBe(false);
  });

  it('关闭及 dispose 幂等，关闭后不再触发业务回调', () => {
    const { foundation, states } = setup();
    const callback = vi.fn();
    foundation.close();
    foundation.close();
    foundation.dispose();
    foundation.dispose();
    foundation.invoke('cancel', callback);
    expect(callback).not.toHaveBeenCalled();
    expect(states).toHaveLength(1);
  });

  it('dispose 后迟到的 reject 不再通知宿主', async () => {
    const { foundation, states } = setup();
    const task = deferred();
    foundation.invoke('cancel', () => task.promise);
    foundation.dispose();
    task.reject();
    await settle();
    expect(states).toHaveLength(1);
  });

  it('兼容 thenable，同步 fulfilled 也经过 Promise 调度', async () => {
    const { foundation, states } = setup();
    foundation.invoke('ok', () => ({ then: (resolve: () => void) => resolve() }));
    expect(states.at(-1)?.pending).toBe('ok');
    await settle();
    expect(states.at(-1)?.visible).toBe(false);
  });
});
