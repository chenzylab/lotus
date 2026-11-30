import { track } from 'ripple';
import { resolveSteps, type StepItemInput as FoundationStepItemInput, type StepStatus, type StepsDirection, type StepsSize } from '@lotus/foundation/navigation/steps';
import { IconTickCircle, IconAlertCircle, IconAlertTriangle, IconChevronRight } from '@lotus/icons';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { StepStatus, StepsDirection, StepsSize };
export type StepsType = 'basic' | 'fill' | 'nav';

export interface StepItemInput extends FoundationStepItemInput {
    class?: string;
    style?: Record<string, any>;
    role?: string;
    'aria-label'?: string;
    onClick?: (event: MouseEvent) => void;
    onKeyDown?: (event: KeyboardEvent) => void;
}

export interface StepsProps {
    items: MaybeTracked<StepItemInput[]>;
    type?: StepsType;
    current?: MaybeTracked<number>;
    defaultCurrent?: number;
    initial?: number;
    status?: StepStatus;
    direction?: StepsDirection;
    size?: StepsSize;
    hasLine?: boolean;
    onChange?: (current: number) => void;
    style?: Record<string, any>;
    class?: string;
    'aria-label'?: string;
}

function StatusIcon({ status: statusProp, stepNumber }: { status: MaybeTracked<StepStatus>; stepNumber: number }) @{
    const status = track(() => resolveProp(statusProp));
    @if (status.value === 'error') {
        <IconAlertCircle />
    } @else if (status.value === 'finish') {
        <IconTickCircle />
    } @else if (status.value === 'warning') {
        <IconAlertTriangle />
    } @else {
        <span class="lotus-steps-item-number">{stepNumber + 1}</span>
    }
}

/**
 * Steps：basic/fill/nav 三种视觉变体共享同一套状态计算逻辑（resolveSteps
 * 纯函数，Foundation 层）。basic/fill 仅 CSS 呈现不同——对齐 Semi 的
 * BasicStep/FillStep 图标映射规则相同、仅样式差异这一事实。nav 是完全
 * 不同的极简导航条形态（对齐 Semi NavStep 源码核实：只有 title 一个
 * 内容项，不支持 icon/description/status，项间用 IconChevronRight 分隔，
 * 最后一项不展示分隔符），不复用 basic/fill 的图标/连接线渲染逻辑。
 * Ripple 无 React.cloneElement，用 items 数组 + 统一渲染取代 children
 * 组合（同 ButtonGroup 先例）。
 */
