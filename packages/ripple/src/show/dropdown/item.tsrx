import { track, type Tracked } from 'ripple';
import { IconTick } from '@lotus/icons';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';
import { DropdownContext } from './dropdown-context.js';

export type DropdownItemType = 'primary' | 'secondary' | 'tertiary' | 'warning' | 'danger';

export interface DropdownItemProps {
    children?: any;
    /** 菜单常驻挂载、高亮项随外部状态变化时，传 `track()` 容器本身才能持续响应
     * （见 feedback_ripple_tracked_prop_must_pass_container）。 */
    active?: MaybeTracked<boolean>;
    disabled?: MaybeTracked<boolean>;
    icon?: any;
    type?: DropdownItemType;
    style?: Record<string, any>;
    class?: string;
    onClick?: (event: MouseEvent) => void;
    onMouseEnter?: (event: MouseEvent) => void;
    onMouseLeave?: (event: MouseEvent) => void;
    onContextMenu?: (event: MouseEvent) => void;
    onKeyDown?: (event: KeyboardEvent) => void;
    /** 是否在左侧显示勾选图标位（active 项显示勾）；被 Dropdown 的 showTick 覆盖。 */
    showTick?: boolean;
    /** 是否显示为悬浮态（对齐 Semi hover）。 */
    hover?: MaybeTracked<boolean>;
    /** 拿到 li 节点。 */
    forwardRef?: (node: HTMLLIElement) => void;
}

export function DropdownItem({
    children,
    active = false,
    disabled: disabledProp = false,
    icon,
    type = 'tertiary',
    style,
    class: className,
    onClick,
    onMouseEnter,
    onMouseLeave,
    onContextMenu,
    onKeyDown,
    showTick: showTickProp,
    hover = false,
    forwardRef,
}: DropdownItemProps) @{
    // 对齐 Semi：Dropdown 的 showTick 优先于菜单项自身
    const showTick = DropdownContext.get()?.showTick ?? showTickProp ?? false;
    const disabled = track(() => !!resolveProp(disabledProp));
    const handleClick = (event: MouseEvent) => {
        if (disabled.value) return;
        onClick?.(event);
    };

    const handleKeyDown = (event: KeyboardEvent) => { if (onKeyDown) onKeyDown(event); };
    const handleRef = (node: HTMLLIElement) => { if (forwardRef) forwardRef(node); };

    const classes = track(() =>
        [
            'lotus-dropdown-item',
            `lotus-dropdown-item-${type}`,
            !!resolveProp(active) ? 'lotus-dropdown-item-active' : '',
            disabled.value ? 'lotus-dropdown-item-disabled' : '',
            resolveProp(hover) ? 'lotus-dropdown-item-hover' : '',
            showTick ? 'lotus-dropdown-item-withTick' : '',
            className ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    <>
        <li
            role="menuitem"
            tabIndex={disabled.value ? -1 : 0}
            aria-disabled={disabled.value}
            class={classes.value}
            style={style}
            onClick={handleClick}
            onMouseEnter={onMouseEnter}
            onMouseLeave={onMouseLeave}
            onContextMenu={onContextMenu}
            onKeyDown={handleKeyDown}
            ref={handleRef}
        >
            @if (showTick) {
                <span class="lotus-dropdown-item-tick" style={!!resolveProp(active) ? undefined : { color: 'transparent' }} aria-hidden="true"><IconTick /></span>
            }
            @if (icon != null) {
                <span class="lotus-dropdown-item-icon">{icon}</span>
            }
            <span class="lotus-dropdown-item-content">{children}</span>
        </li>

        <style>
            .lotus-dropdown-item {
                display: flex;
                align-items: center;
                height: 32px;
                padding: 0 12px;
                box-sizing: border-box;
                border-radius: var(--lotus-border-radius-small);
                cursor: pointer;
                color: var(--lotus-color-text-0);
                white-space: nowrap;
                font-size: var(--lotus-font-body-size);
            }

            .lotus-dropdown-item:hover,
            .lotus-dropdown-item-hover {
                background: var(--lotus-color-fill-0);
            }

            .lotus-dropdown-item-icon {
                display: inline-flex;
                align-items: center;
                margin-inline-end: 8px;
            }

            .lotus-dropdown-item-tick {
                display: inline-flex;
                align-items: center;
                margin-inline-end: 8px;
                color: var(--lotus-color-primary);
            }

            .lotus-dropdown-item-active {
                background: var(--lotus-color-fill-0);
                font-weight: var(--lotus-font-weight-semibold);
            }

            .lotus-dropdown-item-disabled {
                color: var(--lotus-color-disabled-text);
                cursor: not-allowed;
                pointer-events: none;
            }

            .lotus-dropdown-item-secondary {
                color: var(--lotus-color-primary);
            }

            .lotus-dropdown-item-warning {
                color: var(--lotus-color-warning);
            }

            .lotus-dropdown-item-danger {
                color: var(--lotus-color-danger);
            }
        </style>
    </>
}
