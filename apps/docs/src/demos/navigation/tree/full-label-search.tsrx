import { track } from 'ripple';
import { Tree, type TreeNodeData, type TreeRenderFullLabelProps } from '@lotus/ripple';

function FullLabelSearchTree({ mode }: { mode: string }) @{
    function makeNode(key: string, label: string, children?: TreeNodeData[]): TreeNodeData {
        return mode === 'mapped' ? { id: key, title: label, children } : { key, label, code: key === 'target' ? 'target' : 'other', children };
    }
    const data = track<TreeNodeData[]>([
        makeNode('parent', '父节点', [makeNode('target', '目标叶'), makeNode('other', '普通叶')]),
        makeNode('unrelated', '无关节点'),
    ]);
    const selected = track('暂无选择');
    function renderRow(props: TreeRenderFullLabelProps) {
        const key = track(() => String(mode === 'mapped' ? props.data.id : props.data.key));
        const label = track(() => String(mode === 'mapped' ? props.data.title : props.data.label));
        return <div
            role="treeitem"
            class={props.className}
            style={{ ...props.style, height: '48px', boxSizing: 'border-box' }}
            tabIndex={0}
            data-key={key.value}
            data-search-filtered={String(props.filtered)}
            data-search-word={props.searchWord}
            aria-label={label.value}
            aria-level={props.level + 1}
            aria-selected={props.className.includes('lotus-tree-node-selected')}
            aria-expanded={props.data.children?.length ? props.expandStatus.expanded : undefined}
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
            <span>{`${label.value}：${props.filtered ? '命中' : '未命中'} / ${props.searchWord || '空搜索'}`}</span>
            <input aria-label={`${label.value}备注`} value="初始备注" style={{ width: '100px', maxWidth: '100%', minWidth: 0 }} onClick={(event: MouseEvent) => event.stopPropagation()} onKeyDown={(event: KeyboardEvent) => event.stopPropagation()} />
        </div>;
    }
    <section data-tree-full-label-search={mode}>
        <h4>{mode} 自定义行搜索状态</h4>
        <Tree
            treeData={data}
            keyMaps={mode === 'mapped' ? { key: 'id', label: 'title' } : undefined}
            filterTreeNode={mode === 'custom' ? (input, _label, node) => String(node.code).includes(input) : true}
            showFilteredOnly={mode === 'only'}
            defaultExpandAll
            virtualize={mode === 'virtual' ? { height: 192, itemSize: 48 } : undefined}
            renderFullLabel={renderRow}
            aria-label={`${mode} 搜索状态树`}
            onSelect={(_key, _selected, node) => { selected.value = String(mode === 'mapped' ? node.title : node.label); }}
        />
        <button onClick={() => {
            data.value = [makeNode('parent', '父节点', [makeNode('target', '新版目标叶'), makeNode('other', '普通叶')]), makeNode('unrelated', '无关节点')];
        }}>更新同 key 搜索节点</button>
        <button onClick={() => {
            data.value = [makeNode('parent', '父节点', [{ ...makeNode('target', '移除命中叶'), code: 'removed' }, makeNode('other', '普通叶')]), makeNode('unrelated', '无关节点')];
        }}>移除节点搜索命中</button>
        <output>{selected.value}</output>
    </section>
}

export function TreeFullLabelSearchDemo() {
    return <div data-tree-full-label-search-demo>
        <FullLabelSearchTree mode="all" />
        <FullLabelSearchTree mode="only" />
        <FullLabelSearchTree mode="virtual" />
        <FullLabelSearchTree mode="mapped" />
        <FullLabelSearchTree mode="custom" />
    </div>;
}
