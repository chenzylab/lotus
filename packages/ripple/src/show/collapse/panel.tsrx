import { track, untrack } from 'ripple';
import { IconChevronDown, IconChevronUp } from '@lotus/icons';
import { CollapseContext } from './collapse-context.js';
import { Collapsible } from '../collapsible/index.tsrx';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface CollapsePanelProps {
    itemKey: string;
    header?: any;
    extra?: any;
    children?: any;
    showArrow?: boolean;
    disabled?: MaybeTracked<boolean>;
    class?: string;
    style?: Record<string, any>;
}

export function CollapsePanel({
    itemKey,
    header,
    extra,
    children,
    showArrow = true,
    disabled: disabledProp = false,
    class: className,
    style,
}: CollapsePanelProps) @{
    const disabled = track(() => !!resolveProp(disabledProp));
    const contextTracked = CollapseContext.get();

    const activeKeys = track(() => contextTracked?.value.activeKeys ?? new Set<string>());
    const clickHeaderToExpand = track(() => contextTracked?.value.clickHeaderToExpand ?? true);
    const expandIconPosition = track(() => contextTracked?.value.expandIconPosition ?? 'right');
    const motion = track(() => contextTracked?.value.motion ?? true);
    const keepDOM = track(() => contextTracked?.value.keepDOM ?? false);
    const lazyRender = track(() => contextTracked?.value.lazyRender ?? false);
    const customExpandIcon = track(() => contextTracked?.value.expandIcon);
    const customCollapseIcon = track(() => contextTracked?.value.collapseIcon);

    const isActive = track<boolean>(() => activeKeys.value.has(itemKey));
    const hasChildren = children !== undefined;
    const isHeaderString = typeof header === 'string';

    function handleHeaderClick(event: MouseEvent) {
        if (disabled.value || !hasChildren) return;
        if (!untrack(() => clickHeaderToExpand.value)) return;
        untrack(() => contextTracked)?.value.onToggle(itemKey, event);
    }

    function handleArrowClick(event: MouseEvent) {
        if (disabled.value || !hasChildren) return;
        event.stopPropagation();
        untrack(() => contextTracked)?.value.onToggle(itemKey, event);
    }

    const panelClasses = track<string>(() =>
        [
            'lotus-collapse-panel',
            isActive.value ? 'lotus-collapse-panel-active' : '',
            disabled.value ? 'lotus-collapse-panel-disabled' : '',
            className ?? '',
        ].filter(Boolean).join(' '),
    );

    const headerClasses = track<string>(() =>
        [
            'lotus-collapse-header',
            `lotus-collapse-header-icon-${expandIconPosition.value}`,
        ].filter(Boolean).join(' '),
    );

    <>
        <div class={panelClasses.value} style={style}>
            <div
                class={headerClasses.value}
                role="button"
                tabindex={disabled.value ? -1 : 0}
                aria-expanded={isActive.value}
                aria-disabled={disabled.value}
                onClick={handleHeaderClick}
                onKeyDown={(event: KeyboardEvent) => {
                    if (event.target !== event.currentTarget || (event.key !== 'Enter' && event.key !== ' ')) return;
                    event.preventDefault();
                    if (!disabled.value && hasChildren) (event.currentTarget as HTMLElement).click();
                }}
            >
                @if (showArrow && expandIconPosition.value === 'left') {
                    <span class="lotus-collapse-arrow" aria-hidden="true" onClick={handleArrowClick}>
                        @if (isActive.value) {
                            <>
                                @if (customCollapseIcon.value !== undefined) { <>{customCollapseIcon.value}</> }
                                @if (customCollapseIcon.value === undefined) { <IconChevronUp /> }
                            </>
                        }
                        @if (!isActive.value) {
                            <>
                                @if (customExpandIcon.value !== undefined) { <>{customExpandIcon.value}</> }
                                @if (customExpandIcon.value === undefined) { <IconChevronDown /> }
                            </>
                        }
                    </span>
                }
                <div class="lotus-collapse-header-main">
                    @if (isHeaderString) {
                        <span class="lotus-collapse-header-title">{header}</span>
                    }
                    @if (!isHeaderString) {
                        <>{header}</>
                    }
                    @if (isHeaderString && extra !== undefined) {
                        <span class="lotus-collapse-header-extra">{extra}</span>
                    }
                </div>
                @if (showArrow && expandIconPosition.value === 'right') {
                    <span class="lotus-collapse-arrow" aria-hidden="true" onClick={handleArrowClick}>
                        @if (isActive.value) {
                            <>
                                @if (customCollapseIcon.value !== undefined) { <>{customCollapseIcon.value}</> }
                                @if (customCollapseIcon.value === undefined) { <IconChevronUp /> }
                            </>
                        }
                        @if (!isActive.value) {
                            <>
                                @if (customExpandIcon.value !== undefined) { <>{customExpandIcon.value}</> }
                                @if (customExpandIcon.value === undefined) { <IconChevronDown /> }
                            </>
                        }
                    </span>
                }
            </div>

            <Collapsible isOpen={isActive} motion={motion.value} keepDOM={keepDOM.value} lazyRender={lazyRender.value} class="lotus-collapse-content-inner">
                <>{children}</>
            </Collapsible>
        </div>

        <style>
            .lotus-collapse-panel {
                border-bottom: 1px solid var(--lotus-color-border);
            }

            .lotus-collapse-header {
                display: flex;
                align-items: center;
                gap: var(--lotus-spacing-tight);
                padding: var(--lotus-spacing-base) 0;
                cursor: pointer;
                user-select: none;
            }

            .lotus-collapse-panel-disabled .lotus-collapse-header {
                cursor: not-allowed;
                color: var(--lotus-color-text-3);
            }

            .lotus-collapse-header-icon-left {
                flex-direction: row;
            }

            .lotus-collapse-header-main {
                flex: 1;
                min-width: 0;
                display: flex;
                align-items: center;
                justify-content: space-between;
            }

            .lotus-collapse-header-title {
                font-size: var(--lotus-font-body-size);
                font-weight: 600;
                color: var(--lotus-color-text-0);
            }

            .lotus-collapse-arrow {
                flex-shrink: 0;
                display: flex;
                align-items: center;
                color: var(--lotus-color-text-2);
                transition: transform 0.2s ease;
            }

            .lotus-collapse-panel :global(.lotus-collapse-content-inner) {
                padding-bottom: var(--lotus-spacing-base);
                color: var(--lotus-color-text-0);
                font-size: var(--lotus-font-body-size);
            }
        </style>
    </>
}
