export interface ModalConfirmState {
  visible: boolean;
  pending: 'ok' | 'cancel' | null;
}

/** 命令式弹窗的关闭与异步操作生命周期，不持有 DOM 或框架状态。 */
export class ModalConfirmFoundation {
  private state: ModalConfirmState = { visible: true, pending: null };
  private disposed = false;

  constructor(private readonly onChange: (state: ModalConfirmState) => void) {}

  invoke(kind: 'ok' | 'cancel', callback?: () => unknown): void {
    if (this.disposed || !this.state.visible || this.state.pending) return;
    const result = callback?.();
    if (!result || typeof (result as PromiseLike<unknown>).then !== 'function') {
      this.close();
      return;
    }
    this.publish({ visible: true, pending: kind });
    Promise.resolve(result).then(
      () => { if (!this.disposed && this.state.visible) this.close(); },
      () => {
        if (!this.disposed && this.state.visible) this.publish({ visible: true, pending: null });
      },
    );
  }

  close(): void {
    if (this.disposed || !this.state.visible) return;
    this.publish({ visible: false, pending: null });
  }

  dispose(): void {
    this.disposed = true;
  }

  private publish(state: ModalConfirmState): void {
    this.state = state;
    this.onChange({ ...state });
  }
}
