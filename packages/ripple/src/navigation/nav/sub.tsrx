import { track, untrack } from 'ripple';
import { Popover } from '../../show/popover/index.tsrx';
import { NavContext, type NavContextValue } from './nav-context.js';
import type { ItemKey } from '@lotus/foundation/navigation/nav';
import { IconChevronDown, IconChevronRight } from '@lotus/icons';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface NavSubProps {
    children?: any;
    itemKey?: ItemKey;
    text?: any;
    icon?: any;
    disabled?: boolean;
    indent?: boolean;
    level?: number;
    maxHeight?: number;
    /** 单个 SubNav 级别的 Popover 额外配置，优先级高于 Nav 的 subDropdownProps。 */
    dropdownProps?: Record<string, any>;
    onMouseEnter?: (event: MouseEvent) => void;
    onMouseLeave?: (event: MouseEvent) => void;
    style?: Record<string, any>;
    class?: string;
}

/**
 * 必须用 `@{}` 语句容器写法（而非普通 `{ return <>...</>; }`）——踩坑 #20（SSR 下
 * `@if` 条件判断在非 `@{}` 组件函数体内失效），详见 footer.tsrx 的 DefaultCollapseButton
 * 注释与 specs/cross-cutting/foundation-adapter-pattern.md 踩坑 #20。
 */
function SubNavTitleContent({ text, icon, indent, isOpen: isOpenProp, toggleIconPosition: toggleIconPositionProp, showChevron: showChevronProp, useChevronRight: useChevronRightProp, expandIcon: expandIconProp }: { text: any; icon: any; indent?: boolean; isOpen: MaybeTracked<boolean>; toggleIconPosition: MaybeTracked<string>; showChevron: MaybeTracked<boolean>; useChevronRight: MaybeTracked<boolean>; expandIcon?: MaybeTracked<any> }) @{
    const isOpen = track(() => !!resolveProp(isOpenProp));
    const toggleIconPosition = track(() => resolveProp(toggleIconPositionProp));
    const showChevron = track(() => !!resolveProp(showChevronProp));
    const useChevronRight = track(() => !!resolveProp(useChevronRightProp));
    const expandIcon = track(() => resolveProp(expandIconProp));
    <>
        @if (toggleIconPosition.value === 'left' && showChevron.value) {
            <i class={['lotus-nav-item-icon', 'lotus-nav-subnav-toggle', !useChevronRight.value && isOpen.value ? 'lotus-nav-subnav-toggle-open' : ''].filter(Boolean).join(' ')}>
                @if (expandIcon.value) {
                    <span style="display:contents">{expandIcon.value}</span>
                } @else if (useChevronRight.value) {
                    <IconChevronRight />
                } @else {
                    <IconChevronDown />
                }
            </i>
        }
        @if (icon != null || indent) {
            <i class="lotus-nav-item-icon">{icon}</i>
        }
        @if (text != null) {
            <span class="lotus-nav-item-text">{text}</span>
        }
        @if (toggleIconPosition.value === 'right' && showChevron.value) {
            <i class={['lotus-nav-item-icon', 'lotus-nav-subnav-toggle', !useChevronRight.value && isOpen.value ? 'lotus-nav-subnav-toggle-open' : ''].filter(Boolean).join(' ')}>
                @if (expandIcon.value) {
                    <span style="display:contents">{expandIcon.value}</span>
                } @else if (useChevronRight.value) {
                    <IconChevronRight />
                } @else {
                    <IconChevronDown />
                }
            </i>
        }
    </>
}

