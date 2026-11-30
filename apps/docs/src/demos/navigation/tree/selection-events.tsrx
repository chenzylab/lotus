import { track } from 'ripple';
import { Tree, type TreeNodeData } from '@lotus/ripple';

function SelectionTree({ mode }: { mode: string }) @{
    const multiple = ['related', 'unRelated', 'multi-object', 'leaf'].includes(mode);
    const controlled = mode !== 'single';
    const value = track<string | string[] | undefined>(multiple ? [] : undefined);
    const paused = track(true);
    const events = track<string[]>([]);
    let pending: string | string[] | undefined = multiple ? [] : undefined;
    const data: TreeNodeData[] = [{ key: 'parent', label: '父节点', children: [
        { key: 'a', label: '节点 A' },
        { key: 'b', label: '节点 B' },
        { key: 'disabled', label: '禁用节点', disabled: true },
    ] }];
    const objectValue = mode === 'object' || mode === 'multi-object';
    function formatValue(next: any): string {
        if (Array.isArray(next)) return next.map(item => typeof item === 'string' ? item : item.key).join(',');
        return typeof next === 'string' ? next : String(next?.key ?? '');
    }
    <section data-tree-selection={mode}>
        <h4>{mode} 选择事件</h4>
        <Tree
            aria-label={`${mode} 选择树`}
            treeData={data}
            defaultExpandAll
            multiple={multiple}
            checkRelation={mode === 'unRelated' ? 'unRelated' : 'related'}
            value={controlled ? value : undefined}
            onChangeWithObject={objectValue}
            leafOnly={mode === 'leaf'}
            disableStrictly={mode === 'leaf'}
            onSelect={(key, selected, node) => {
                events.value = [...events.value, `select:${key}:${selected}:${node === data[0] || data[0]!.children!.includes(node)}`];
            }}
            onChange={(next) => {
                events.value = [...events.value, `change:${formatValue(next)}`];
                pending = objectValue
                    ? Array.isArray(next) ? (next as TreeNodeData[]).map(node => node.key!) : (next as TreeNodeData).key
                    : next as string | string[] | undefined;
                if (controlled && !paused.value) value.value = pending;
            }}
        />
        @if (controlled) {
            <>
            <button onClick={() => { paused.value = !paused.value; }}>回写：{paused.value ? '暂停' : '开启'}</button>
            <button onClick={() => { value.value = pending; }}>应用候选值</button>
            <button onClick={() => { value.value = multiple ? [] : undefined; }}>清空外部值</button>
            </>
        }
        <button onClick={() => { events.value = []; }}>清空事件</button>
        <output>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function TreeSelectionEventsDemo() {
    return <div data-tree-selection-demo>
        <SelectionTree mode="single" />
        <SelectionTree mode="controlled" />
        <SelectionTree mode="related" />
        <SelectionTree mode="unRelated" />
        <SelectionTree mode="object" />
        <SelectionTree mode="multi-object" />
        <SelectionTree mode="leaf" />
    </div>;
}
