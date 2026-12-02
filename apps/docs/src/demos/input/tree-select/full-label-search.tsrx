import { track } from 'ripple';
import { TreeSelect, type TreeNodeData, type TreeSelectProps } from '@lotus/ripple';

type FullLabelProps = Parameters<NonNullable<TreeSelectProps['renderFullLabel']>>[0];

function SearchStateTreeSelect({ mode }: { mode: string }) @{
    const mapped = mode === 'mapped';
    function makeNode(key: string, label: string, children?: TreeNodeData[]): TreeNodeData {
        return mapped ? { id: key, title: label, nodes: children } : { key, label, code: key, children };
    }
    function makeData(label = '目标叶', code = 'target') {
        return [makeNode('parent', '父节点', [{ ...makeNode('target', label), code }, makeNode('other', '普通叶')]), makeNode('unrelated', '无关节点')];
    }
    const data = track<TreeNodeData[]>(makeData());
    const events = track<string[]>([]);
    function record(message: string) { events.value = [...events.value, message]; }
    function renderRow(props: FullLabelProps) {
        const label = track(() => String(props.data[mapped ? 'title' : 'label']));
        return <div
            role="treeitem"
            class={props.className}
            aria-label={label.value}
            aria-level={props.level + 1}
            aria-selected={props.className.includes('lotus-tree-select-node-selected')}
            data-search-filtered={String(props.filtered)}
            data-search-word={props.searchWord}
            style={{ display: 'flex', alignItems: 'center', height: '48px', paddingLeft: `${props.level * 20}px`, gap: '4px' }}
            onClick={props.onClick}
            onDblClick={props.onDoubleClick}
        >
            {props.expandIcon}
            @if (props.onCheck) {
                <button type="button" role="checkbox" aria-label={`${label.value}勾选`} aria-checked={props.checkStatus.halfChecked ? 'mixed' : props.checkStatus.checked} onClick={props.onCheck}>{props.checkStatus.checked ? '☑' : '☐'}</button>
            }
            <span style={{ display: 'flex', flexDirection: 'column', minWidth: '100px' }}>
                <button type="button" aria-label={`${label.value}行操作`}>{label.value}</button>
                <small>{`${props.filtered ? '命中' : '未命中'} / ${props.searchWord || '空搜索'}`}</small>
            </span>
            <input aria-label={`${label.value}备注`} placeholder="F2 更新 / F3 移除" style={{ width: '110px', minWidth: '0' }} onClick={(event: MouseEvent) => event.stopPropagation()} onKeyDown={(event: KeyboardEvent) => {
                event.stopPropagation();
                if (event.key === 'F2' || event.key === 'F3') {
                    event.preventDefault();
                    data.value = event.key === 'F2' ? makeData('新版目标叶') : makeData('移除命中叶', 'removed');
                }
            }} />
        </div>;
    }
    <section data-tree-select-search-state={mode} style={{ width: '400px', maxWidth: '100%' }}>
        <h4>{mode} 自定义行搜索状态</h4>
        <TreeSelect
            treeData={data}
            keyMaps={mapped ? { key: 'id', label: 'title', children: 'nodes' } : undefined}
            filterTreeNode={mode === 'custom' ? (input, _label, node) => String(node.code).includes(input) : true}
            showFilteredOnly={mode === 'only'}
            defaultExpandAll
            virtualize={mode === 'virtual' ? { height: 240, itemSize: 48 } : undefined}
            multiple={mode === 'multiple'}
            renderFullLabel={renderRow}
            clickToHide={false}
            searchPlaceholder={`${mode} 搜索关键词`}
            aria-label={`${mode} 搜索状态树选择`}
            style={{ width: '100%' }}
            onSelect={(_key, _selected, node) => record(`select:${String(node[mapped ? 'title' : 'label'])}`)}
            onChange={(value) => record(`change:${JSON.stringify(value ?? null)}`)}
        />
        <p>搜索“目标”或“普通”；custom 模式搜索 target 或 other。存活行备注保留；备注中按 F2 更新同 key 标签，F3 移除搜索命中。独立勾选不触发行选择。</p>
        <output>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function TreeSelectFullLabelSearchDemo() {
    return <div data-tree-select-search-state-demo>
        <SearchStateTreeSelect mode="all" />
        <SearchStateTreeSelect mode="only" />
        <SearchStateTreeSelect mode="virtual" />
        <SearchStateTreeSelect mode="mapped" />
        <SearchStateTreeSelect mode="custom" />
        <SearchStateTreeSelect mode="multiple" />
    </div>;
}
