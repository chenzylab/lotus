import { track } from 'ripple';
import { Tree, type TreeExpandAction, type TreeNodeData, type TreeRenderFullLabelProps } from '@lotus/ripple';

export function FullLabelTree({ mode }: { mode: string }) @{
    const action: TreeExpandAction = mode === 'doubleClick' || mode.endsWith('-double') ? 'doubleClick' : mode === 'false' ? false : 'click';
    const controlled = mode === 'controlled' || mode === 'editor';
    const treeDisabled = mode === 'disabled';
    const multiple = mode === 'multiple' || mode === 'multiple-double';
    const expanded = track<string[]>([]);
    const paused = track(true);
    const events = track<string[]>([]);
    let pending: string[] = [];
    const data = track<TreeNodeData[]>([{ key: 'parent', label: '父节点', children: [
        { key: 'child', label: '叶节点', isLeaf: true },
        ...(multiple ? [{ key: 'sibling', label: '另一叶节点', isLeaf: true }] : []),
    ] }]);
    function renderRow(props: TreeRenderFullLabelProps) {
        const hasChildren = track(() => !!props.data.children?.length);
        return <div
            class={props.className}
            style={{ ...props.style, flexWrap: 'wrap' }}
            role="treeitem"
            aria-label={String(props.data.label)}
            aria-level={props.level + 1}
            aria-expanded={hasChildren.value ? props.expandStatus.expanded : undefined}
            aria-selected={multiple ? props.checkStatus.checked : props.className.includes('lotus-tree-node-selected')}
            aria-checked={multiple ? props.checkStatus.halfChecked ? 'mixed' : props.checkStatus.checked : undefined}
            aria-disabled={treeDisabled}
            tabIndex={0}
            onClick={props.onClick}
            onDblClick={props.onDoubleClick}
            onKeyDown={(event: KeyboardEvent) => {
                if (event.key !== 'Enter' && event.key !== ' ') return;
                event.preventDefault();
                event.stopPropagation();
                props.onClick(event as unknown as MouseEvent);
            }}
        >
            @if (hasChildren.value) {
                <span data-full-label-switcher onClick={props.onExpand} aria-hidden="true">{props.expandStatus.expanded ? '−' : '+'}</span>
            }
            <span style={{ whiteSpace: 'nowrap' }}>自定义：{props.data.label}</span>
            @if (mode === 'editor') {
                <input style={{ maxWidth: '100%', minWidth: 0, boxSizing: 'border-box' }} aria-label={`${String(props.data.label)}备注`} value="初始备注" onClick={(event: MouseEvent) => event.stopPropagation()} onKeyDown={(event: KeyboardEvent) => event.stopPropagation()} />
            }
        </div>;
    }
    <section data-tree-full-label={mode}>
        <h4>{mode} 整行展开</h4>
        <Tree
            aria-label={`${mode} 整行树`}
            treeData={data}
            multiple={multiple}
            renderFullLabel={mode === 'default-double' || mode === 'virtual-double' ? undefined : renderRow}
            expandAction={action}
            disabled={treeDisabled}
            expandedKeys={controlled ? expanded : undefined}
            virtualize={mode === 'virtual' || mode === 'virtual-double' ? { height: 96, itemSize: 32 } : undefined}
            onSelect={(key, selected, node) => {
                events.value = [...events.value, `select:${key}:${selected}:${node === data.value[0] || node === data.value[0]!.children![0]}`];
            }}
            onChange={(value) => { events.value = [...events.value, `change:${String(value)}`]; }}
            onDoubleClick={(_event, node) => { events.value = [...events.value, `double:${node.key}`]; }}
            onExpand={(keys, info) => {
                events.value = [...events.value, `expand:${info.expanded}:${info.node.key}:${info.node === data.value[0]}`];
                pending = keys;
                if (controlled && !paused.value) expanded.value = keys;
            }}
        />
        @if (controlled) {
            <>
                <button onClick={() => { paused.value = !paused.value; }}>展开回写：{paused.value ? '暂停' : '开启'}</button>
                <button onClick={() => { expanded.value = pending; }}>应用展开候选</button>
                <button onClick={() => { expanded.value = []; }}>外部收起</button>
            </>
        }
        @if (mode === 'editor') {
            <>
                <button onClick={() => { data.value = data.value.map(node => ({ ...node, label: '父节点新版' })); }}>更新同 key 节点</button>
                <button onClick={() => { expanded.value = expanded.value.length ? [] : ['parent']; }}>外部切换展开</button>
            </>
        }
        @if (action === 'doubleClick') {
            <>
                <button onClick={() => { data.value = data.value.map(node => ({ ...node, label: '父节点新版' })); }}>更新同 key 节点</button>
                <button onClick={() => { data.value = data.value.map(node => ({ ...node, key: `${String(node.key)}-new` })); }}>更换节点 key</button>
            </>
        }
        <button onClick={() => { events.value = []; }}>清空事件</button>
        <output>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function TreeFullLabelExpandDemo() {
    return <div data-tree-full-label-demo>
        <FullLabelTree mode="click" />
        <FullLabelTree mode="doubleClick" />
        <FullLabelTree mode="false" />
        <FullLabelTree mode="controlled" />
        <FullLabelTree mode="disabled" />
        <FullLabelTree mode="virtual" />
        <FullLabelTree mode="editor" />
        <FullLabelTree mode="multiple" />
    </div>;
}
