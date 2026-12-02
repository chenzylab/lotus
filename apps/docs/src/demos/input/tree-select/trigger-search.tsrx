import { track } from 'ripple';
import { TreeSelect, type TreeNodeData } from '@lotus/ripple';

function TriggerSearchTreeSelect({ mode }: { mode: string }) @{
    const data: TreeNodeData[] = [
        { key: 'parent', label: '父节点', children: [{ key: 'target', label: '目标叶' }, { key: 'other', label: '普通叶' }] },
        { key: 'disabled', label: '禁用叶', disabled: true },
    ];
    const value = track<string | undefined>('other');
    const events = track<string[]>([]);
    let candidate: string | undefined;
    function record(message: string) { events.value = [...events.value, message]; }
    <section data-tree-select-trigger-search={mode} style={{ width: '400px', maxWidth: '100%' }} onKeyDown={(event: KeyboardEvent) => {
        if (event.key === 'F2' && mode === 'controlled') { event.preventDefault(); value.value = candidate; }
    }}>
        <h4>{mode} 触发器搜索</h4>
        <TreeSelect
            treeData={data}
            filterTreeNode
            showFilteredOnly
            searchPosition="trigger"
            searchAutoFocus={mode === 'autofocus'}
            defaultExpandAll
            multiple={mode.startsWith('multiple')}
            defaultValue={mode.startsWith('multiple') ? ['other'] : mode === 'single' ? 'other' : undefined}
            value={mode === 'controlled' ? value : undefined}
            disabled={mode === 'disabled'}
            clickToHide={mode !== 'keep-open' && mode !== 'controlled'}
            virtualize={mode === 'virtual' ? { height: 160, itemSize: 32 } : undefined}
            placeholder="请选择节点"
            searchPlaceholder={`${mode} 输入关键词`}
            searchRender={mode === 'hidden-search' || mode === 'multiple-hidden' ? false : mode === 'custom-search' ? props => <input aria-label="自定义下拉搜索" value={props.value} onInput={props.onChange} /> : undefined}
            triggerRender={mode === 'custom-trigger' ? props => <button type="button">{props.open ? '关闭自定义面板' : '打开自定义面板'}</button> : undefined}
            aria-label={`${mode} 触发器树选择`}
            onSearch={input => record(`search:${input}`)}
            onSelect={(_key, _selected, node) => record(`select:${String(node.label)}`)}
            onChange={next => { candidate = next as string | undefined; record(`change:${JSON.stringify(next ?? null)}`); }}
            onDropdownVisibleChange={open => record(`visible:${open}`)}
        />
        <p>在触发器中输入“目标”或“普通”；受控模式按 F2 应用最近候选。</p>
        <output>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function TreeSelectTriggerSearchDemo() @{
    const showAutoFocus = track(false);
    <div data-tree-select-trigger-search-demo>
        <TriggerSearchTreeSelect mode="single" />
        <TriggerSearchTreeSelect mode="multiple" />
        <TriggerSearchTreeSelect mode="controlled" />
        <TriggerSearchTreeSelect mode="keep-open" />
        <TriggerSearchTreeSelect mode="virtual" />
        <TriggerSearchTreeSelect mode="disabled" />
        <TriggerSearchTreeSelect mode="custom-trigger" />
        <TriggerSearchTreeSelect mode="custom-search" />
        <TriggerSearchTreeSelect mode="hidden-search" />
        <TriggerSearchTreeSelect mode="multiple-hidden" />
        <button type="button" onClick={() => { showAutoFocus.value = true; }}>挂载自动聚焦树选择</button>
        @if (showAutoFocus.value) {
            <TriggerSearchTreeSelect mode="autofocus" />
        }
    </div>
}
