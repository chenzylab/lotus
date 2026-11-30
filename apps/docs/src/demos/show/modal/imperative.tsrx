import { track, effect } from 'ripple';
import { Modal, Button, Space, type ModalConfirmProps, type ModalConfirmResult, type ModalConfirmType } from '@lotus/ripple';

export function ImperativeModalDemo() @{
    const status = track('尚未打开');
    const declarationVisible = track(false);
    let current: ModalConfirmResult | undefined;
    const handles = new Set<ModalConfirmResult>();
    let customContainer: HTMLDivElement;
    let resolveTask: (() => void) | undefined;
    let rejectTask: ((reason?: unknown) => void) | undefined;
    let okCount = 0;
    let cancelCount = 0;
    let closeCount = 0;

    function report() { status.value = `确认 ${okCount}；取消 ${cancelCount}；关闭 ${closeCount}`; }
    function pending() {
        return new Promise<void>((resolve, reject) => { resolveTask = resolve; rejectTask = reject; });
    }
    function open(type: ModalConfirmType, extra: ModalConfirmProps = {}) {
        const handle = Modal[type]({
            title: `命令式 ${type}`,
            content: '这是一条命令式弹窗。',
            onOk: (event) => { okCount++; status.value = `确认事件 ${event.type}`; return false; },
            onCancel: () => { cancelCount++; report(); },
            afterClose: () => { closeCount++; report(); handles.delete(handle); },
            ...extra,
        });
        handles.add(handle);
        current = handle;
    }
    function ManagedContent() @{
        <div>
            <p>输入内容后更新配置，输入节点和焦点保持。</p>
            <input aria-label="命令式输入" />
            <Space wrap>
                <Button onClick={() => current?.update({ title: '更新后的标题', width: 600, okText: '保存更新', okButtonProps: { type: 'warning' } })}>更新当前配置</Button>
                <Button onClick={() => current?.update({ content: '更新后的正文', footer: null, width: 480 })}>替换正文与隐藏页脚</Button>
                <Button onClick={() => current?.update({ getPopupContainer: () => customContainer })}>迁移到自定义容器</Button>
                <Button onClick={() => {
                    const handle = current;
                    handle?.update({
                        onOk: () => { okCount += 10; },
                        afterClose: () => { closeCount += 10; report(); if (handle) handles.delete(handle); },
                    });
                }}>替换确认与关闭回调</Button>
                <Button onClick={() => { if (resolveTask) resolveTask(); }}>完成异步操作</Button>
                <Button onClick={() => { if (rejectTask) rejectTask(new Error('示例拒绝')); }}>拒绝异步操作</Button>
                <Button onClick={() => current?.destroy()}>销毁当前实例</Button>
                <Button onClick={() => Modal.destroyAll()}>销毁全部命令式实例</Button>
                <Button onClick={() => { declarationVisible.value = true; }}>打开声明式对照</Button>
                <Button onClick={() => open('info', { title: '第二个命令式弹窗', content: <ManagedContent /> })}>再打开一个实例</Button>
            </Space>
        </div>
    }

    effect(() => () => { for (const handle of handles) handle.destroy(); });

    <div data-modal-methods>
        <Space wrap>
            @for (const type of ['info', 'success', 'warning', 'error', 'confirm'] as const; key type) {
                <Button onClick={() => open(type)}>命令式 {type}</Button>
            }
            <Button onClick={() => open('confirm', { content: <ManagedContent /> })}>打开可更新实例</Button>
            <Button onClick={() => open('confirm', { content: <ManagedContent />, onOk: () => { okCount++; report(); return pending(); } })}>打开异步确认实例</Button>
            <Button onClick={() => open('confirm', { content: <ManagedContent />, onCancel: () => { cancelCount++; report(); return pending(); } })}>打开异步取消实例</Button>
            <Button onClick={() => open('warning', { motion: false, content: <ManagedContent /> })}>打开无动画实例</Button>
            <Button onClick={() => open('info', { getPopupContainer: () => customContainer, content: <ManagedContent /> })}>打开自定义容器实例</Button>
            <Button onClick={() => open('confirm', { icon: null, content: 0 })}>打开无图标零正文实例</Button>
            <Button onClick={() => open('confirm', { onOk: () => { current?.destroy(); current?.destroy(); } })}>打开重复销毁实例</Button>
            <Button onClick={() => {
                for (let i = 0; i < 100; i++) {
                    const handle = Modal.info({ motion: false, afterClose: () => { closeCount++; report(); } });
                    handle.destroy();
                    handle.update({ title: '关闭后更新不生效' });
                }
            }}>批量创建并立即销毁 100 次</Button>
            <Button onClick={() => open('confirm', { content: <ManagedContent />, afterClose: () => { closeCount++; report(); open('success', { title: '关闭后重新打开' }); } })}>打开关闭后重开实例</Button>
        </Space>
        <Modal visible={declarationVisible} title="声明式对照" onOk={() => { declarationVisible.value = false; }} onCancel={() => { declarationVisible.value = false; }}>
            <Button onClick={() => Modal.destroyAll()}>仅关闭命令式实例</Button>
        </Modal>
        <p role="status">{status.value}</p>
        <div data-modal-container ref={(node: HTMLDivElement) => { customContainer = node; }} style={{ position: 'relative', height: '320px', border: '1px dashed var(--lotus-color-border)' }} />
    </div>
}
