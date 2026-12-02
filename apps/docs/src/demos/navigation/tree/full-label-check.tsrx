import { track } from 'ripple';
import { Tree, type TreeExpandAction, type TreeNodeData, type TreeRenderFullLabelProps } from '@lotus/ripple';

function FullLabelCheckTree({ mode }: { mode: string }) @{
    const action: TreeExpandAction = mode === 'doubleClick' ? 'doubleClick' : mode === 'click' || mode === 'virtual' ? 'click' : false;
    const disabled = mode === 'disabled';
    const controlled = mode === 'controlled';
    const value = track<string[]>([]);
    const events = track<string[]>([]);
    let pending: string[] = [];
    const data = track<TreeNodeData[]>([
        { key: 'parent', label: '父节点', children: [
            { key: 'child', label: '叶节点', isLeaf: true },
            { key: 'sibling', label: '另一叶', isLeaf: true },
        ] },
        { key: 'blocked', label: '禁用叶', disabled: true, isLeaf: true },
    ]);
    function renderRow(props: TreeRenderFullLabelProps) {
        return <div
            role="treeitem"
            class={props.className}
            style={{ ...props.style, height: '48px', boxSizing: 'border-box' }}
            aria-label={String(props.data.label)}
            aria-level={props.level + 1}
            aria-expanded={props.data.children?.length ? props.expandStatus.expanded : undefined}
            aria-selected={props.checkStatus.checked}
            aria-checked={props.checkStatus.halfChecked ? 'mixed' : props.checkStatus.checked}
            aria-disabled={disabled || !!props.data.disabled}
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
            {props.expandIcon}
            <button
                type="button"
                role="checkbox"
                aria-label={`${String(props.data.label)}勾选`}
                aria-checked={props.checkStatus.halfChecked ? 'mixed' : props.checkStatus.checked}
                disabled={disabled || !!props.data.disabled}
                onClick={props.onCheck}
                onKeyDown={(event: KeyboardEvent) => {
                    if (event.key !== 'Enter' && event.key !== ' ') return;
                    event.preventDefault();
                    props.onCheck?.(event);
                }}
            >{props.checkStatus.halfChecked ? '部分勾选' : props.checkStatus.checked ? '已勾选' : '未勾选'}</button>
            <span data-check-label>{props.data.label}</span>
            <input aria-label={`${String(props.data.label)}备注`} value="初始备注" style={{ width: '100px', maxWidth: '100%', minWidth: 0 }} onClick={(event: MouseEvent) => event.stopPropagation()} onKeyDown={(event: KeyboardEvent) => event.stopPropagation()} />
        </div>;
    }
    <section data-tree-full-label-check={mode}>
        <h4>{mode} 自定义行独立勾选</h4>
        <Tree
            treeData={data}
            multiple
            defaultExpandedKeys={['parent']}
            expandAction={action}
            disabled={disabled}
            value={controlled ? value : undefined}
            virtualize={mode === 'virtual' ? { height: 192, itemSize: 48 } : undefined}
            renderFullLabel={renderRow}
            aria-label={`${mode} 独立勾选树`}
            onSelect={(key, checked, node) => {
                const current = data.value.flatMap(item => [item, ...(item.children || [])]).find(item => item.key === key);
                events.value = [...events.value, `select:${key}:${checked}:${node.label}:${node === current}`];
            }}
            onChange={(next) => {
                pending = next as string[];
                events.value = [...events.value, `change:${JSON.stringify(next)}`];
            }}
            onExpand={(_keys, info) => { events.value = [...events.value, `expand:${info.expanded}`]; }}
        />
        <button onClick={() => { events.value = []; }}>清空事件</button>
        <button onClick={() => { data.value = data.value.map(node => node.key === 'parent' ? { ...node, label: '父节点新版' } : node); }}>更新同 key 节点</button>
        @if (controlled) {
            <button onClick={() => { value.value = pending; }}>应用勾选候选</button>
        }
        <output>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function TreeFullLabelCheckDemo() {
    return <div data-tree-full-label-check-demo>
        <FullLabelCheckTree mode="click" />
        <FullLabelCheckTree mode="false" />
        <FullLabelCheckTree mode="doubleClick" />
        <FullLabelCheckTree mode="virtual" />
        <FullLabelCheckTree mode="controlled" />
        <FullLabelCheckTree mode="disabled" />
    </div>;
}
