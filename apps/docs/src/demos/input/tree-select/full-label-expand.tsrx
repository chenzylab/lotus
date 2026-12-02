import { track } from 'ripple';
import { TreeSelect, type TreeNodeData, type TreeSelectProps } from '@lotus/ripple';

type FullLabelProps = Parameters<NonNullable<TreeSelectProps['renderFullLabel']>>[0];

function FullLabelExpandSelect({ mode }: { mode: string }) @{
    const treeData: TreeNodeData[] = mode === 'lazy' ? [
        { key: 'lazy', label: '异步父节点', isLeaf: false },
    ] : [
        { key: 'parent', label: '父节点', children: [{ key: 'child', label: '叶节点', isLeaf: true }] },
        { key: 'blocked', label: '禁用父节点', disabled: true, children: [{ key: 'blocked-child', label: '禁用分支子叶', isLeaf: true }] },
    ];
    const selectedKey = track<string | null>(null);
    const expanded = track<string[]>([]);
    const events = track<string[]>([]);
    let pending: string[] = [];
    function record(event: string) { events.value = [...events.value, event]; }
    function renderRow(props: FullLabelProps) {
        const key = String(props.data.key);
        return <div
            role="treeitem"
            class={props.className}
            style={{ height: '40px', paddingLeft: `${props.level * 20}px`, display: 'flex', alignItems: 'center', boxSizing: 'border-box' }}
            aria-label={String(props.data.label)}
            aria-level={props.level + 1}
            aria-selected={mode === 'multiple' ? props.checkStatus.checked : selectedKey.value === key}
            aria-disabled={!!props.data.disabled}
            aria-expanded={props.data.children?.length || props.data.isLeaf === false ? expanded.value.includes(key) : undefined}
            onClick={props.onClick}
        >
            @if (props.data.children?.length || props.data.isLeaf === false) {
                <button type="button" aria-label={`${String(props.data.label)}独立展开`} onClick={props.onExpand}>展开</button>
            }
            @if (props.onCheck) {
                <button type="button" role="checkbox" aria-label={`${String(props.data.label)}勾选`} aria-checked={props.checkStatus.halfChecked ? 'mixed' : props.checkStatus.checked} disabled={!!props.data.disabled} onClick={props.onCheck}>勾选</button>
            }
            <button type="button" aria-label={`${String(props.data.label)}整行操作`}>{props.data.label}</button>
        </div>;
    }
    <section data-tree-select-full-label-expand={mode} style={{ width: '320px', maxWidth: '100%' }}>
        <h4>{mode} 自定义行点击展开</h4>
        <TreeSelect
            treeData={treeData}
            multiple={mode === 'multiple'}
            clickToHide={mode === 'close'}
            expandAction={mode === 'false' ? false : mode === 'doubleClick' ? 'doubleClick' : 'click'}
            expandedKeys={mode === 'controlled' ? expanded : undefined}
            virtualize={mode === 'virtual' ? { height: 160, itemSize: 40 } : undefined}
            renderFullLabel={renderRow}
            aria-label={`${mode} 自定义展开树选择`}
            loadData={mode === 'lazy' ? async (node: TreeNodeData) => {
                record(`load:${String(node.key)}`);
                return [{ key: 'loaded-child', label: '异步子叶', isLeaf: true }];
            } : undefined}
            onLoad={(_keys, node) => record(`loaded:${String(node.key)}`)}
            onSelect={(key, selected) => {
                selectedKey.value = key;
                record(`select:${String(key)}:${selected}`);
            }}
            onChange={(value) => record(`change:${JSON.stringify(value ?? null)}`)}
            onExpand={(keys, info) => {
                pending = keys;
                if (mode !== 'controlled') expanded.value = keys;
                record(`expand:${keys.join(',')}:${info.expanded}:${String(info.node.key)}`);
            }}
        />
        @if (mode === 'controlled') {
            <button onClick={() => { expanded.value = pending; }}>应用展开候选</button>
        }
        <output>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function TreeSelectFullLabelExpandDemo() {
    return <div data-tree-select-full-label-expand-demo>
        <FullLabelExpandSelect mode="normal" />
        <FullLabelExpandSelect mode="virtual" />
        <FullLabelExpandSelect mode="false" />
        <FullLabelExpandSelect mode="doubleClick" />
        <FullLabelExpandSelect mode="multiple" />
        <FullLabelExpandSelect mode="controlled" />
        <FullLabelExpandSelect mode="lazy" />
        <FullLabelExpandSelect mode="close" />
    </div>;
}
