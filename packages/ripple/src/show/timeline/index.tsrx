import { track } from 'ripple';
import { TimelineItem } from './item.tsrx';
import { TimelineContext, type TimelineContextValue } from './timeline-context.js';
import type { TimelineItemType, TimelinePosition } from './item.tsrx';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type TimelineMode = 'left' | 'right' | 'center' | 'alternate';

export interface TimelineDataItem {
    content?: any;
    time?: any;
    type?: TimelineItemType;
    color?: string;
    dot?: any;
    extra?: any;
    position?: TimelinePosition;
    class?: string;
    style?: Record<string, any>;
    onClick?: (event: MouseEvent) => void;
}

export interface TimelineProps {
    children?: any;
    dataSource?: MaybeTracked<TimelineDataItem[]>;
    mode?: TimelineMode;
    style?: Record<string, any>;
    class?: string;
    'aria-label'?: string;
    /** data-* 属性透传到根节点。 */
    [key: `data-${string}`]: any;
}

export function Timeline({
    children,
    dataSource: dataSourceProp,
    mode = 'left',
    style,
    class: className,
    'aria-label': ariaLabel,
    ...rest
}: TimelineProps) @{
    const dataSource = track(() => resolveProp(dataSourceProp));
    const classes = track<string>(() => ['lotus-timeline', `lotus-timeline-${mode}`, className ?? ''].filter(Boolean).join(' '));
    // 对齐 Semi：dataSource 与 children 互斥，dataSource 非空时完全忽略 children。
    const items = track<TimelineDataItem[]>(() => (dataSource.value && dataSource.value.length ? dataSource.value : []));
    const useDataSource = track(() => dataSource.value !== undefined && dataSource.value.length > 0);

    const dataAttrs = Object.fromEntries(Object.entries(rest).filter(([key]) => key.startsWith('data-')));
    const contextTracked = track<TimelineContextValue>(() => ({ mode }));
    TimelineContext.set(contextTracked);

    <>
        <ul {...dataAttrs} class={classes.value} style={style} aria-label={ariaLabel}>
            @if (useDataSource.value) {
                @for (const item of items.value; index i) {
                    <TimelineItem
                        index={i}
                        time={item.time}
                        type={item.type}
                        color={item.color}
                        dot={item.dot}
                        extra={item.extra}
                        position={item.position}
                        class={item.class}
                        style={item.style}
                        onClick={item.onClick}
                    >
                        {item.content}
                    </TimelineItem>
                }
            }
            @if (!useDataSource.value) {
                <>{children}</>
            }
        </ul>

        <style>
            .lotus-timeline {
                margin: 0;
                padding: 0;
                list-style: none;
            }
        </style>
    </>
}
