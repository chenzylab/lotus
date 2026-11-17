import { track, untrack } from 'ripple';
import { IconChevronRight } from '@lotus/icons';
import { parseLeafEditInput, type JsonNode } from '@lotus/foundation/show/json-viewer';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface JsonNodeViewProps {
    node: MaybeTracked<JsonNode>;
    expandedPaths: MaybeTracked<Set<string>>;
    onToggleExpand: (path: string) => void;
    isLast: MaybeTracked<boolean>;
    /** 叶子节点是否可原地编辑（点击值区域进入编辑态）。 */
    editable?: boolean;
    /** 当前处于编辑态的节点路径，同一时间只允许一个节点编辑。 */
    editingPath?: MaybeTracked<string | null>;
    onStartEdit?: (path: string) => void;
    onCommitEdit?: (path: string, rawInput: string) => void;
    onCancelEdit?: () => void;
    /** 当前搜索命中并高亮的节点路径。 */
    activeMatchPath?: MaybeTracked<string | null>;
}

function valueClassName(node: JsonNode): string {
    return `lotus-json-viewer-value lotus-json-viewer-value-${node.type}`;
}

function formatLeafValue(node: JsonNode): string {
    if (node.type === 'string') return `"${node.value as string}"`;
    if (node.type === 'null') return 'null';
    return String(node.value);
}

/** 编辑框的初始内容：string 类型不带外层引号（用户直接编辑纯文本，对齐
 * parseLeafEditInput 把编辑框输入原样当字符串值的约定），其余类型保持
 * 原样展示（number/boolean/null 本身就是无引号字面量）。 */
function formatEditableValue(node: JsonNode): string {
    if (node.type === 'string') return node.value as string;
    if (node.type === 'null') return 'null';
    return String(node.value);
}

/**
 * 递归渲染单个 JSON 节点：容器节点（object/array）带展开/折叠开关，展开时
 * 递归渲染子节点；叶子节点（string/number/boolean/null）按类型套上语义 class
 * 做着色，不需要动态标签语法（不像 hast 树标签名是运行时变量，JSON 节点固定
 * 用 li/span 结构，只是 class 名按类型变化）。
 */
