import { track } from 'ripple';
import { Modal, Button, TypographyText } from '@lotus/ripple';

export function PopupContainerModalDemo() @{
    const visible = track<boolean>(false);
    const containerNode = track<HTMLDivElement | null>(null);

    <div
        ref={containerNode.value}
        style={{ position: 'relative', width: '320px', height: '160px', border: '1px dashed var(--lotus-color-border)', overflow: 'hidden' }}
    >
        <Button onClick={() => { visible.value = true; }}>打开挂载到虚线容器的 Modal</Button>
        <Modal
            visible={visible}
            title="挂载到自定义容器"
            getPopupContainer={() => containerNode.value as HTMLElement}
            onOk={() => { visible.value = false; }}
            onCancel={() => { visible.value = false; }}
            aria-label="getPopupContainer 示例"
        >
            <TypographyText>遮罩与内容都挂载在虚线容器内部（position: absolute 相对定位）。</TypographyText>
        </Modal>
    </div>
}
