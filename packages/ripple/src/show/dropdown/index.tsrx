import type { Tracked } from 'ripple';
import { Popover } from '../popover/index.tsrx';
import type { FloatingPosition, FloatingMargin } from '@lotus/foundation/base/floating-position';
import { DropdownMenu } from './menu.tsrx';
import { DropdownItem, type DropdownItemProps } from './item.tsrx';
import { DropdownTitle, type DropdownTitleProps } from './title.tsrx';
import { DropdownDivider, type DropdownDividerProps } from './divider.tsrx';
import { DropdownContext } from './dropdown-context.js';
import type { TooltipTrigger } from '@lotus/foundation/show/tooltip';
import { type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type DropdownMenuItem =
    | (DropdownItemProps & { node: 'item'; name?: any })
    | (DropdownTitleProps & { node: 'title'; name?: any })
    | (DropdownDividerProps & { node: 'divider' });

export interface DropdownProps {
    children?: any;
    /** 弹出层内容，一般由 DropdownMenu + DropdownItem/DropdownTitle/DropdownDivider 组成。 */
    render?: any;
    /** 用数组快速配置菜单（未传 render 时生效）。 */
    menu?: DropdownMenuItem[];
    /** 菜单项左侧是否显示勾选图标位，active 项显示勾。 */
    showTick?: boolean;
    /** 浮层卡片的 class。 */
    contentClassName?: string;
    mouseEnterDelay?: number;
    mouseLeaveDelay?: number;
    margin?: FloatingMargin;
    rePosKey?: string | number;
    clickToHide?: boolean;
    clickTriggerToHide?: boolean;
    stopPropagation?: boolean;
    keepDOM?: boolean;
    condition?: MaybeTracked<boolean>;
    onClickOutSide?: (event: MouseEvent) => void;
    onEscKeyDown?: (event: KeyboardEvent) => void;
    afterClose?: () => void;
    position?: FloatingPosition;
    trigger?: TooltipTrigger;
    /** `trigger="custom"` 受控显隐。需要持续响应外部状态时传 `track()` 容器本身
     * （原样透传给 Popover，后者通过 resolveVisibleProp 兼容两种形态）。 */
    visible?: MaybeTracked<boolean>;
    spacing?: number;
    closeOnEsc?: boolean;
    autoAdjustOverflow?: boolean;
    getPopupContainer?: () => HTMLElement | null;
    zIndex?: number;
    style?: Record<string, any>;
    class?: string;
    /** 展开/收起是否带 fade+scale 过渡动画（对齐 Semi motion，默认开启）。 */
    motion?: boolean;
    onVisibleChange?: (visible: boolean) => void;
}

/**
 * Dropdown 复用 Popover 的浮层定位/触发能力，内容是菜单：render 传 DropdownMenu 组合，
 * 或用 menu 数组快速配置。
 */
export function Dropdown({
    children,
    render,
    menu,
    showTick = false,
    contentClassName,
    mouseEnterDelay = 50,
    mouseLeaveDelay = 100,
    margin,
    rePosKey,
    clickToHide,
    clickTriggerToHide,
    stopPropagation,
    keepDOM,
    condition,
    onClickOutSide,
    onEscKeyDown,
    afterClose,
    position = 'bottom',
    trigger = 'hover',
    visible,
    spacing,
    closeOnEsc = true,
    autoAdjustOverflow = true,
    getPopupContainer,
    zIndex = 1050,
    style,
    class: className,
    motion = true,
    onVisibleChange,
}: DropdownProps) @{
    DropdownContext.set({ showTick });

    <>
        <Popover
            content={render ?? (menu ? <DropdownMenu>
                @for (const m of menu; index i) {
                    @if (m.node === 'title') {
                        <DropdownTitle {...m}>{m.name}</DropdownTitle>
                    } @else if (m.node === 'item') {
                        <DropdownItem {...m}>{m.name}</DropdownItem>
                    } @else if (m.node === 'divider') {
                        <DropdownDivider {...m} />
                    }
                }
            </DropdownMenu> : undefined)}
            mouseEnterDelay={mouseEnterDelay}
            mouseLeaveDelay={mouseLeaveDelay}
            margin={margin}
            rePosKey={rePosKey}
            clickToHide={clickToHide}
            clickTriggerToHide={clickTriggerToHide}
            stopPropagation={stopPropagation}
            keepDOM={keepDOM}
            condition={condition}
            onClickOutSide={onClickOutSide}
            onEscKeyDown={onEscKeyDown}
            afterClose={afterClose}
            contentClassName={contentClassName}
            position={position}
            trigger={trigger}
            visible={visible}
            spacing={spacing}
            closeOnEsc={closeOnEsc}
            autoAdjustOverflow={autoAdjustOverflow}
            getPopupContainer={getPopupContainer}
            zIndex={zIndex}
            style={style}
            class={['lotus-dropdown', className ?? ''].filter(Boolean).join(' ')}
            motion={motion}
            onVisibleChange={onVisibleChange}
        >
            {children}
        </Popover>

        <style>
            /* Dropdown 的内容是菜单列表，DropdownMenu 自己有 padding，覆盖 Popover 默认的
               .lotus-popover-content padding，避免双重内边距。 */
            .lotus-dropdown .lotus-popover-content {
                padding: 0;
            }
        </style>
    </>
}
