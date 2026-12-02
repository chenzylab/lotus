import { track } from 'ripple';
import { TreeSelect, type TreeNodeData, type TreeSelectProps } from '@lotus/ripple';

type FullLabelProps = Parameters<NonNullable<TreeSelectProps['renderFullLabel']>>[0];
const data: TreeNodeData[] = [
    { key: 'parent', label: '父节点', children: [
        { key: 'child', label: '叶节点', isLeaf: true },
        { key: 'sibling', label: '另一叶', isLeaf: true },
    ] },
    { key: 'blocked', label: '禁用叶', disabled: true, isLeaf: true },
];

function FullLabelCheckSelect({ mode }: { mode: string }) @{
    const value = track<string[]>([]);
    const disabled = track(false);
    const events = track<string[]>([]);
    let pending: string[] = [];
    function renderRow(props: FullLabelProps) {
        return <div
            role="treeitem"
            class={props.className}
            style={{ height: '40px', paddingLeft: `${props.level * 20}px`, display: 'flex', alignItems: 'center', boxSizing: 'border-box' }}
            aria-label={String(props.data.label)}
            aria-level={props.level + 1}
            aria-selected={props.checkStatus.checked}
            aria-checked={props.checkStatus.halfChecked ? 'mixed' : props.checkStatus.checked}
            aria-disabled={disabled.value || !!props.data.disabled}
            onClick={props.onClick}
        >
            <button
                type="button"
                role="checkbox"
                aria-label={`${String(props.data.label)}勾选`}
                aria-checked={props.checkStatus.halfChecked ? 'mixed' : props.checkStatus.checked}
                disabled={disabled.value || !!props.data.disabled}
                onClick={props.onCheck}
                onKeyDown={(event: KeyboardEvent) => {
                    if (event.key !== 'Enter' && event.key !== ' ') return;
                    event.preventDefault();
                    props.onCheck?.(event);
                }}
            >{props.checkStatus.halfChecked ? '部分勾选' : props.checkStatus.checked ? '已勾选' : '未勾选'}</button>
            <span>{props.data.label}</span>
        </div>;
    }
    <section data-tree-select-full-label-check={mode} style={{ width: '320px', maxWidth: '100%' }}>
        <h4>{mode} 自定义行独立勾选</h4>
        <TreeSelect
            treeData={data}
            multiple
            disabled={disabled}
            value={mode === 'controlled' ? value : undefined}
            checkRelation={mode === 'unRelated' ? 'unRelated' : 'related'}
            defaultExpandAll
            virtualize={mode === 'virtual' ? { height: 160, itemSize: 40 } : undefined}
            renderFullLabel={renderRow}
            aria-label={`${mode} 自定义勾选树选择`}
            onChange={(next) => {
                pending = next as string[];
                events.value = [...events.value, `change:${JSON.stringify(next)}`];
            }}
        />
        @if (mode === 'controlled') {
            <button onClick={() => { value.value = pending; }}>应用勾选候选</button>
        }
        <button onClick={() => { disabled.value = !disabled.value; }}>切换整树禁用</button>
        <output>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function TreeSelectFullLabelCheckDemo() {
    return <div data-tree-select-full-label-check-demo>
        <FullLabelCheckSelect mode="normal" />
        <FullLabelCheckSelect mode="virtual" />
        <FullLabelCheckSelect mode="unRelated" />
        <FullLabelCheckSelect mode="controlled" />
    </div>;
}
