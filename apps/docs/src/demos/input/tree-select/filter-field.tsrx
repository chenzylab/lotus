import { track } from 'ripple';
import { TreeSelect, type TreeNodeData } from '@lotus/ripple';

function FilterFieldTreeSelect({ mode }: { mode: string }) @{
    const mapped = mode === 'mapped' || mode === 'explicit-label' || mode === 'mapped-field';
    const byField = !['default', 'mapped', 'explicit-label'].includes(mode);
    const originals = new WeakSet<TreeNodeData>();
    function makeNode(key: string, label: string, code?: any, children?: TreeNodeData[]): TreeNodeData {
        const fields = { code, selectedName: `已选 ${key}` };
        const node = mapped ? { id: key, title: label, label: '字面旧名', nodes: children, ...fields } : { key, label, children, ...fields };
        originals.add(node);
        return node;
    }
    function makeData(updated = false): TreeNodeData[] {
        if (mode === 'types' || mode === 'custom-types') return [makeNode('number', '数字字段', 123123), makeNode('null', '空字段', null), makeNode('missing', '缺失字段'), makeNode('object', '对象字段', { toString: () => '对象编码' })];
        return [makeNode('parent', '父节点', 'ROOT', [
            makeNode('target', updated ? '新版普通节点' : '显示目标', updated ? 'OTHER' : 'SKU-Ab+1'),
            makeNode('other', updated ? '新版显示目标' : '普通节点', updated ? 'SKU-Ab+1' : 'OTHER'),
        ])];
    }
    const data = track<TreeNodeData[]>(makeData());
    const events = track<string[]>([]);
    const filter = (input: string, target: string, node: TreeNodeData) => {
        if (typeof target !== 'string' || target !== String(node.code ?? '')) throw new Error('过滤字段必须遵守字符串第二参契约');
        if (!input) throw new Error('空词不应调用过滤器');
        if (!originals.has(node)) throw new Error('过滤节点必须保留原始引用');
        return target.toLowerCase().includes(input.toLowerCase());
    };
    <section data-tree-select-filter-field={mode} style={{ width: '400px', maxWidth: '100%' }} onKeyDown={(event: KeyboardEvent) => {
        if (event.key === 'F2') { event.preventDefault(); data.value = makeData(true); }
    }}>
        <h4>{mode} 过滤字段</h4>
        <TreeSelect
            treeData={data}
            keyMaps={mapped ? { key: 'id', label: 'title', children: 'nodes' } : undefined}
            treeNodeFilterProp={byField ? 'code' : mode === 'explicit-label' ? 'label' : undefined}
            treeNodeLabelProp="selectedName"
            filterTreeNode={mode.startsWith('custom') ? filter : true}
            showFilteredOnly
            defaultExpandAll
            multiple={mode === 'multiple'}
            virtualize={mode === 'virtual' ? { height: 192, itemSize: 32 } : undefined}
            searchPosition={mode === 'trigger' ? 'trigger' : 'dropdown'}
            renderFullLabel={mode === 'full' ? props => <div role="treeitem" class={props.className} data-filter-row={String(props.data.key)} data-filtered={String(props.filtered)} data-search-word={props.searchWord} onClick={props.onClick}>{String(props.data.label)}</div> : undefined}
            clickToHide={false}
            searchPlaceholder={`${mode} 字段搜索词`}
            aria-label={`${mode} 过滤字段树选择`}
            style={{ width: '100%' }}
            onSearch={input => { events.value = [...events.value, `search:${JSON.stringify(input)}`]; }}
            onSelect={(_key, _selected, node) => { events.value = [...events.value, `select:${String(node[mapped ? 'title' : 'label'])}`]; }}
            onChange={value => { events.value = [...events.value, `change:${JSON.stringify(value ?? null)}`]; }}
        />
        <p>默认或映射字段搜索“目标”，code 字段搜索 SKU-Ab+1。触发器上按 F2 替换数据，命中节点随字段更新；搜索字段不改变标签或选中项展示。</p>
        <output>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function TreeSelectFilterFieldDemo() {
    return <div data-tree-select-filter-field-demo>
        <FilterFieldTreeSelect mode="default" />
        <FilterFieldTreeSelect mode="mapped" />
        <FilterFieldTreeSelect mode="explicit-label" />
        <FilterFieldTreeSelect mode="field" />
        <FilterFieldTreeSelect mode="mapped-field" />
        <FilterFieldTreeSelect mode="virtual" />
        <FilterFieldTreeSelect mode="trigger" />
        <FilterFieldTreeSelect mode="multiple" />
        <FilterFieldTreeSelect mode="custom" />
        <FilterFieldTreeSelect mode="types" />
        <FilterFieldTreeSelect mode="custom-types" />
        <FilterFieldTreeSelect mode="full" />
    </div>;
}
