import { track } from 'ripple';
import { Tree, type TreeNodeData, type TreeExpandIconProps, type TreeRenderFullLabelProps } from '@lotus/ripple';

function FullLabelIconTree({ mode }: { mode: string }) @{
    const lazy = mode === 'lazy' || mode === 'empty' || mode === 'explicit' || mode === 'plain-empty';
    const finished = track(false);
    const data = track<TreeNodeData[]>([{
        key: 'parent', label: '自定义父节点', isLeaf: !lazy || mode === 'explicit' ? false : undefined, disabled: mode === 'disabled',
        children: lazy ? undefined : [{ key: 'child', label: '自定义叶节点', isLeaf: true }],
    }]);
    const expanded = track<string[]>([]);
    const loading = track(false);
    const loadCount = track(0);
    const events = track<string[]>([]);
    let finishLoad: ((nodes: TreeNodeData[]) => void) | undefined;
    function renderExpand(props: TreeExpandIconProps) {
        return <span class={props.class} onClick={props.onClick} data-custom-expand-icon data-expanded={String(props.expanded)} aria-hidden="true">{props.expanded ? '−' : '+'}</span>;
    }
    function renderRow(props: TreeRenderFullLabelProps) {
        return <div
            class={props.className}
            style={props.style}
            role="treeitem"
            tabIndex={0}
            data-key={String(props.data.key)}
            aria-label={String(props.data.label)}
            aria-level={props.level + 1}
            aria-selected={props.className.includes('lotus-tree-node-selected')}
            aria-expanded={!props.data.isLeaf && !(mode === 'empty' && finished.value) ? props.expandStatus.expanded : undefined}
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
            {props.expandIcon}
            <span>整行：{props.data.label}</span>
        </div>;
    }
    <section data-tree-full-label-icon={mode}>
        <h4>{mode} 整行展开控件</h4>
        <Tree
            treeData={data}
            renderFullLabel={mode === 'plain-empty' ? undefined : renderRow}
            expandAction="click"
            expandIcon={mode === 'default' || mode === 'disabled' ? undefined : mode === 'static' || mode === 'empty' || mode === 'explicit' ? <span data-custom-expand-icon aria-hidden="true">◇</span> : renderExpand}
            expandedKeys={expanded}
            virtualize={mode === 'virtual' ? { height: 96, itemSize: 32 } : undefined}
            loadData={lazy ? () => {
                loading.value = true;
                loadCount.value += 1;
                return new Promise<TreeNodeData[]>(resolve => { finishLoad = resolve; });
            } : undefined}
            aria-label={`${mode} 自定义展开控件树`}
            onExpand={(keys, info) => {
                expanded.value = keys;
                events.value = [...events.value, `expand:${info.expanded}:${info.node.key}`];
            }}
            onSelect={(key) => { events.value = [...events.value, `select:${key}`]; }}
        />
        <button onClick={() => { expanded.value = expanded.value.length ? [] : ['parent']; }}>外部切换展开</button>
        @if (lazy) {
            <button disabled={!loading.value} onClick={() => {
                if (finishLoad) finishLoad(mode === 'lazy' ? [{ key: 'child', label: '自定义叶节点', isLeaf: true }] : []);
                loading.value = false;
                finished.value = true;
            }}>完成整行加载</button>
        } @else {
            <button onClick={() => {
                data.value = data.value.map(node => ({ ...node, isLeaf: true, children: undefined }));
            }}>改为叶节点</button>
        }
        <output data-icon-events>{events.value.join(' → ') || '暂无事件'}</output>
        @if (lazy) {
            <output data-icon-load-count>加载次数：{loadCount.value}</output>
        }
    </section>
}

export function TreeFullLabelIconDemo() {
    return <div data-tree-full-label-icon-demo>
        <FullLabelIconTree mode="default" />
        <FullLabelIconTree mode="static" />
        <FullLabelIconTree mode="function" />
        <FullLabelIconTree mode="virtual" />
        <FullLabelIconTree mode="lazy" />
        <FullLabelIconTree mode="empty" />
        <FullLabelIconTree mode="explicit" />
        <FullLabelIconTree mode="plain-empty" />
        <FullLabelIconTree mode="disabled" />
    </div>;
}
