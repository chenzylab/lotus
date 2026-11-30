import { track, type Tracked } from 'ripple';

import { ButtonFoundation } from '@lotus/foundation/basic/button';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type ButtonType = 'primary' | 'secondary' | 'tertiary' | 'warning' | 'danger';
export type ButtonTheme = 'solid' | 'borderless' | 'light' | 'outline';
export type ButtonSize = 'large' | 'default' | 'small';
export type ButtonIconPosition = 'left' | 'right';
export type ButtonHtmlType = 'button' | 'reset' | 'submit';

export interface ButtonProps {
    children?: any;
    type?: MaybeTracked<ButtonType>;
    theme?: MaybeTracked<ButtonTheme>;
    size?: ButtonSize;
    icon?: any;
    iconPosition?: ButtonIconPosition;
    block?: boolean;
    /** `disabled`/`loading` 若随外部状态变化（如"内容为空时禁用发送"、"提交中 loading"），
     * 须传 `track()` 容器本身——Ripple 0.4.0 后自定义组件的普通 prop 只在挂载时读取一次，
     * 传 `.value` 解出的布尔值不会驱动已挂载的 Button 更新（真机复现：AiChatInput 输入
     * 内容后发送按钮仍保持禁用）。传字面量的静态用法不受影响。 */
    disabled?: MaybeTracked<boolean>;
    loading?: MaybeTracked<boolean>;
    /** AI 多彩风格（对齐 Semi `colorful`），仅 type=primary/tertiary 有对应样式，其余 type 静默无视觉效果。 */
    colorful?: boolean;
    htmlType?: ButtonHtmlType;
    /** 去除水平方向内边距，仅对设置了 icon 的按钮有效（对齐 Semi）。true 等效 ['left','right']。 */
    noHorizontalPadding?: boolean | 'left' | 'right' | ('left' | 'right')[];
    /** 内容区域（`.lotus-button-content`）单独类名，不影响外层 `<button>` 的 class。 */
    contentClassName?: string;
    onClick?: (event: MouseEvent) => void;
    onMouseDown?: (event: MouseEvent) => void;
    onMouseEnter?: (event: MouseEvent) => void;
    onMouseLeave?: (event: MouseEvent) => void;
    'aria-label'?: string;
    style?: MaybeTracked<Record<string, any>>;
    class?: string;
    /** 其余属性（aria-*、data-*、id、title 等）透传到原生 button（对齐 Semi）。 */
    [key: string]: any;
}

/** 转圈 loading 图标：配合 `stroke-dasharray`/`stroke-dashoffset` + CSS `rotate` 动画实现
 *  圆环转圈效果，与 `@lotus/icons` 的 `IconSpin`（静态多彩风车图标，无环形描边、非转圈语义）
 *  设计意图不同，不能等价替换，保留内联实现。 */
function SpinnerIcon() {
    return <svg viewBox="0 0 16 16" width="14" height="14" class="lotus-button-spinner" aria-hidden={true}>
        <circle
            cx="8"
            cy="8"
            r="6.5"
            fill="none"
            stroke="currentColor"
            stroke-width="1.5"
            stroke-linecap="round"
            stroke-dasharray="28"
            stroke-dashoffset="10"
        />
    </svg>;
}