export function JsonNodeView({
    node: nodeProp,
    expandedPaths: expandedPathsProp,
    onToggleExpand,
    isLast: isLastProp,
    editable = false,
    editingPath: editingPathProp = null,
    onStartEdit,
    onCommitEdit,
    onCancelEdit,
    activeMatchPath: activeMatchPathProp = null,
}: JsonNodeViewProps) @{
    const isLast = track(() => !!resolveProp(isLastProp));
    const node = track(() => resolveProp(nodeProp));
    const expandedPaths = track(() => resolveProp(expandedPathsProp));
    const editingPath = track(() => resolveProp(editingPathProp));
    const activeMatchPath = track(() => resolveProp(activeMatchPathProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const isContainer = track(() => node.value.type === 'object' || node.value.type === 'array');
    const bracketOpen = track(() => (node.value.type === 'object' ? '{' : '['));
    const bracketClose = track(() => (node.value.type === 'object' ? '}' : ']'));
    // expandedPaths 是父组件传下来的响应式 Set，随展开/折叠操作整体替换引用；
    // 必须用 track() 包裹才能在其变化时重新求值——顶层 const 只在组件首次
    // 挂载时计算一次，之后 expandedPaths 换了新引用也不会重新读取 .has()。
    const expanded = track<boolean>(() => expandedPaths.value.has(node.value.path));
    const draftValue = track<string>('');
    const isActiveMatch = track<boolean>(() => activeMatchPath.value === node.value.path);
    // Escape/Enter 键盘处理后紧跟的浏览器原生 blur 事件不应该再重复提交
    // 一次——不是响应式状态，只是同一次编辑会话内的同步标记，随 input
    // 每次重新挂载（ref 回调触发）复位。
    let keyHandled = false;

    function scrollActiveIntoView(el: HTMLElement | null) {
        if (el && untrack(() => isActiveMatch.value)) el.scrollIntoView({ block: 'nearest' });
    }

    <>
    <li
        class={['lotus-json-viewer-node', isActiveMatch.value ? 'lotus-json-viewer-node-active-match' : ''].filter(Boolean).join(' ')}
        data-path={node.value.path}
        ref={isActiveMatch.value ? scrollActiveIntoView : undefined}
    >
        @if (isContainer.value) {
            <>
                <span
                    class={['lotus-json-viewer-switcher', expanded.value ? 'lotus-json-viewer-switcher-expanded' : ''].filter(Boolean).join(' ')}
                    role="button"
                    tabIndex={0}
                    aria-expanded={expanded.value}
                    aria-label={expanded.value ? locale.value.JsonViewer.collapseNode : locale.value.JsonViewer.expandNode}
                    onClick={() => onToggleExpand(node.value.path)}
                    onKeyDown={(e: KeyboardEvent) => {
                        if (e.key === 'Enter' || e.key === ' ') {
                            e.preventDefault();
                            onToggleExpand(node.value.path);
                        }
                    }}
                >
                    <IconChevronRight />
                </span>
                @if (node.value.parentKind === 'object') {
                    <>
                        <span class="lotus-json-viewer-key">{node.value.key}</span>
                        <span class="lotus-json-viewer-colon">:</span>
                    </>
                }
                <span class="lotus-json-viewer-bracket">{bracketOpen.value}</span>
                @if (!expanded.value) {
                    <>
                        <span class="lotus-json-viewer-collapsed-summary">
                            {node.value.type === 'object' ? locale.value.JsonViewer.propertyCount(node.value.children.length) : locale.value.JsonViewer.itemCount(node.value.children.length)}
                        </span>
                        <span class="lotus-json-viewer-bracket">{bracketClose.value}</span>
                    </>
                }
                @if (expanded.value) {
                    <>
                        <ul class="lotus-json-viewer-children">
                            @for (const child of node.value.children; key child.path) {
                                <JsonNodeView
                                    node={track(() => child)}
                                    expandedPaths={expandedPaths}
                                    onToggleExpand={onToggleExpand}
                                    isLast={track(() => child.path === node.value.children[node.value.children.length - 1]?.path)}
                                    editable={editable}
                                    editingPath={editingPath}
                                    onStartEdit={onStartEdit}
                                    onCommitEdit={onCommitEdit}
                                    onCancelEdit={onCancelEdit}
                                    activeMatchPath={activeMatchPath}
                                />
                            }
                        </ul>
                        <span class="lotus-json-viewer-bracket lotus-json-viewer-bracket-close-line">{bracketClose.value}</span>
                    </>
                }
            </>
        } @else {
            <>
                <span class="lotus-json-viewer-switcher lotus-json-viewer-switcher-placeholder" />
                @if (node.value.parentKind === 'object') {
                    <>
                        <span class="lotus-json-viewer-key">{node.value.key}</span>
                        <span class="lotus-json-viewer-colon">:</span>
                    </>
                }
                @if (editable && editingPath.value === node.value.path) {
                    <input
                        type="text"
                        class="lotus-json-viewer-edit-input"
                        value={draftValue.value}
                        aria-label={locale.value.JsonViewer.editValue}
                        ref={(el: HTMLInputElement | null) => { if (el) { el.focus(); el.select(); keyHandled = false; } }}
                        onInput={(e: Event) => { draftValue.value = (e.target as HTMLInputElement).value; }}
                        onBlur={() => { if (!keyHandled) onCommitEdit?.(node.value.path, untrack(() => draftValue.value)); }}
                        onKeyDown={(e: KeyboardEvent) => {
                            if (e.key === 'Enter') {
                                e.preventDefault();
                                keyHandled = true;
                                onCommitEdit?.(node.value.path, untrack(() => draftValue.value));
                            } else if (e.key === 'Escape') {
                                e.preventDefault();
                                keyHandled = true;
                                if (onCancelEdit) onCancelEdit();
                            }
                        }}
                    />
                }
                @if (!(editable && editingPath.value === node.value.path)) {
                    <span
                        class={[valueClassName(node.value), editable ? 'lotus-json-viewer-value-editable' : ''].filter(Boolean).join(' ')}
                        role={editable ? 'button' : undefined}
                        tabIndex={editable ? 0 : undefined}
                        aria-label={editable ? locale.value.JsonViewer.editValue : undefined}
                        onClick={() => { if (editable) { draftValue.value = formatEditableValue(node.value); onStartEdit?.(node.value.path); } }}
                        onKeyDown={(e: KeyboardEvent) => {
                            if (editable && (e.key === 'Enter' || e.key === ' ')) {
                                e.preventDefault();
                                draftValue.value = formatEditableValue(node.value);
                                onStartEdit?.(node.value.path);
                            }
                        }}
                    >
                        {formatLeafValue(node.value)}
                    </span>
                }
            </>
        }
        @if (!isLast.value) {
            <span class="lotus-json-viewer-comma">,</span>
        }
    </li>
    </>
}
