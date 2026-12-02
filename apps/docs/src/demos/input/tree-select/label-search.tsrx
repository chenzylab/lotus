import { track } from 'ripple';
import { TreeSelect, type TreeNodeData } from '@lotus/ripple';

function LabelSearchTreeSelect({ mode }: { mode: string }) @{
    const mapped = mode === 'mapped' || mode === 'custom-mapped' || mode === 'tags-mapped';
    const custom = mode.startsWith('custom');
    function makeNode(key: string, label: any, children?: TreeNodeData[]): TreeNodeData {
        const fields = { selectedName: `已选 ${key}`, code: key === 'target' ? 'secret' : key };
        return mapped ? { id: key, title: label, nodes: children, ...fields } : { key, label, children, ...fields };
    }
    function makeData(label = '目标 a.b 目标') {
        return [makeNode('parent', '父节点', [makeNode('target', label), makeNode('other', '普通叶')]), makeNode('literal', 'Ab A+B ab a+b'), ...(mode === 'types' ? [makeNode('number', 123123), makeNode('rich', <button type="button" data-rich-label>富标签操作</button>)] : [])];
    }
    const data = track<TreeNodeData[]>(makeData());
    const events = track<string[]>([]);
    const renderLabel = (label: any, node: TreeNodeData, keyword?: string) => <span data-custom-label data-node-key={String(node[mapped ? 'id' : 'key'])} data-label-word={keyword ?? '缺失'}>
        <strong>{label}</strong><small>{` / ${keyword === '' ? '空搜索' : keyword ?? '缺失'}`}</small>
    </span>;
    <section data-tree-select-label-search={mode} style={{ width: '400px', maxWidth: '100%' }} onKeyDown={(event: KeyboardEvent) => {
        if (event.key === 'F2') { event.preventDefault(); data.value = makeData('新版目标 a.b 目标'); }
    }}>
        <h4>{mode} 标签搜索渲染</h4>
        <TreeSelect
            treeData={data}
            keyMaps={mapped ? { key: 'id', label: 'title', children: 'nodes' } : undefined}
            treeNodeLabelProp="selectedName"
            filterTreeNode={mode === 'code' ? (input, _label, node) => String(node.code).includes(input) : mode === 'types' ? () => true : true}
            showFilteredOnly
            defaultExpandAll
            multiple={mode === 'multiple' || mode.startsWith('tags')}
            defaultValue={mode.startsWith('tags') ? ['target', 'literal'] : undefined}
            maxTagCount={mode.startsWith('tags') ? 1 : undefined}
            showRestTagsPopover={mode.startsWith('tags')}
            virtualize={mode === 'virtual' || mode === 'custom-virtual' ? { height: 192, itemSize: 32 } : undefined}
            searchPosition={mode === 'trigger' ? 'trigger' : 'dropdown'}
            renderLabel={custom ? renderLabel : undefined}
            renderFullLabel={mode === 'full' ? props => <div role="treeitem" class={props.className} data-full-label data-label-word={props.searchWord} onClick={props.onClick}>{String(props.data.label)} / 整行接管</div> : undefined}
            clickToHide={false}
            searchPlaceholder={`${mode} 标签搜索词`}
            aria-label={`${mode} 标签搜索树选择`}
            style={{ width: '100%' }}
            onSelect={(_key, _selected, node) => { events.value = [...events.value, `select:${String(node[mapped ? 'title' : 'label'])}`]; }}
            onChange={value => { events.value = [...events.value, `change:${JSON.stringify(value ?? null)}`]; }}
        />
        <p>搜索“目标”、a.b、AB 或 a+b；code 模式搜索 secret，types 模式可检查数字与富标签。F2 替换同 key 标签；treeNodeLabelProp 仅改变选中项展示。</p>
        <output>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function TreeSelectLabelSearchDemo() {
    return <div data-tree-select-label-search-demo>
        <LabelSearchTreeSelect mode="default" />
        <LabelSearchTreeSelect mode="virtual" />
        <LabelSearchTreeSelect mode="mapped" />
        <LabelSearchTreeSelect mode="trigger" />
        <LabelSearchTreeSelect mode="multiple" />
        <LabelSearchTreeSelect mode="custom" />
        <LabelSearchTreeSelect mode="custom-virtual" />
        <LabelSearchTreeSelect mode="custom-mapped" />
        <LabelSearchTreeSelect mode="code" />
        <LabelSearchTreeSelect mode="types" />
        <LabelSearchTreeSelect mode="full" />
        <LabelSearchTreeSelect mode="tags" />
        <LabelSearchTreeSelect mode="tags-mapped" />
    </div>;
}
