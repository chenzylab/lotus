import { track } from 'ripple';
import { Tree, type TreeNodeData, type TreeDragEventInfo, type TreeRenderFullLabelProps } from '@lotus/ripple';

function FullLabelDragTree({ mode }: { mode: string }) @{
    const data = track<TreeNodeData[]>([
        { key: 'source', label: '拖动源', disabled: mode === 'disabled', children: [{ key: 'source-child', label: '源后代', isLeaf: true }] },
        { key: 'target', label: '放置目标', children: [{ key: 'target-child', label: '目标后代', isLeaf: true }] },
    ]);
    const events = track<string[]>([]);
    const drop = track('尚未放置');
    function record(name: string, info: TreeDragEventInfo) {
        events.value = [...events.value, `${name}:${info.node.key}`];
    }
    function renderRow(props: TreeRenderFullLabelProps) {
        return <div
            class={props.className}
            style={props.style}
            data-key={String(props.data.key)}
            role="treeitem"
            tabIndex={0}
            aria-label={String(props.data.label)}
            aria-level={props.level + 1}
            aria-expanded={props.data.children?.length ? props.expandStatus.expanded : undefined}
            aria-selected={props.className.includes('lotus-tree-node-selected')}
            aria-disabled={!!props.data.disabled}
            onClick={props.onClick}
            onDblClick={props.onDoubleClick}
            onKeyDown={(event: KeyboardEvent) => {
                if (event.key !== 'Enter' && event.key !== ' ') return;
                event.preventDefault();
                event.stopPropagation();
                props.onClick(event as unknown as MouseEvent);
            }}
        >
            @if (props.data.children?.length) {
                <span data-drag-switcher onClick={props.onExpand} aria-hidden="true">{props.expandStatus.expanded ? '−' : '+'}</span>
            }
            <span>自定义：{props.data.label}</span>
        </div>;
    }
    <section data-tree-full-label-drag={mode}>
        <h4>{mode} 自定义行拖拽</h4>
        <Tree
            treeData={data}
            renderFullLabel={renderRow}
            draggable={mode !== 'off'}
            hideDraggingNode={mode === 'custom'}
            defaultExpandedKeys={['source']}
            autoExpandWhenDragEnter
            virtualize={mode === 'virtual' ? { height: 160, itemSize: 32 } : undefined}
            aria-label={`${mode} 自定义行拖拽树`}
            onDragStart={info => record('start', info)}
            onDragEnter={info => record('enter', info)}
            onDragOver={info => record('over', info)}
            onDragLeave={info => record('leave', info)}
            onDragEnd={info => record('end', info)}
            onDrop={info => {
                record('drop', info);
                drop.value = JSON.stringify({
                    source: info.dragNode?.key,
                    sourceLabel: info.dragNode?.label,
                    target: info.node.key,
                    position: info.dropPosition,
                    gap: info.dropToGap,
                    keys: info.dragNodesKeys,
                    sourceIdentity: info.dragNode === data.value[0],
                    targetIdentity: info.node === data.value[1],
                });
            }}
        />
        <button onClick={() => { data.value = data.value.map(node => node.key === 'source' ? { ...node, label: '拖动源新版' } : node); }}>更新源数据</button>
        <button onClick={() => { events.value = []; drop.value = '尚未放置'; }}>清空拖拽事件</button>
        <output data-drag-events>{events.value.join(' → ') || '暂无事件'}</output>
        <output data-drag-result>{drop.value}</output>
    </section>
}

export function TreeFullLabelDragDemo() {
    return <div data-tree-full-label-drag-demo>
        <FullLabelDragTree mode="custom" />
        <FullLabelDragTree mode="virtual" />
        <FullLabelDragTree mode="disabled" />
        <FullLabelDragTree mode="off" />
    </div>;
}
