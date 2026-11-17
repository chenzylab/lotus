import { DragMove } from '@lotus/ripple';

export function BasicDragMoveDemo() {
    // DragMove 是绝对定位，外层需要定位上下文并预留高度
    return <div style={{ position: 'relative', height: '160px' }}>
        <DragMove>
            <div style={{
                width: '80px',
                height: '80px',
                background: 'var(--lotus-color-primary)',
                color: '#fff',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                borderRadius: 'var(--lotus-border-radius-medium)',
                userSelect: 'none',
            }}>
                拖我
            </div>
        </DragMove>
    </div>;
}
