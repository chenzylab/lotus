import { track, Context } from 'ripple';
import type { Element, ElementContent, Root, RootContent, Text } from 'hast';
import { hastPropsToAttrs, extractTableFromHast } from '@lotus/foundation/show/markdown-render';
import { CodeHighlight } from '../code-highlight/index.tsrx';
import { TypographyTitle, type TitleHeading } from '../../basic/typography/title.tsrx';
import { TypographyParagraph } from '../../basic/typography/paragraph.tsrx';
import { TypographyText } from '../../basic/typography/text.tsrx';
import { Image } from '../image/index.tsrx';
import { Table } from '../table/index.tsrx';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

/**
 * hast <code> 节点里的语言名解析：className 里找 `language-xxx`，取最后一段
 * （对齐 Semi markdownRender/components/code.tsx 的 nth(className.split('-'), -1)）。
 */
function getCodeLanguage(node: Element | undefined): string | undefined {
    if (!node) return undefined;
    const className = (node.properties?.className as string[] | undefined) ?? [];
    const languageClass = className.find((c) => c.startsWith('language-'));
    if (!languageClass) return undefined;
    const parts = languageClass.split('-');
    return parts[parts.length - 1];
}

function extractText(node: ElementContent): string {
    if (node.type === 'text') return node.value;
    if (node.type === 'element') return node.children.map(extractText).join('');
    return '';
}

/**
 * code 节点覆盖：有 language-* 类（围栏代码块）→ CodeHighlight（自带 pre>code，
 * 不再嵌套外层原生 pre，与 chenzy.design/Semi 的"不覆盖 pre 键"策略不同——
 * lotus 的 CodeHighlight 自身就是完整的 pre>code 结构，覆盖点从 code 上移到
 * pre，覆盖时直接跳过 hast 树里的原生 pre 包裹，避免出现 pre 套 pre）。
 * 无 language-*（行内 code）→ span.lotus-markdown-render-simple-code。
 */
export function MarkdownCodeBlock({ node }: { node: MaybeTracked<Element> }) @{
    const language = track(() => getCodeLanguage(resolveProp(node)));
    const code = track(() => extractText(resolveProp(node)));

    @if (language.value) {
        <CodeHighlight code={code} language={language.value} lineNumber={true} />
    } @else {
        <span class="lotus-markdown-render-simple-code">{code.value}</span>
    }
}

/** 渲染一组 hast 子节点，用于作为 Typography/Table 等组件的 `children` prop 显式传入
 * （这些组件内部用 `{children}` 表达式渲染，不是 JSX 标签子节点写法，需要一个可作为
 * 单一表达式值传递的组件包装，而不能直接内联 `@for` 循环）。 */
function HastChildren({ nodes }: { nodes: MaybeTracked<ElementContent[]> }) @{
    <>
        @for (const child of resolveProp(nodes); index i) {
            <HastNode node={track(() => child)} />
        }
    </>
}

const HEADING_TAGS = new Set(['h1', 'h2', 'h3', 'h4', 'h5', 'h6']);

/** 按标签名覆盖渲染的组件表（对齐 Semi MarkdownRender `components`）；由 MarkdownRender 设置。 */
export type MarkdownComponents = Record<string, (props: Record<string, any>) => any>;
export const MarkdownComponentsContext = new Context<MarkdownComponents | undefined>();

/**
 * 用户覆盖的元素：参数沿用 MDX 惯例——元素属性 + className + children，另附原始 hast `node`。
 * `code` 的 children 给纯文本（对齐 Semi Chat 等用法里按字符串读取 props.children）。
 */
function CustomHastElement({ component, node: nodeProp }: { component: (props: Record<string, any>) => any; node: MaybeTracked<Element> }) @{
    const node = track(() => resolveProp(nodeProp));
    // 用户组件拿到的是普通值；流式渲染时节点会被新对象替换，按节点对象键控重新挂载，props 才会更新
    const snapshots = track(() => [node.value]);
    @for (const n of snapshots.value; key n) {
        @if (n.tagName === 'code') {
            <{component} {...hastPropsToAttrs(n.properties as Record<string, unknown>)} className={hastPropsToAttrs(n.properties as Record<string, unknown>).class} node={n} children={extractText(n)} />
        } @else {
            <{component} {...hastPropsToAttrs(n.properties as Record<string, unknown>)} className={hastPropsToAttrs(n.properties as Record<string, unknown>).class} node={n} children={<HastChildren nodes={n.children} />} />
        }
    }
}