export function Button({
    children,
    type: typeProp = 'primary',
    theme: themeProp = 'light',
    size = 'default',
    icon,
    iconPosition = 'left',
    block = false,
    disabled = false,
    loading = false,
    colorful = false,
    htmlType = 'button',
    noHorizontalPadding,
    contentClassName,
    onClick,
    onMouseDown,
    onMouseEnter,
    onMouseLeave,
    'aria-label': ariaLabel,
    style: styleProp,
    class: className,
    ...rest
}: ButtonProps) @{
    const type = track(() => resolveProp(typeProp));
    const theme = track(() => resolveProp(themeProp));
    const style = track(() => resolveProp(styleProp));
    const foundation = new ButtonFoundation({
        getState: () => ({ disabled: !!resolveProp(disabled), loading: !!resolveProp(loading) }),
        setState: () => {},
    });

    const isIconOnly = !!icon && !children;

    const resolvedStyle = track<Record<string, any> | undefined>(() => {
        if (!icon || !noHorizontalPadding) return style.value;
        const sides = noHorizontalPadding === true ? ['left', 'right'] : Array.isArray(noHorizontalPadding) ? noHorizontalPadding : [noHorizontalPadding];
        const paddingOverrides: Record<string, string> = {};
        if (sides.includes('left')) paddingOverrides.paddingLeft = '0px';
        if (sides.includes('right')) paddingOverrides.paddingRight = '0px';
        return { ...style.value, ...paddingOverrides };
    });

    // isDisabled/isLoading 必须是派生 track：disabled/loading 可能是外部传入的 Tracked
    // 容器，在 track 内经 resolveBooleanProp 读取 `.value` 才能建立响应式依赖。
    // （旧注释称"直接读 props 安全"，在 Ripple 0.4.0 props 变为一次性普通对象后已不成立。）
    const isDisabled = track<boolean>(() => !!resolveProp(disabled));
    const isLoading = track<boolean>(() => !!resolveProp(loading));
    const classes = track<string>(() =>
        [
            'lotus-button',
            `lotus-button-${type.value}`,
            `lotus-button-theme-${theme.value}`,
            `lotus-button-size-${size}`,
            block ? 'lotus-button-block' : '',
            isIconOnly ? 'lotus-button-icon-only' : '',
            isLoading.value ? 'lotus-button-loading' : '',
            isDisabled.value ? 'lotus-button-disabled' : '',
            colorful && (type.value === 'primary' || type.value === 'tertiary') ? 'lotus-button-colorful' : '',
            className ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    <>
        <button
            {...rest}
            type={htmlType}
            class={classes.value}
            style={resolvedStyle.value}
            disabled={isDisabled.value}
            aria-label={ariaLabel}
            aria-busy={isLoading.value}
            onClick={(event: MouseEvent) => {
                if (isDisabled.value || isLoading.value) {
                    event.preventDefault();
                    return;
                }
                foundation.handleClick(() => onClick?.(event));
            }}
            onMouseDown={(event: MouseEvent) => onMouseDown?.(event)}
            onMouseEnter={(event: MouseEvent) => onMouseEnter?.(event)}
            onMouseLeave={(event: MouseEvent) => onMouseLeave?.(event)}
        >
            @if (isLoading.value) {
                <span class="lotus-button-icon lotus-button-icon-left"><SpinnerIcon /></span>
            } @else {
                @if (icon && iconPosition === 'left') {
                    <span class="lotus-button-icon lotus-button-icon-left">{icon}</span>
                }
            }
            @if (children) {
                <span class={['lotus-button-content', contentClassName ?? ''].filter(Boolean).join(' ')}>{children}</span>
            }
            @if (!isLoading.value && icon && iconPosition === 'right') {
                <span class="lotus-button-icon lotus-button-icon-right">{icon}</span>
            }
        </button>

        <style>
            .lotus-button {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                gap: 6px;
                box-sizing: border-box;
                height: var(--lotus-height-control-default);
                padding: 0 var(--lotus-spacing-base);
                border: var(--lotus-border-width-control) solid transparent;
                border-radius: var(--lotus-border-radius-small);
                background: transparent;
                font-family: var(--lotus-font-family);
                font-size: var(--lotus-font-body-size);
                font-weight: var(--lotus-font-weight-semibold);
                line-height: 1;
                white-space: nowrap;
                cursor: pointer;
                transition: background-color 0.2s ease, border-color 0.2s ease, color 0.2s ease;
            }

            .lotus-button-size-large {
                height: var(--lotus-height-control-large);
                padding: 0 var(--lotus-spacing-base);
                font-size: var(--lotus-font-body-size);
            }

            .lotus-button-size-small {
                height: var(--lotus-height-control-small);
                padding: 0 var(--lotus-spacing-tight);
                font-size: var(--lotus-font-label-size);
            }

            .lotus-button-block {
                display: flex;
                width: 100%;
            }

            .lotus-button-icon-only {
                gap: 0;
                padding: 0;
                width: var(--lotus-height-control-default);
            }

            .lotus-button-icon-only.lotus-button-size-large {
                width: var(--lotus-height-control-large);
            }

            .lotus-button-icon-only.lotus-button-size-small {
                width: var(--lotus-height-control-small);
            }

            .lotus-button-icon {
                display: inline-flex;
                align-items: center;
                justify-content: center;
            }

            /* ---- solid：实心背景，白字，語義色三態直接映射 hover/active ---- */
            .lotus-button-theme-solid.lotus-button-primary {
                background: var(--lotus-color-primary);
                color: #ffffff;
            }
            .lotus-button-theme-solid.lotus-button-primary:hover:not(:disabled) {
                background: var(--lotus-color-primary-hover);
            }
            .lotus-button-theme-solid.lotus-button-primary:active:not(:disabled) {
                background: var(--lotus-color-primary-active);
            }

            .lotus-button-theme-solid.lotus-button-secondary {
                background: var(--lotus-color-secondary);
                color: #ffffff;
            }
            .lotus-button-theme-solid.lotus-button-secondary:hover:not(:disabled) {
                background: var(--lotus-color-secondary-hover);
            }
            .lotus-button-theme-solid.lotus-button-secondary:active:not(:disabled) {
                background: var(--lotus-color-secondary-active);
            }

            .lotus-button-theme-solid.lotus-button-tertiary {
                background: var(--lotus-color-tertiary);
                color: #ffffff;
            }
            .lotus-button-theme-solid.lotus-button-tertiary:hover:not(:disabled) {
                background: var(--lotus-color-tertiary-hover);
            }
            .lotus-button-theme-solid.lotus-button-tertiary:active:not(:disabled) {
                background: var(--lotus-color-tertiary-active);
            }

            .lotus-button-theme-solid.lotus-button-warning {
                background: var(--lotus-color-warning);
                color: #ffffff;
            }
            .lotus-button-theme-solid.lotus-button-warning:hover:not(:disabled) {
                background: var(--lotus-color-warning-hover);
            }
            .lotus-button-theme-solid.lotus-button-warning:active:not(:disabled) {
                background: var(--lotus-color-warning-active);
            }

            .lotus-button-theme-solid.lotus-button-danger {
                background: var(--lotus-color-danger);
                color: #ffffff;
            }
            .lotus-button-theme-solid.lotus-button-danger:hover:not(:disabled) {
                background: var(--lotus-color-danger-hover);
            }
            .lotus-button-theme-solid.lotus-button-danger:active:not(:disabled) {
                background: var(--lotus-color-danger-active);
            }

            /* ---- light：中性浅底 + 語義色文字，背景与 type 无关，仅取 fill 阶梯 ---- */
            .lotus-button-theme-light {
                background: var(--lotus-color-fill-0);
            }
            .lotus-button-theme-light:hover:not(:disabled) {
                background: var(--lotus-color-fill-1);
            }
            .lotus-button-theme-light:active:not(:disabled) {
                background: var(--lotus-color-fill-2);
            }
            .lotus-button-theme-light.lotus-button-primary { color: var(--lotus-color-primary); }
            .lotus-button-theme-light.lotus-button-secondary { color: var(--lotus-color-secondary); }
            .lotus-button-theme-light.lotus-button-tertiary { color: var(--lotus-color-tertiary); }
            .lotus-button-theme-light.lotus-button-warning { color: var(--lotus-color-warning); }
            .lotus-button-theme-light.lotus-button-danger { color: var(--lotus-color-danger); }

            /* ---- borderless：透明底 + 語義色文字，hover/active 借用中性 fill 阶梯 ---- */
            .lotus-button-theme-borderless {
                background: transparent;
            }
            .lotus-button-theme-borderless:hover:not(:disabled) {
                background: var(--lotus-color-fill-0);
            }
            .lotus-button-theme-borderless:active:not(:disabled) {
                background: var(--lotus-color-fill-1);
            }
            .lotus-button-theme-borderless.lotus-button-primary { color: var(--lotus-color-primary); }
            .lotus-button-theme-borderless.lotus-button-secondary { color: var(--lotus-color-secondary); }
            .lotus-button-theme-borderless.lotus-button-tertiary { color: var(--lotus-color-tertiary); }
            .lotus-button-theme-borderless.lotus-button-warning { color: var(--lotus-color-warning); }
            .lotus-button-theme-borderless.lotus-button-danger { color: var(--lotus-color-danger); }

            /* ---- outline：透明底 + 語義色边框与文字，hover/active 借用中性 fill 阶梯 ---- */
            .lotus-button-theme-outline {
                background: transparent;
            }
            .lotus-button-theme-outline:hover:not(:disabled) {
                background: var(--lotus-color-fill-0);
            }
            .lotus-button-theme-outline:active:not(:disabled) {
                background: var(--lotus-color-fill-1);
            }
            .lotus-button-theme-outline.lotus-button-primary { color: var(--lotus-color-primary); border-color: var(--lotus-color-border); }
            .lotus-button-theme-outline.lotus-button-secondary { color: var(--lotus-color-secondary); border-color: var(--lotus-color-secondary); }
            .lotus-button-theme-outline.lotus-button-tertiary { color: var(--lotus-color-tertiary); border-color: var(--lotus-color-border); }
            .lotus-button-theme-outline.lotus-button-warning { color: var(--lotus-color-warning); border-color: var(--lotus-color-warning); }
            .lotus-button-theme-outline.lotus-button-danger { color: var(--lotus-color-danger); border-color: var(--lotus-color-danger); }

            /* ---- disabled：统一读中性 disabled token，与 type/theme 无关（light 主题背景例外沿用浅底） ---- */
            .lotus-button-disabled,
            .lotus-button:disabled {
                cursor: not-allowed;
                color: var(--lotus-color-disabled-text);
                border-color: transparent;
            }
            .lotus-button-theme-solid.lotus-button-disabled,
            .lotus-button-theme-solid:disabled {
                background: var(--lotus-color-disabled-bg);
            }
            .lotus-button-theme-light.lotus-button-disabled,
            .lotus-button-theme-light:disabled {
                background: var(--lotus-color-fill-0);
            }
            .lotus-button-theme-borderless.lotus-button-disabled,
            .lotus-button-theme-borderless:disabled,
            .lotus-button-theme-outline.lotus-button-disabled,
            .lotus-button-theme-outline:disabled {
                background: transparent;
                border-color: var(--lotus-color-disabled-border);
            }

            /* ---- colorful：AI 多彩风格，仅 primary/tertiary 生效（class 已在 JS 侧过滤），
               solid 走渐变背景，light/borderless 走渐变文字（background-clip:text） ---- */
            .lotus-button-theme-solid.lotus-button-colorful {
                background: var(--lotus-color-ai-general);
                color: #ffffff;
            }
            .lotus-button-theme-solid.lotus-button-colorful:hover:not(:disabled) {
                background: var(--lotus-color-ai-general-hover);
            }
            .lotus-button-theme-solid.lotus-button-colorful:active:not(:disabled) {
                background: var(--lotus-color-ai-general-active);
            }

            .lotus-button-theme-light.lotus-button-colorful,
            .lotus-button-theme-borderless.lotus-button-colorful {
                background-image: var(--lotus-color-ai-general);
                background-clip: text;
                -webkit-background-clip: text;
                color: transparent;
                -webkit-text-fill-color: transparent;
            }
            .lotus-button-theme-light.lotus-button-colorful :global(svg),
            .lotus-button-theme-borderless.lotus-button-colorful :global(svg) {
                color: var(--lotus-color-ai-purple);
            }

            .lotus-button-loading {
                pointer-events: none;
                cursor: not-allowed;
            }

            .lotus-button :global(.lotus-button-spinner) {
                animation: lotus-button-spin 0.8s linear infinite;
            }

            @keyframes lotus-button-spin {
                to {
                    transform: rotate(360deg);
                }
            }
        </style>
    </>
}

export interface ButtonGroupProps {
    children?: any;
    'aria-label'?: string;
    style?: Record<string, any>;
    class?: string;
}

/**
 * 按钮组：仅提供视觉分组容器（相邻按钮方形拼接、圆角只保留两端）。
 * Semi 的 ButtonGroup 靠 React.cloneElement 把 disabled/size/theme 强制注入每个子 Button——
 * Ripple 没有 children 反射/克隆能力，做不到这种"父层批量下发 props"，因此 lotus 版
 * ButtonGroup 退化为纯 CSS 容器：size/disabled/theme 等仍需在每个子 Button 上显式设置，
 * 这是在 Ripple 约束下的诚实设计取舍，而非简化阉割。
 */
export function ButtonGroup({ children, 'aria-label': ariaLabel, style, class: className }: ButtonGroupProps) @{
    const classes = ['lotus-button-group', className ?? ''].filter(Boolean).join(' ');

    <>
        <div class={classes} style={style} role="group" aria-label={ariaLabel}>
            {children}
        </div>

        <style>
            .lotus-button-group {
                display: inline-flex;
            }

            .lotus-button-group :global(.lotus-button) {
                border-radius: 0;
            }

            .lotus-button-group :global(.lotus-button:not(:last-child)) {
                border-inline-end-width: 0;
            }

            .lotus-button-group :global(.lotus-button-theme-outline:not(:last-child)) {
                margin-inline-end: -1px;
                border-inline-end-width: var(--lotus-border-width-control);
            }

            .lotus-button-group :global(.lotus-button:first-child) {
                border-start-start-radius: var(--lotus-border-radius-small);
                border-end-start-radius: var(--lotus-border-radius-small);
            }

            .lotus-button-group :global(.lotus-button:last-child) {
                border-start-end-radius: var(--lotus-border-radius-small);
                border-end-end-radius: var(--lotus-border-radius-small);
                border-inline-end-width: var(--lotus-border-width-control);
            }
        </style>
    </>
}
