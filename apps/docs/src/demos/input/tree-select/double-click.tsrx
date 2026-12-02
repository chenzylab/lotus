import { track } from 'ripple';
import { TreeSelect, type TreeNodeData, type TreeSelectProps } from '@lotus/ripple';

type FullLabelProps = Parameters<NonNullable<TreeSelectProps['renderFullLabel']>>[0];

function makeData(updated = false, parentKey = 'parent'): TreeNodeData[] {
    return [
        { key: parentKey, label: updated ? '父节点新版' : '父节点', children: [{ key: 'child', label: '叶节点', isLeaf: true }] },
        { key: 'other', label: '独立叶节点', isLeaf: true },
        { key: 'blocked', label: '禁用父节点', disabled: true, children: [{ key: 'blocked-child', label: '禁用分支子叶', isLeaf: true }] },
    ];
}

function DoubleClickTreeSelect({ mode }: { mode: string }) @{
    const nodes = track<TreeNodeData[]>(mode === 'lazy' ? [{ key: 'lazy', label: '异步父节点', isLeaf: false }] : makeData());
    const selected = track<string | null>(null);
    const expanded = track<string[]>([]);
    const value = track<string[]>([]);
    const events = track<string[]>([]);
    const multiple = mode === 'multiple' || mode === 'controlled';
    let pendingValue: string[] = [];
    let pendingExpanded: string[] = [];

    function record(event: string) { events.value = [...events.value, event]; }
    function isLatest(node: TreeNodeData): boolean {
        return nodes.value.flatMap(item => [item, ...(item.children ?? [])]).find(item => item.key === node.key) === node;
    }

    function renderRow(props: FullLabelProps) {
        const key = String(props.data.key);
        return <div
            role="treeitem"
            class={props.className}
            style={{ height: '40px', paddingLeft: `${props.level * 20}px`, display: 'flex', alignItems: 'center', gap: '4px', boxSizing: 'border-box' }}
            aria-label={String(props.data.label)}
            aria-level={props.level + 1}
            aria-selected={multiple ? props.checkStatus.checked : selected.value === key}
            aria-disabled={!!props.data.disabled}
            aria-expanded={props.data.children?.length || props.data.isLeaf === false ? expanded.value.includes(key) : undefined}
            onClick={props.onClick}
            onDblClick={(event: MouseEvent) => {
                record(`double:${String(props.data.key)}:${event.isTrusted}`);
                if (props.onDoubleClick) props.onDoubleClick(event);
            }}
        >
            @if (props.data.children?.length || props.data.isLeaf === false) {
                <button type="button" aria-label={`${props.data.label}展开`} onClick={props.onExpand}>展开</button>
            }
            @if (props.onCheck) {
                <button type="button" role="checkbox" aria-label={`${props.data.label}勾选`} aria-checked={props.checkStatus.halfChecked ? 'mixed' : props.checkStatus.checked} disabled={!!props.data.disabled} onClick={props.onCheck}>勾选</button>
            }
            <button type="button" aria-label={`${props.data.label}行操作`}>{props.data.label}</button>
            <input
                aria-label={`${props.data.label}备注`}
                placeholder="备注；F2 更新数据"
                style={{ width: '100px', minWidth: '0' }}
                onClick={(event: MouseEvent) => event.stopPropagation()}
                onKeyDown={(event: KeyboardEvent) => {
                    if (event.key === 'F2') {
                        event.preventDefault();
                        nodes.value = makeData(true);
                    } else if (event.key === 'F6') {
                        event.preventDefault();
                        nodes.value = makeData(false, 'parent-new');
                    }
                }}
            />
        </div>;
    }

    <section
        data-tree-select-double-click={mode}
        style={{ width: '360px', maxWidth: '100%' }}
        onKeyDown={(event: KeyboardEvent) => {
            if (mode !== 'default-double') return;
            if (event.key === 'F2') {
                event.preventDefault();
                nodes.value = makeData(true);
            } else if (event.key === 'F6') {
                event.preventDefault();
                nodes.value = makeData(false, 'parent-new');
            }
        }}
    >
        <h4>{mode} 双击展开</h4>
        <TreeSelect
            treeData={nodes}
            multiple={multiple}
            value={mode === 'controlled' ? value : undefined}
            expandedKeys={mode === 'controlled' ? expanded : undefined}
            clickToHide={false}
            expandAction={mode === 'false' ? false : mode === 'click' ? 'click' : 'doubleClick'}
            virtualize={mode === 'virtual-double' ? { height: 160, itemSize: 40 } : undefined}
            renderFullLabel={mode === 'default-double' ? undefined : renderRow}
            aria-label={`${mode} 双击树选择`}
            loadData={mode === 'lazy' ? async (node: TreeNodeData) => {
                record(`load:${String(node.key)}`);
                return [{ key: 'loaded-child', label: '异步子叶', isLeaf: true }];
            } : undefined}
            onLoad={(_keys, node) => record(`loaded:${String(node.key)}`)}
            onSelect={(key, nextSelected, node) => {
                selected.value = key;
                record(`select:${String(key)}:${nextSelected}:${String(node.label)}:latest=${isLatest(node)}`);
            }}
            onChange={(next) => {
                pendingValue = next === undefined ? [] : Array.isArray(next) ? next : [next];
                record(`change:${JSON.stringify(next ?? null)}`);
            }}
            onExpand={(keys, info) => {
                pendingExpanded = keys;
                if (mode !== 'controlled') expanded.value = keys;
                record(`expand:${info.expanded}:${String(info.node.key)}:latest=${isLatest(info.node)}`);
            }}
        />
        @if (mode === 'controlled') {
            <button type="button" onClick={() => { value.value = pendingValue; expanded.value = pendingExpanded; }}>应用受控候选</button>
        }
        <p>保持面板打开观察真实双击；自定义行在备注中、默认行在触发器上按 F2 更新同 key 数据、F6 更换父节点 key。</p>
        <output>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function TreeSelectDoubleClickDemo() {
    return <div data-tree-select-double-click-demo>
        <DoubleClickTreeSelect mode="doubleClick" />
        <DoubleClickTreeSelect mode="virtual-double" />
        <DoubleClickTreeSelect mode="default-double" />
        <DoubleClickTreeSelect mode="false" />
        <DoubleClickTreeSelect mode="click" />
        <DoubleClickTreeSelect mode="multiple" />
        <DoubleClickTreeSelect mode="controlled" />
        <DoubleClickTreeSelect mode="lazy" />
    </div>;
}
