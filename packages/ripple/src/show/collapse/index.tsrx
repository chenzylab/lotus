import { track, effect, untrack, type Tracked } from 'ripple';

import { CollapseFoundation, initActiveKeys, type CollapseState } from '@lotus/foundation/show/collapse';
import { CollapseContext, type CollapseContextValue } from './collapse-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface CollapseProps {
    children?: any;
    /** 受控展开项。随外部状态变化时须传 `track()` 容器本身（见
     * feedback_ripple_tracked_prop_must_pass_container）。 */
    activeKey?: MaybeTracked<string | string[]>;
    defaultActiveKey?: string | string[];
    accordion?: boolean;
    clickHeaderToExpand?: boolean;
    expandIconPosition?: 'left' | 'right';
    expandIcon?: any;
    collapseIcon?: any;
    /** 收起态是否保留 Panel 内容的 DOM（不销毁重建），透传给内部 Collapsible。 */
    keepDOM?: boolean;
    /** 展开/收起是否有动画过渡，false 时立即切换。 */
    motion?: boolean;
    /** 内容首次展开前不渲染，展开一次后即使收起也保留 DOM（需要 keepDOM 才有意义）。 */
    lazyRender?: boolean;
    onChange?: (activeKey: string[], event: MouseEvent) => void;
    style?: Record<string, any>;
    class?: string;
    'aria-label'?: string;
}

export function Collapse({
    children,
    activeKey: activeKeyProp,
    defaultActiveKey,
    accordion = false,
    clickHeaderToExpand = true,
    expandIconPosition = 'right',
    expandIcon,
    collapseIcon,
    keepDOM = false,
    motion = true,
    lazyRender = false,
    onChange,
    style,
    class: className,
    'aria-label': ariaLabel,
}: CollapseProps) @{
    const isControlled = activeKeyProp !== undefined;

    const state = track<CollapseState>({
        activeKeys: initActiveKeys(isControlled ? untrack(() => resolveProp(activeKeyProp)) : defaultActiveKey, accordion),
    });

    const foundation = new CollapseFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });

    effect(() => {
        if (!isControlled) return;
        const next = initActiveKeys(resolveProp(activeKeyProp), accordion);
        const current = untrack(() => state.value);
        const same = current.activeKeys.size === next.size && [...next].every((k) => current.activeKeys.has(k));
        if (same) return;
        untrack(() => { state.value = { ...current, activeKeys: next }; });
    });

    function handleToggle(key: string, event: MouseEvent) {
        const next = foundation.handleToggle(key, accordion);
        onChange?.([...next], event);
    }

    const classes = track<string>(() => ['lotus-collapse', className ?? ''].filter(Boolean).join(' '));

    const contextTracked = track<CollapseContextValue>(() => ({
        activeKeys: state.value.activeKeys,
        clickHeaderToExpand,
        expandIconPosition,
        onToggle: handleToggle,
        motion,
        keepDOM,
        lazyRender,
        expandIcon,
        collapseIcon,
    }));
    CollapseContext.set(contextTracked);

    <>
        <div class={classes.value} style={style} aria-label={ariaLabel}>
            {children}
        </div>

        <style>
            .lotus-collapse {
                display: flex;
                flex-direction: column;
            }
        </style>
    </>
}

