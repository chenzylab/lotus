import { track } from 'ripple';
import { resolveCodeItemViewer, type CodeItem } from '@lotus/foundation/show/sidebar';
import { Collapse } from '../collapse/index.tsrx';
import { CollapsePanel } from '../collapse/panel.tsrx';
import { CodeHighlight } from '../code-highlight/index.tsrx';
import { JsonViewer, type JsonViewerProps } from '../json-viewer/index.tsrx';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { CodeItem };

export interface CodeContentProps {
    codes?: MaybeTracked<CodeItem[]>;
    activeKey?: string | string[];
    onChange?: (activeKey: string[]) => void;
    onExpand?: (event: MouseEvent, code: CodeItem, mode: 'code') => void;
    class?: string;
    style?: Record<string, any>;
}

export interface CodeItemViewProps {
    item: MaybeTracked<CodeItem>;
    /** 透传给 JsonViewer 的额外配置（如 Sidebar 详情视图的 height: '100%'），优先级低于 item.jsonViewerProps。 */
    jsonViewerProps?: Partial<JsonViewerProps>;
}

/**
 * 单个代码块（对齐 Semi Sidebar CodeItem）：isJson 走 JsonViewer，否则 CodeHighlight。
 * CodeContent 的每个折叠面板与 Sidebar 代码详情视图共用。
 */
export function CodeItemView({ item: itemProp, jsonViewerProps }: CodeItemViewProps) @{
    const item = track(() => resolveProp(itemProp));
    <div class="lotus-sidebar-code-item">
        @if (resolveCodeItemViewer(item.value) === 'json') {
            <JsonViewer value={track(() => item.value.content)} {...(jsonViewerProps ?? {})} {...(item.value.jsonViewerProps ?? {})} />
        } @else {
            <CodeHighlight code={track(() => item.value.content)} language={item.value.language} {...(item.value.codeHighlightProps ?? {})} />
        }
    </div>
}

/**
 * Sidebar.CodeContent：多个代码/JSON 块的可折叠列表，直接复用已有 Collapse
 * 承载分组折叠语义（对齐 Semi 自身也是用 Collapse 包一层的实现），单个块按
 * isJson 分流到 JsonViewer（结构化查看，天然只读）或 CodeHighlight（语法高亮）。
 */
export function CodeContent({ codes: codesProp, activeKey, onChange, onExpand, class: className, style }: CodeContentProps) @{
    const codes = track(() => resolveProp(codesProp));
    function handleChange(keys: string[], event: MouseEvent) {
        onChange?.(keys);
        const expandedKey = keys[keys.length - 1];
        const item = (codes.value ?? []).find((c) => c.key === expandedKey);
        if (item && expandedKey && keys.includes(expandedKey)) {
            onExpand?.(event, item, 'code');
        }
    }

    <>
        <div class={['lotus-sidebar-code-content', className ?? ''].filter(Boolean).join(' ')} style={style}>
            <Collapse activeKey={activeKey} onChange={handleChange}>
                @for (const item of codes.value ?? []; key item.key) {
                    <CollapsePanel itemKey={item.key} header={item.name ?? item.key}>
                        <CodeItemView item={track(() => item)} />
                    </CollapsePanel>
                }
            </Collapse>
        </div>

        <style>
            .lotus-sidebar-code-content {
                display: flex;
                flex-direction: column;
            }
        </style>
    </>
}
