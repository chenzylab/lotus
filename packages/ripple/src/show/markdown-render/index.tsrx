import { track, effect } from 'ripple';
import { compileToHast, type HastRoot, type UnifiedPluginEntry } from '@lotus/foundation/show/markdown-render';
import { HastNode, MarkdownComponentsContext, type MarkdownComponents } from './hast-node.tsrx';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { UnifiedPluginEntry, MarkdownComponents };

export interface MarkdownRenderProps {
    raw?: MaybeTracked<string>;
    remarkGfm?: boolean;
    remarkPlugins?: UnifiedPluginEntry[];
    rehypePlugins?: UnifiedPluginEntry[];
    /**
     * 按标签名覆盖渲染（对齐 Semi `components`），如 `{ code: MyCode, a: MyLink }`。组件收到
     * 元素属性 + `className` + `children`（`code` 为纯文本）+ 原始 hast `node`。
     */
    components?: MarkdownComponents;
    class?: string;
    style?: Record<string, any>;
}

export function MarkdownRender({
    raw: rawProp = '',
    remarkGfm = true,
    remarkPlugins,
    rehypePlugins,
    components,
    class: className,
    style,
}: MarkdownRenderProps) @{
    MarkdownComponentsContext.set(components);
    const raw = track(() => resolveProp(rawProp));
    const hast = track<HastRoot | null>(null);

    // raw/remarkGfm/插件变化即重新编译；用 stale 标记丢弃过期的异步结果（对齐
    // 竞态防护惯例：连续快速修改 raw 时，只有最后一次发起的编译结果会被采用）。
    effect(() => {
        const currentRaw = raw.value;
        const currentGfm = remarkGfm;
        const currentRemarkPlugins = remarkPlugins;
        const currentRehypePlugins = rehypePlugins;
        let stale = false;

        compileToHast(currentRaw, {
            remarkGfm: currentGfm,
            remarkPlugins: currentRemarkPlugins,
            rehypePlugins: currentRehypePlugins,
        })
            .then((result) => {
                if (!stale) hast.value = result;
            })
            .catch(() => {
                if (!stale) hast.value = null;
            });

        return () => {
            stale = true;
        };
    });

    <>
        <div class={['lotus-markdown-render', className ?? ''].filter(Boolean).join(' ')} style={style}>
            @if (hast.value) {
                <HastNode node={hast as any} />
            }
        </div>

        <style>
            .lotus-markdown-render :global(.lotus-markdown-render-simple-code) {
                background: var(--lotus-color-fill-1);
                color: var(--lotus-color-danger);
                padding: 0.1em 0.4em;
                border-radius: var(--lotus-border-radius-small);
                font-family: ui-monospace, 'SFMono-Regular', 'SF Mono', Menlo, Monaco, Consolas, 'Liberation Mono', 'DejaVu Sans Mono', 'Courier New', monospace;
                font-size: 0.9em;
            }

            .lotus-markdown-render :global(blockquote) {
                margin: 0;
                padding: 0 1em;
                color: var(--lotus-color-text-2);
                border-inline-start: 4px solid var(--lotus-color-border);
            }

            .lotus-markdown-render :global(.lotus-markdown-render-heading) {
                margin: 1.2em 0 0.6em;
            }

            .lotus-markdown-render :global(.lotus-markdown-render-p) {
                margin: 0 0 1em;
                line-height: 1.6;
            }

            .lotus-markdown-render :global(.lotus-markdown-render-image) {
                margin: 0.6em 0;
            }

            .lotus-markdown-render :global(.lotus-markdown-render-image-alt) {
                margin-top: 4px;
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-2);
                text-align: center;
            }
        </style>
    </>
}