/** 找出需要交给用户组件渲染的节点：标签本身被覆盖；或 pre>code 且只覆盖了 code（跳过外层 pre，与内置代码块一致）。 */
function customTarget(node: Element, components: MarkdownComponents | undefined): { component: (props: Record<string, any>) => any; node: Element } | null {
    if (!components) return null;
    const own = components[node.tagName];
    if (own) return { component: own, node };
    const codeComponent = components.code;
    if (node.tagName === 'pre' && codeComponent) {
        const code = node.children.find((c) => c.type === 'element' && c.tagName === 'code') as Element | undefined;
        if (code) return { component: codeComponent, node: code };
    }
    return null;
}

/** markdown 表格覆盖：把 hast `table` 节点提取的 columns/dataSource 交给 Table
 * 组件渲染（对齐 Semi markdownRender/components/table.tsx），而非原生 `<table>`。 */
function MarkdownTable({ node }: { node: MaybeTracked<Element> }) @{
    const table = track(() => extractTableFromHast(resolveProp(node)));
    <Table columns={track(() => table.value.columns)} dataSource={track(() => table.value.dataSource)} pagination={false} bordered />
}

/**
 * 递归渲染单个 hast 节点：element 用动态标签语法 `<{tagName}>`（tsrx 原生支持
 * 标签名读运行时字符串/成员表达式），text 直接渲染文本，root 渲染其 children，
 * 其余节点类型（raw/comment/doctype 等）一律跳过——对齐 Semi format='md' 不
 * 渲染 raw HTML 的行为，也是本组件 XSS 防护的最后一道防线（即便 hast 树里
 * 意外出现了 raw 节点，渲染层也没有任何会把它当 HTML 解析执行的代码路径）。
 *
 * h1~h6/p/a/img/table 覆盖为对应 lotus 组件渲染（对齐 Semi markdownRender/
 * components/ 下的设计：markdown 渲染出的元素统一走 Semi 组件体系，而非
 * 原生 DOM + CSS 样式化，保持与库内其它内容的视觉/交互一致性）。
 */
export function HastNode({ node: nodeProp }: { node: MaybeTracked<Root | RootContent> }) @{
    // 流式渲染时同一位置的节点会被新对象替换，node 必须是容器，各分支子组件也都传容器
    const node = track(() => resolveProp(nodeProp));
    const components = MarkdownComponentsContext.get();
    const custom = track(() => (node.value.type === 'element' ? customTarget(node.value, components) : null));
    @if (custom.value) {
        <CustomHastElement component={custom.value.component} node={track(() => custom.value!.node)} />
    } @else if (node.value.type === 'text') {
        <>{(node.value as Text).value}</>
    } @else {
        @if (node.value.type === 'root') {
            <>
                @for (const child of node.value.children; index i) {
                    <HastNode node={track(() => child)} />
                }
            </>
        } @else {
            @if (node.value.type === 'element') {
                @if (node.value.tagName === 'pre' && node.value.children.some((c) => c.type === 'element' && c.tagName === 'code')) {
                    <MarkdownCodeBlock node={track(() => (node.value as Element).children.find((c) => c.type === 'element' && c.tagName === 'code') as Element)} />
                } @else {
                    @if (node.value.tagName === 'code') {
                        <MarkdownCodeBlock node={node as any} />
                    } @else {
                        @if (HEADING_TAGS.has(node.value.tagName)) {
                            <TypographyTitle heading={Number(node.value.tagName.slice(1)) as TitleHeading} class="lotus-markdown-render-heading" children={<HastChildren nodes={track(() => (node.value as Element).children)} />} />
                        } @else {
                            @if (node.value.tagName === 'p') {
                                <TypographyParagraph class="lotus-markdown-render-p" children={<HastChildren nodes={track(() => (node.value as Element).children)} />} />
                            } @else {
                                @if (node.value.tagName === 'a') {
                                    <TypographyText
                                        link={{ href: String(node.value.properties?.href ?? ''), target: node.value.properties?.target as string | undefined }}
                                        children={<HastChildren nodes={track(() => (node.value as Element).children)} />}
                                    />
                                } @else {
                                    @if (node.value.tagName === 'img') {
                                        <div class="lotus-markdown-render-image">
                                            <Image
                                                src={track(() => String((node.value as Element).properties?.src ?? ''))}
                                                alt={String(node.value.properties?.alt ?? '')}
                                                width="100%"
                                            />
                                            @if (node.value.properties?.alt) {
                                                <div class="lotus-markdown-render-image-alt">{String(node.value.properties.alt)}</div>
                                            }
                                        </div>
                                    } @else {
                                        @if (node.value.tagName === 'table') {
                                            <MarkdownTable node={node as any} />
                                        } @else {
                                            <{node.value.tagName} {...hastPropsToAttrs(node.value.properties as Record<string, unknown>)}>
                                                @for (const child of (node.value as Element).children; index i) {
                                                    <HastNode node={track(() => child) as any} />
                                                }
                                            </{node.value.tagName}>
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
