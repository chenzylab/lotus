import { track } from 'ripple';
import { TreeSelect, type TreeNodeData, type TreeSelectProps } from '@lotus/ripple';

type FullLabelProps = Parameters<NonNullable<TreeSelectProps['renderFullLabel']>>[0];

function ExpandIconTreeSelect({ mode }: { mode: string }) @{
    const lazy = mode.endsWith('lazy');
    const mapped = mode === 'mapped';
    const nodes = track<TreeNodeData[]>(mapped ? [
        { id: 'parent', title: '父节点', nodes: [{ id: 'child', title: '叶节点', leaf: true }] },
        { id: 'leaf', title: '独立叶节点', leaf: true },
    ] : lazy ? [
        { key: 'parent', label: '待加载节点' },
        { key: 'explicit', label: '显式非叶节点', isLeaf: false },
        { key: 'leaf', label: '明确叶节点', isLeaf: true },
    ] : [
        { key: 'parent', label: '父节点', children: [{ key: 'child', label: '叶节点', isLeaf: true }] },
        { key: 'leaf', label: '独立叶节点', isLeaf: true },
    ]);
    const expanded = track<string[]>([]);
    const selected = track<string | null>(null);
    const events = track<string[]>([]);
    let pendingExpanded: string[] = [];
    let resolveLoad: ((children: TreeNodeData[]) => void) | undefined;
    let rejectLoad: ((error: Error) => void) | undefined;
    function record(message: string) { events.value = [...events.value, message]; }
    function command(event: KeyboardEvent) {
        if (event.key === 'F2' && !lazy) {
            event.preventDefault();
            nodes.value = nodes.value.map(node => ({ ...node, [mapped ? 'title' : 'label']: `${node[mapped ? 'title' : 'label']}新版` }));
        } else if (event.key === 'F4' || event.key === 'F6') {
            event.preventDefault();
            if (resolveLoad) resolveLoad(event.key === 'F6' ? [] : [{ key: 'loaded', label: '加载子叶', isLeaf: true }]);
        } else if (event.key === 'F5') {
            event.preventDefault();
            if (rejectLoad) rejectLoad(new Error('示例加载失败'));
        } else if (event.key === 'F8') {
            event.preventDefault();
            expanded.value = pendingExpanded;
        } else if (event.key === 'F9') {
            event.preventDefault();
            expanded.value = expanded.value.length ? [] : ['parent'];
        }
    }
    function renderRow(props: FullLabelProps) {
        return <div
            role="treeitem"
            class={props.className}
            aria-label={String(props.data[mapped ? 'title' : 'label'])}
            aria-level={props.level + 1}
            aria-selected={selected.value === String(props.data[mapped ? 'id' : 'key'])}
            style={{ display: 'flex', alignItems: 'center', height: '40px', paddingLeft: `${props.level * 20}px`, gap: '4px' }}
            onClick={props.onClick}
            onDblClick={props.onDoubleClick}
        >
            {props.expandIcon}
            <button type="button" aria-label={`${props.data[mapped ? 'title' : 'label']}行操作`}>{props.data[mapped ? 'title' : 'label']}</button>
            <input
                aria-label={`${props.data[mapped ? 'title' : 'label']}备注`}
                placeholder="F2 更新；F4 完成加载"
                style={{ width: '100px', minWidth: '0' }}
                onClick={(event: MouseEvent) => event.stopPropagation()}
                onKeyDown={command}
            />
        </div>;
    }
    function renderIcon(props: { onClick: (event: MouseEvent) => void; className: string; expanded: boolean }) {
        return <button type="button" class={props.className} style={{ width: '20px', height: '20px', padding: '0', flexShrink: '0' }} aria-label="函数展开控件" aria-expanded={props.expanded} onClick={props.onClick}>{props.expanded ? '−' : '+'}</button>;
    }

    <section data-tree-select-icon={mode} style={{ width: '400px', maxWidth: '100%' }} onKeyDown={(event: KeyboardEvent) => { if (mode.startsWith('default')) command(event); }}>
        <h4>{mode} 展开控件</h4>
        <TreeSelect
            treeData={nodes}
            keyMaps={mapped ? { key: 'id', label: 'title', children: 'nodes', isLeaf: 'leaf' } : undefined}
            expandedKeys={mode === 'controlled' ? expanded : undefined}
            renderFullLabel={mode.startsWith('default') ? undefined : renderRow}
            virtualize={mode === 'virtual' ? { height: 160, itemSize: 40 } : undefined}
            expandIcon={mode.startsWith('static') ? <span data-static-expand>静态箭头</span> : mode.includes('function') ? renderIcon : undefined}
            expandAction="click"
            clickToHide={false}
            aria-label={`${mode} 展开树选择`}
            loadData={lazy ? (node: TreeNodeData) => {
                record(`load:${String(node.key)}`);
                return new Promise<TreeNodeData[]>((resolve, reject) => { resolveLoad = resolve; rejectLoad = reject; });
            } : undefined}
            onLoad={(_keys, node) => record(`loaded:${String(node.key)}`)}
            onLoadError={(node, error) => record(`error:${String(node.key)}:${(error as Error).message}`)}
            onExpand={(keys, info) => {
                pendingExpanded = keys;
                if (mode !== 'controlled') expanded.value = keys;
                record(`expand:${String(info.node[mapped ? 'id' : 'key'])}:${info.expanded}:${String(info.node[mapped ? 'title' : 'label'])}`);
            }}
            onSelect={(key) => { selected.value = key; record(`select:${String(key)}`); }}
            onChange={(value) => record(`change:${JSON.stringify(value ?? null)}`)}
        />
        <p>自定义行直接放入 props.expandIcon。备注中按 F2 更新同 key 标签；F4 返回子叶、F6 返回空数组、F5 拒绝加载；受控模式 F8 应用候选、F9 外部展开或收起。默认行在触发器上使用相同按键。</p>
        <output>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function TreeSelectFullLabelIconDemo() {
    return <div data-tree-select-icon-demo>
        <ExpandIconTreeSelect mode="normal" />
        <ExpandIconTreeSelect mode="virtual" />
        <ExpandIconTreeSelect mode="static" />
        <ExpandIconTreeSelect mode="function" />
        <ExpandIconTreeSelect mode="default" />
        <ExpandIconTreeSelect mode="default-function" />
        <ExpandIconTreeSelect mode="controlled" />
        <ExpandIconTreeSelect mode="lazy" />
        <ExpandIconTreeSelect mode="default-lazy" />
        <ExpandIconTreeSelect mode="static-lazy" />
        <ExpandIconTreeSelect mode="function-lazy" />
        <ExpandIconTreeSelect mode="mapped" />
    </div>;
}
