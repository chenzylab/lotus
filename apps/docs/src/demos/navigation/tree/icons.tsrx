import { track } from 'ripple';
import { Tree, type TreeNodeData, type TreeExpandIconProps } from '@lotus/ripple';

function IconTreeVariant({ mode }: { mode: string }) @{
    const mapped = mode === 'mapped';
    const expanded = track<string[]>(['root']);
    const events = track<string[]>([]);
    const data = track<TreeNodeData[]>(mapped ? [{
        id: 'root', text: '父节点', marker: '单项图标', items: [
            { id: 'child', text: '子节点', isLeaf: true },
        ],
    }] : [{
        key: 'root', label: '父节点', icon: '单项图标', children: [
            { key: 'child', label: '子节点', isLeaf: true },
        ],
    }]);
    function renderExpand(props: TreeExpandIconProps) {
        return <span class={props.class} onClick={props.onClick} data-expand-icon="function" data-expanded={String(props.expanded)} aria-hidden="true">{props.expanded ? '−' : '+'}</span>;
    }

    <section data-tree-icon-variant={mode}>
        <h4>{mode} 图标</h4>
        <Tree
            aria-label={`${mode} 图标树`}
            treeData={data}
            expandedKeys={expanded}
            keyMaps={mapped ? { key: 'id', label: 'text', children: 'items', icon: 'marker' } : undefined}
            virtualize={mode === 'virtual' ? { height: 96, itemSize: 32 } : undefined}
            directory
            icon={mode === 'directory' ? undefined : (node: TreeNodeData) => `全局：${String(node[mapped ? 'text' : 'label'])}`}
            expandIcon={mode === 'directory' ? undefined : mode === 'static' ? <span data-expand-icon="static" aria-hidden="true">◇</span> : renderExpand}
            onExpand={(keys, info) => {
                expanded.value = keys;
                events.value = [...events.value, `expand:${info.expanded}:${info.node[mapped ? 'id' : 'key']}`];
            }}
            onSelect={(key, _selected, node) => { events.value = [...events.value, `select:${key}:${node[mapped ? 'text' : 'label']}`]; }}
        />
        <button onClick={() => {
            data.value = data.value.map(node => ({ ...node, [mapped ? 'text' : 'label']: '父节点新版', [mapped ? 'marker' : 'icon']: '单项图标新版' }));
        }}>更新 {mode} 节点</button>
        <button onClick={() => {
            data.value = data.value.map(node => ({ ...node, [mapped ? 'marker' : 'icon']: undefined }));
        }}>移除 {mode} 单项图标</button>
        <button onClick={() => { expanded.value = expanded.value.length ? [] : ['root']; }}>切换 {mode} 受控展开</button>
        <output aria-label={`${mode} 图标事件`}>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

function LazyIconTree() @{
    const loading = track(false);
    let finishLoad: ((data: TreeNodeData[]) => void) | undefined;
    const data: TreeNodeData[] = [{ key: 'lazy-root', label: '懒加载父节点', isLeaf: false }];
    <section data-tree-icon-lazy>
        <h4>加载态优先于自定义展开图标</h4>
        <Tree
            aria-label="懒加载图标树"
            treeData={data}
            expandIcon={<span data-expand-icon="lazy" aria-hidden="true">◇</span>}
            loadData={() => {
                loading.value = true;
                return new Promise<TreeNodeData[]>(resolve => { finishLoad = resolve; });
            }}
        />
        <button disabled={!loading.value} onClick={() => {
            if (finishLoad) finishLoad([{ key: 'lazy-child', label: '已加载叶节点', isLeaf: true }]);
            loading.value = false;
        }}>完成图标树加载</button>
    </section>
}

export function TreeIconsDemo() {
    return <div data-tree-icons-demo>
        <IconTreeVariant mode="static" />
        <IconTreeVariant mode="function" />
        <IconTreeVariant mode="virtual" />
        <IconTreeVariant mode="mapped" />
        <IconTreeVariant mode="directory" />
        <LazyIconTree />
    </div>;
}
