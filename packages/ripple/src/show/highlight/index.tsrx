import { track } from 'ripple';
import {
    findHighlightChunks,
    type HighlightSearchWordInput,
    type HighlightChunk,
} from '@lotus/foundation/show/highlight';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { HighlightSearchWordInput };
/** 高亮片段使用的标签名，默认 mark；与 Semi 一致可传任意标签。 */
export type HighlightComponent = 'mark' | 'span' | 'strong' | 'em' | (string & {});

export interface HighlightProps {
    sourceString?: MaybeTracked<string>;
    searchWords?: MaybeTracked<HighlightSearchWordInput[]>;
    component?: HighlightComponent;
    highlightClassName?: string;
    highlightStyle?: Record<string, any>;
    caseSensitive?: boolean;
    autoEscape?: boolean;
    class?: string;
    style?: Record<string, any>;
    'aria-label'?: string;
}

function chunkClassName(chunk: HighlightChunk, highlightClassName?: string): string {
    return ['lotus-highlight-tag', highlightClassName ?? '', chunk.className ?? ''].filter(Boolean).join(' ');
}

function chunkStyle(chunk: HighlightChunk, highlightStyle?: Record<string, any>): Record<string, any> {
    return { ...highlightStyle, ...chunk.style };
}

export function Highlight({
    sourceString: sourceStringProp = '',
    searchWords: searchWordsProp = [],
    component = 'mark',
    highlightClassName,
    highlightStyle,
    caseSensitive = false,
    autoEscape = true,
    class: className,
    style,
    'aria-label': ariaLabel,
}: HighlightProps) @{
    const sourceString = track(() => resolveProp(sourceStringProp));
    const searchWords = track(() => resolveProp(searchWordsProp));
    const chunks = track<HighlightChunk[]>(() =>
        findHighlightChunks(sourceString.value, searchWords.value, caseSensitive, autoEscape),
    );

    <>
        <span class={['lotus-highlight', className ?? ''].filter(Boolean).join(' ')} style={style} aria-label={ariaLabel}>
            @for (const chunk of chunks.value; index i) {
                <>
                    @if (!chunk.highlight) {
                        <>{sourceString.value.slice(chunk.start, chunk.end)}</>
                    }
                    @if (chunk.highlight) {
                        <{component} class={chunkClassName(chunk, highlightClassName)} style={chunkStyle(chunk, highlightStyle)}>
                            {sourceString.value.slice(chunk.start, chunk.end)}
                        </{component}>
                    }
                </>
            }
        </span>

        <style>
            .lotus-highlight-tag {
                background: var(--lotus-color-highlight-bg);
                color: var(--lotus-color-highlight);
                font-weight: 600;
            }
        </style>
    </>
}