export function Steps({
    items,
    type = 'fill',
    current: currentProp,
    defaultCurrent = 0,
    initial = 0,
    status = 'process',
    direction = 'horizontal',
    size = 'default',
    hasLine = true,
    onChange,
    style,
    class: className,
    'aria-label': ariaLabel,
}: StepsProps) @{
    const current = track(() => resolveProp(currentProp));
    const isControlled = currentProp !== undefined;
    const state = track<number>(defaultCurrent);
    const displayCurrent = track<number>(() => (isControlled ? current.value! : state.value));

    const resolved = track(() => resolveSteps(resolveProp(items), displayCurrent.value, status, initial));
    type Step = (typeof resolved.value)[number];

    function changeStep(step: Step) {
        if (step.stepNumber === displayCurrent.value) return;
        if (!isControlled) state.value = step.stepNumber;
        onChange?.(step.stepNumber);
    }

    function handleClick(step: Step, event: MouseEvent) {
        if (step.disabled) return;
        step.onClick?.(event);
        changeStep(step);
    }

    function handleKeyDown(step: Step, event: KeyboardEvent) {
        if (step.disabled || event.target !== event.currentTarget) return;
        if (event.key !== 'Enter' && event.key !== ' ') return;
        event.preventDefault();
        step.onKeyDown?.(event);
        changeStep(step);
    }

    const classes = track<string>(() =>
        [
            'lotus-steps',
            `lotus-steps-${type}`,
            `lotus-steps-${direction}`,
            size !== 'default' ? `lotus-steps-${size}` : '',
            hasLine ? 'lotus-steps-hasline' : '',
            className ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    <>
        <div class={classes.value} style={style} role={ariaLabel ? 'group' : undefined} aria-label={ariaLabel}>
            @if (type === 'nav') {
                @for (const step of resolved.value; index i; key step.stepNumber) {
                    <div
                        role={step.role ?? 'button'}
                        tabIndex={step.disabled ? -1 : 0}
                        aria-label={step['aria-label']}
                        aria-disabled={step.disabled ? 'true' : undefined}
                        aria-current={step.active ? 'step' : undefined}
                        style={step.style}
                        class={[
                            'lotus-steps-item',
                            step.active ? 'lotus-steps-item-active' : '',
                            step.disabled ? 'lotus-steps-item-disabled' : '',
                            step.class ?? '',
                        ].filter(Boolean).join(' ')}
                        onClick={(event: MouseEvent) => handleClick(step, event)}
                        onKeyDown={(event: KeyboardEvent) => handleKeyDown(step, event)}
                    >
                        <div class="lotus-steps-item-container">
                            <div class="lotus-steps-item-content">
                                <div class="lotus-steps-item-title">{step.title}</div>
                            </div>
                            @if (i !== resolved.value.length - 1) {
                                <div class="lotus-steps-item-icon"><IconChevronRight /></div>
                            }
                        </div>
                    </div>
                }
            } @else {
            @for (const step of resolved.value; key step.stepNumber) {
                <div
                    role={step.role ?? 'button'}
                    tabIndex={step.disabled ? -1 : 0}
                    aria-label={step['aria-label']}
                    aria-disabled={step.disabled ? 'true' : undefined}
                    aria-current={step.active ? 'step' : undefined}
                    style={step.style}
                    class={[
                        'lotus-steps-item',
                        `lotus-steps-item-${step.status}`,
                        step.active ? 'lotus-steps-item-active' : '',
                        step.isPreErrorStep ? 'lotus-steps-item-pre-error' : '',
                        step.disabled ? 'lotus-steps-item-disabled' : '',
                        step.class ?? '',
                    ].filter(Boolean).join(' ')}
                    onClick={(event: MouseEvent) => handleClick(step, event)}
                    onKeyDown={(event: KeyboardEvent) => handleKeyDown(step, event)}
                >
                    <div class="lotus-steps-item-icon">
                        @if (step.icon) {
                            <>{step.icon}</>
                        } @if (!step.icon) {
                            <StatusIcon status={track(() => step.status)} stepNumber={step.stepNumber} />
                        }
                    </div>
                    <div class="lotus-steps-item-content">
                        @if (step.title) {
                            <div class="lotus-steps-item-title">{step.title}</div>
                        }
                        @if (step.description) {
                            <div class="lotus-steps-item-description">{step.description}</div>
                        }
                    </div>
                </div>
            }
            }
        </div>

        <style>
            .lotus-steps {
                display: flex;
                width: 100%;
            }

            .lotus-steps-horizontal {
                flex-direction: row;
            }

            .lotus-steps-vertical {
                flex-direction: column;
            }

            .lotus-steps-item {
                position: relative;
                display: flex;
                align-items: flex-start;
                gap: var(--lotus-spacing-tight);
                flex: 1;
                cursor: pointer;
            }

            .lotus-steps-item:focus-visible {
                outline: var(--lotus-border-width-control-focus) solid var(--lotus-color-focus-border);
                outline-offset: var(--lotus-spacing-extra-tight);
            }

            .lotus-steps-item-disabled {
                opacity: 0.5;
            }

            .lotus-steps-horizontal .lotus-steps-item:not(:last-child)::after {
                content: '';
                position: absolute;
                top: 12px;
                inset-inline-start: calc(24px + var(--lotus-spacing-tight));
                inset-inline-end: calc(-1 * (24px + var(--lotus-spacing-tight)) + 24px);
                height: 1px;
                background: var(--lotus-color-border);
            }

            .lotus-steps-hasline.lotus-steps-horizontal .lotus-steps-item-finish:not(:last-child)::after {
                background: var(--lotus-color-primary);
            }

            .lotus-steps-hasline.lotus-steps-horizontal .lotus-steps-item-pre-error:not(:last-child)::after {
                background: var(--lotus-color-danger);
            }

            .lotus-steps-vertical .lotus-steps-item {
                padding-bottom: var(--lotus-spacing-base);
            }

            .lotus-steps-vertical .lotus-steps-item:not(:last-child)::after {
                content: '';
                position: absolute;
                top: 24px;
                inset-inline-start: 12px;
                bottom: 0;
                width: 1px;
                background: var(--lotus-color-border);
            }

            .lotus-steps-hasline.lotus-steps-vertical .lotus-steps-item-finish:not(:last-child)::after {
                background: var(--lotus-color-primary);
            }

            .lotus-steps-item-icon {
                display: flex;
                align-items: center;
                justify-content: center;
                flex-shrink: 0;
                width: 24px;
                height: 24px;
                border-radius: var(--lotus-border-radius-full);
                font-size: var(--lotus-font-label-size);
                color: var(--lotus-color-text-1);
                border: 1px solid var(--lotus-color-border);
                z-index: 1;
                background: var(--lotus-color-bg-1);
            }

            .lotus-steps :global(.lotus-steps-item-number) {
                line-height: 1;
            }

            .lotus-steps-item-process .lotus-steps-item-icon,
            .lotus-steps-item-active .lotus-steps-item-icon {
                border-color: var(--lotus-color-primary);
                color: var(--lotus-color-primary);
            }

            .lotus-steps-item-finish .lotus-steps-item-icon {
                border-color: var(--lotus-color-primary);
                color: var(--lotus-color-primary);
            }

            .lotus-steps-item-error .lotus-steps-item-icon {
                border-color: var(--lotus-color-danger);
                color: var(--lotus-color-danger);
            }

            .lotus-steps-item-warning .lotus-steps-item-icon {
                border-color: var(--lotus-color-warning);
                color: var(--lotus-color-warning);
            }

            .lotus-steps-fill .lotus-steps-item-process .lotus-steps-item-icon,
            .lotus-steps-fill .lotus-steps-item-active .lotus-steps-item-icon,
            .lotus-steps-fill .lotus-steps-item-finish .lotus-steps-item-icon {
                background: var(--lotus-color-primary);
                color: #ffffff;
            }

            .lotus-steps-fill .lotus-steps-item-error .lotus-steps-item-icon {
                background: var(--lotus-color-danger);
                color: #ffffff;
            }

            .lotus-steps-fill .lotus-steps-item-warning .lotus-steps-item-icon {
                background: var(--lotus-color-warning);
                color: #ffffff;
            }

            .lotus-steps-item-content {
                display: flex;
                flex-direction: column;
                gap: 2px;
                min-width: 0;
            }

            .lotus-steps-item-title {
                font-size: var(--lotus-font-body-size);
                font-weight: var(--lotus-font-weight-semibold);
                color: var(--lotus-color-text-0);
            }

            .lotus-steps-item-wait .lotus-steps-item-title {
                color: var(--lotus-color-text-1);
                font-weight: var(--lotus-font-weight-regular);
            }

            .lotus-steps-item-description {
                font-size: var(--lotus-font-label-size);
                color: var(--lotus-color-text-1);
            }

            .lotus-steps-small .lotus-steps-item-icon {
                width: 20px;
                height: 20px;
            }

            .lotus-steps-small .lotus-steps-item-title {
                font-size: var(--lotus-font-label-size);
            }

            .lotus-steps-nav {
                display: inline-flex;
                flex-flow: row nowrap;
                width: auto;
            }

            .lotus-steps-nav .lotus-steps-item {
                flex: 1;
                cursor: pointer;
            }

            .lotus-steps-nav .lotus-steps-item:last-child {
                flex: none;
            }

            .lotus-steps-nav .lotus-steps-item::after {
                content: none;
            }

            .lotus-steps-nav .lotus-steps-item-container {
                display: flex;
                align-items: center;
                color: var(--lotus-color-text-2);
            }

            .lotus-steps-nav .lotus-steps-item-content {
                flex: 1;
                display: inline-block;
            }

            .lotus-steps-nav .lotus-steps-item-title {
                font-size: var(--lotus-font-heading-6-size, var(--lotus-font-body-size));
                max-width: 17em;
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
                font-weight: var(--lotus-font-weight-regular);
                color: inherit;
            }

            .lotus-steps-nav .lotus-steps-item-active .lotus-steps-item-title {
                color: var(--lotus-color-text-0);
                font-weight: var(--lotus-font-weight-semibold);
            }

            .lotus-steps-nav .lotus-steps-item-icon {
                display: inline-flex;
                flex: 1;
                justify-content: center;
                align-items: center;
                width: auto;
                height: auto;
                min-width: 60px;
                border: none;
                background: transparent;
                color: var(--lotus-color-text-3);
                font-size: 14px;
            }

            .lotus-steps-nav.lotus-steps-small .lotus-steps-item-title {
                font-size: var(--lotus-font-body-size);
            }
        </style>
    </>
}