export function NavSub({
    children,
    itemKey,
    text,
    icon,
    disabled = false,
    indent = false,
    level = 0,
    maxHeight = 999,
    dropdownProps,
    onMouseEnter,
    onMouseLeave,
    style,
    class: className,
}: NavSubProps) @{
    const contextTracked = NavContext.get();

    const isCollapsed = track(() => contextTracked?.value.isCollapsed ?? false);
    const mode = track(() => contextTracked?.value.mode ?? 'vertical');
    const openKeys = track(() => contextTracked?.value.openKeys ?? []);
    const toggleIconPosition = track(() => contextTracked?.value.toggleIconPosition ?? 'right');
    const isInSubNav = track(() => contextTracked?.value.isInSubNav ?? false);
    const getPopupContainer = track(() => contextTracked?.value.getPopupContainer);
    const subNavOpenDelay = track(() => contextTracked?.value.subNavOpenDelay ?? 50);
    const subNavCloseDelay = track(() => contextTracked?.value.subNavCloseDelay ?? 50);
    const expandIcon = track(() => contextTracked?.value.expandIcon);
    const subDropdownProps = track(() => contextTracked?.value.subDropdownProps);
    const resolvedDropdownProps = track(() => dropdownProps ?? subDropdownProps.value ?? {});

    const isOpen = track(() => itemKey != null && openKeys.value.includes(itemKey));

    // SubNav 的子孙需要知道自己身处某个 SubNav 内部（isInSubNav=true），影响子项选中态样式与
    // 折叠态 Tooltip 显示逻辑。Ripple Context 是树形作用域值传递，在这里重新 set 一份
    // 只在当前 SubNav 子树内生效的新值，不影响树外的兄弟节点（同 Grid RowContext 的范式）。
    // 派生 track 表达式内部不能用 untrack 包裹对 contextTracked 的读取——那样会切断对父级
    // Context 变化的响应式依赖，导致子树永远拿着 mount 时刻的旧值（真机实测：选中态点击后
    // 高亮不更新，即本文件的踩坑 #18）。
    const childContextTracked = track<NavContextValue>(() => ({
        ...(contextTracked?.value as NavContextValue),
        isInSubNav: true,
    }));
    NavContext.set(childContextTracked);

    const handleToggle = () => {
        if (disabled || itemKey == null) return;
        const ctx = untrack(() => contextTracked);
        ctx?.value.onSubNavToggle(itemKey);
    };

    // 必须用显式 track()（而非普通 const）——tsrx 编译器判定 JSX 属性/条件分支是否需要
    // 响应式更新是纯语法层面的，裸 const 只在挂载时求值一次，详见 item.tsrx 里的踩坑记录
    // 与 specs/cross-cutting/foundation-adapter-pattern.md 踩坑 #19。
    const usePopover = track(() => isCollapsed.value || mode.value === 'horizontal');
    const showChevron = track(() => (!isCollapsed.value && mode.value !== 'horizontal') || (isCollapsed.value && isInSubNav.value));
    // 对齐 Semi SubNav.tsx 的 isIconChevronRightShow：折叠态子菜单，或非折叠态下水平模式的
    // 二级子菜单（isInSubNav && horizontal），箭头朝右；其余情况箭头朝下并随展开状态旋转。
    const useChevronRight = track(() => (isCollapsed.value && isInSubNav.value) || (!isCollapsed.value && mode.value === 'horizontal' && isInSubNav.value));

    // 折叠态文字被隐藏，补上可访问名称（text 为字符串时）
    const collapsedLabel = track<string | undefined>(() => (isCollapsed.value && typeof text === 'string' ? text : undefined));

    const classes = track(() =>
        [
            'lotus-nav-item',
            'lotus-nav-subnav-title',
            disabled ? 'lotus-nav-item-disabled' : '',
            isCollapsed.value ? 'lotus-nav-item-collapsed' : '',
            className ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    <>
        <li
            class="lotus-nav-subnav"
            role="none"
            style={style}
            onMouseEnter={onMouseEnter}
            onMouseLeave={onMouseLeave}
        >
            @if (usePopover.value) {
                <Popover
                    trigger="hover"
                    position={mode.value === 'horizontal' && !isInSubNav.value ? 'bottom' : 'rightTop'}
                    mouseEnterDelay={subNavOpenDelay.value}
                    mouseLeaveDelay={subNavCloseDelay.value}
                    getPopupContainer={getPopupContainer.value}
                    {...resolvedDropdownProps.value}
                    content={
                        <ul class="lotus-nav-subnav-popover-list" role="menu">
                            {children}
                        </ul>
                    }
                >
                    <div
                        role="menuitem"
                        aria-haspopup="menu"
                        tabIndex={disabled ? -1 : 0}
                        aria-disabled={disabled}
                        aria-expanded={isOpen.value}
                        aria-label={collapsedLabel.value}
                        class={classes.value}
                    >
                        <SubNavTitleContent text={text} icon={icon} indent={indent} isOpen={isOpen} toggleIconPosition={toggleIconPosition} showChevron={showChevron} useChevronRight={useChevronRight} expandIcon={expandIcon} />
                    </div>
                </Popover>
            } @else {
                <>
                    <div
                        role="menuitem"
                        aria-haspopup="menu"
                        tabIndex={disabled ? -1 : 0}
                        aria-disabled={disabled}
                        aria-expanded={isOpen.value}
                        aria-label={collapsedLabel.value}
                        class={classes.value}
                        onClick={handleToggle}
                    >
                        <SubNavTitleContent text={text} icon={icon} indent={indent} isOpen={isOpen} toggleIconPosition={toggleIconPosition} showChevron={showChevron} useChevronRight={useChevronRight} />
                    </div>
                    @if (isOpen.value) {
                        <ul class="lotus-nav-subnav-list" style={{ maxHeight: `${maxHeight}px` }} role="menu">
                            {children}
                        </ul>
                    }
                </>
            }
        </li>

        <style>
            .lotus-nav-subnav {
                list-style: none;
            }

            .lotus-nav-subnav-title {
                justify-content: space-between;
            }

            /* 上面这条带作用域 hash，优先级高于 item.tsrx 里 :global 的折叠居中规则，这里补回 */
            .lotus-nav-subnav-title.lotus-nav-item-collapsed {
                justify-content: center;
            }

            /* 折叠/水平模式下标题包在 Popover 触发器里，触发器默认 inline-block 会按内容收缩 */
            .lotus-nav-subnav :global(.lotus-popover-trigger) {
                display: block;
            }

            .lotus-nav-subnav-title :global(.lotus-nav-item-text) {
                flex: 1;
                min-width: 0;
            }

            .lotus-nav-subnav-title :global(.lotus-nav-subnav-toggle) {
                width: 14px;
                height: 14px;
                transition: transform 0.2s ease;
            }

            .lotus-nav-subnav-title :global(.lotus-nav-subnav-toggle-open) {
                transform: rotate(180deg);
            }

            .lotus-nav-subnav-list {
                list-style: none;
                margin: 0;
                padding: 0;
                overflow: hidden;
            }

            .lotus-nav-subnav-popover-list {
                list-style: none;
                margin: 0;
                padding: 4px;
                min-width: 160px;
            }
        </style>
    </>
}
