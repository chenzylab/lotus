import { track } from 'ripple';
import { TreeSelect, type TreeNodeData, type TreeSelectProps } from '@lotus/ripple';

type FullLabelProps = Parameters<NonNullable<TreeSelectProps['renderFullLabel']>>[0];

function makeData(updated = false): TreeNodeData[] {
    return [{ key: 'wrapper', label: '外层节点', isLeaf: false }, {
        key: 'parent', label: updated ? '新父节点' : '父节点',
        children: [
            { key: 'child', label: updated ? '新叶节点' : '叶节点', isLeaf: true },
            { key: 'sibling', label: '另一叶节点', isLeaf: true },
        ],
    }];
}

function StableFullLabelSelect({ mode }: { mode: string }) @{
    const nodes = track<TreeNodeData[]>(makeData());
    const expanded = track<string[]>(['wrapper', 'parent']);
    const value = track<string[]>([]);
    const selectedKey = track<string | null>(null);
    const events = track<string[]>([]);
    const multiple = mode === 'multiple' || mode === 'controlled';
    let pending: string[] = [];

    function record(event: string) {
        events.value = [...events.value, event];
    }

    function renderRow(props: FullLabelProps) {
        const key = String(props.data.key);
        return <div
            role="treeitem"
            class={props.className}
            style={{ height: '40px', display: 'flex', alignItems: 'center', gap: '4px', paddingLeft: `${props.level * 20}px`, boxSizing: 'border-box' }}
            aria-label={String(props.data.label)}
            aria-level={props.level + 1}
            aria-disabled={!!props.data.disabled}
            aria-selected={multiple ? props.checkStatus.checked : selectedKey.value === key}
            aria-expanded={props.data.children?.length ? expanded.value.includes(key) : undefined}
            data-stable-key={key}
            onClick={props.onClick}
        >
            @if (props.data.children?.length) {
                <button type="button" aria-label={`${props.data.label}展开`} onClick={props.onExpand}>展开</button>
            }
            @if (props.onCheck) {
                <button
                    type="button"
                    role="checkbox"
                    aria-label={`${props.data.label}勾选`}
                    aria-checked={props.checkStatus.halfChecked ? 'mixed' : props.checkStatus.checked}
                    disabled={!!props.data.disabled}
                    onClick={props.onCheck}
                >{props.checkStatus.halfChecked ? '部分勾选' : props.checkStatus.checked ? '已勾选' : '勾选'}</button>
            }
            <button type="button" aria-label={`${props.data.label}选择`}>{props.data.label}</button>
            <input
                aria-label={`${props.data.label}备注`}
                placeholder="备注；F2 更新同 key 数据"
                style={{ width: '110px', minWidth: '0' }}
                onClick={(event: MouseEvent) => event.stopPropagation()}
                onKeyDown={(event: KeyboardEvent) => {
                    if (event.key === 'F2') {
                        event.preventDefault();
                        nodes.value = makeData(true);
                    } else if (event.key === 'F3') {
                        event.preventDefault();
                        value.value = ['child'];
                    } else if (event.key === 'F4') {
                        event.preventDefault();
                        value.value = pending;
                    } else if (event.key === 'F6') {
                        event.preventDefault();
                        nodes.value = [{ key: 'replacement', label: '替换节点', isLeaf: true }];
                    } else if (event.key === 'F7') {
                        event.preventDefault();
                        // 祖先已存在且展开；保持可见 key 顺序，单次替换数据更新层级。
                        nodes.value = [{ key: 'wrapper', label: '外层节点', children: makeData(true).filter(item => item.key === 'parent') }];
                    } else if (event.key === 'F8') {
                        event.preventDefault();
                        nodes.value = nodes.value.map(item => ({ ...item, disabled: true }));
                    }
                }}
            />
        </div>;
    }

    <section data-tree-select-full-label-stable={mode} style={{ width: '360px', maxWidth: '100%' }}>
        <h4>{mode} 稳定自定义行</h4>
        <TreeSelect
            treeData={nodes}
            multiple={multiple}
            value={mode === 'controlled' ? value : undefined}
            expandedKeys={expanded}
            clickToHide={false}
            expandAction={false}
            virtualize={mode === 'virtual' ? { height: 160, itemSize: 40 } : undefined}
            style={{ width: '360px', maxWidth: '100%' }}
            renderFullLabel={renderRow}
            aria-label={`${mode} 稳定行树选择`}
            onExpand={(keys) => { expanded.value = keys; }}
            onSelect={(key, selected, node) => {
                selectedKey.value = key;
                const latest = nodes.value.flatMap(item => [item, ...(item.children ?? [])]).find(item => item.key === node.key);
                record(`select:${String(key)}:${selected}:${String(node.label)}:latest=${node === latest}`);
            }}
            onChange={(next) => {
                pending = next === undefined ? [] : Array.isArray(next) ? next : [next];
                record(`change:${JSON.stringify(next ?? null)}`);
            }}
        />
        <p>备注中按 F2 替换同 key 数据；受控模式按 F3 外部勾选叶节点、F4 应用候选；F6 替换 key，F7 增加祖先层级，F8 禁用父节点。</p>
        <output>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function TreeSelectFullLabelStableDemo() {
    return <div data-tree-select-full-label-stable-demo>
        <StableFullLabelSelect mode="normal" />
        <StableFullLabelSelect mode="virtual" />
        <StableFullLabelSelect mode="multiple" />
        <StableFullLabelSelect mode="controlled" />
    </div>;
}
