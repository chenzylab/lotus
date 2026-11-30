import { effect, track } from 'ripple';
import { Toast, ToastFactory, Button, Space, type ToastApi, type ToastConfig } from '@lotus/ripple';

export function FactoryToastDemo() @{
    let containerA: HTMLDivElement;
    let containerB: HTMLDivElement;
    let sharedContainer: HTMLDivElement;
    const closed = track({ a: 0, b: 0 });
    const configA: ToastConfig = { top: 80, left: 24, theme: 'light', duration: 0, getPopupContainer: () => containerA };
    const configB: ToastConfig = { top: 80, right: 24, theme: 'normal', duration: 0, getPopupContainer: () => containerB };
    const first: ToastApi = ToastFactory.create(configA);
    const second: ToastApi = ToastFactory.create(configB);
    const onCloseA = () => { closed.value = { ...closed.value, a: closed.value.a + 1 }; };
    const onCloseB = () => { closed.value = { ...closed.value, b: closed.value.b + 1 }; };
    const openA = () => first.info({ id: 'shared-id', content: '实例 A 消息', showClose: true, onClose: onCloseA });
    const openB = () => second.success({ id: 'shared-id', content: '实例 B 消息', showClose: true, onClose: onCloseB });
    const openDefault = () => Toast.warning({ id: 'shared-id', content: '默认 Toast 消息', duration: 0, showClose: true });
    effect(() => () => {
        first.destroyAll();
        second.destroyAll();
        Toast.close('shared-id');
    });

    <>
        <div data-toast-factory>
            <Space wrap>
                <Button onClick={() => { openA(); openB(); openDefault(); }}>同时打开三个实例</Button>
                <Button onClick={openA}>打开 A</Button>
                <Button onClick={openB}>打开 B</Button>
                <Button onClick={() => first.close('shared-id')}>关闭 A</Button>
                <Button onClick={() => second.close('shared-id')}>关闭 B</Button>
                <Button onClick={() => first.destroyAll()}>销毁 A</Button>
                <Button onClick={() => second.destroyAll()}>销毁 B</Button>
                <Button onClick={() => Toast.destroyAll()}>销毁默认实例</Button>
                <Button onClick={() => first.config({ top: 160, zIndex: 2222, theme: 'normal', duration: 1 })}>配置 A</Button>
                <Button onClick={() => first.error({ id: 'configured', content: 'A 配置后的消息', showClose: true })}>A 使用新默认值</Button>
                <Button onClick={() => first.warning({ id: 'override', content: 'A 单次覆盖消息', duration: 0, theme: 'light', top: 200 })}>A 单次覆盖默认值</Button>
                <Button onClick={() => {
                    first.config({ getPopupContainer: () => sharedContainer });
                    second.config({ getPopupContainer: () => sharedContainer });
                }}>切换到共享容器</Button>
                <Button onClick={() => first.info({ id: 'extra', content: 'A 单条指定容器', duration: 0, getPopupContainer: () => containerB })}>A 单条指定容器</Button>
                <Button onClick={() => first.info({ id: 'shared-id', content: 'A 同 ID 更新', duration: 0, getPopupContainer: () => containerB })}>A 更新同 ID</Button>
                <Button onClick={() => first.info({ id: 'timed', content: 'A 自动关闭消息', duration: 0.5, onClose: onCloseA })}>A 自动关闭</Button>
                <Button onClick={() => second.info({ id: 'timed', content: 'B 自动关闭消息', duration: 2, onClose: onCloseB })}>B 自动关闭</Button>
                <Button onClick={() => first.info({
                    id: 'reopen', content: 'A 关闭后重开', duration: 0, showClose: true,
                    onClose: () => {
                        onCloseA();
                        first.success({ id: 'reopen', content: 'A 回调重新打开', duration: 0, showClose: true, getPopupContainer: () => containerB });
                    },
                })}>A 关闭回调重开</Button>
                <Button onClick={() => first.close('reopen')}>关闭 A 重开消息</Button>
                <Button onClick={() => first.config({ getPopupContainer: () => null })}>A 使用 body 容器</Button>
            </Space>
            <p role="status">关闭回调：A {closed.value.a} / B {closed.value.b}</p>
            <div class="demo-toast-containers">
                <div class="demo-toast-container" data-toast-container="a" ref={(node: HTMLDivElement) => { containerA = node; }}>A 挂载容器</div>
                <div class="demo-toast-container" data-toast-container="b" ref={(node: HTMLDivElement) => { containerB = node; }}>B 挂载容器</div>
                <div class="demo-toast-container" data-toast-container="shared" ref={(node: HTMLDivElement) => { sharedContainer = node; }}>共享挂载容器</div>
            </div>
        </div>
        <style>
            .demo-toast-containers { display: flex; flex-wrap: wrap; gap: var(--lotus-spacing-base); }
            .demo-toast-container { padding: var(--lotus-spacing-base); border: 1px dashed var(--lotus-color-border); border-radius: var(--lotus-border-radius-medium); color: var(--lotus-color-text-1); }
        </style>
    </>
}
