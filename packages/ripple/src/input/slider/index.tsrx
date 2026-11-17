import { track, untrack, effect } from 'ripple';
import {
    SliderFoundation,
    type SliderState,
    type SliderFoundationOptions,
    type SliderValue,
    type SliderHandle,
    type RailRect,
} from '@lotus/foundation/input/slider';
import { Tooltip } from '../../show/tooltip/index.tsrx';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface SliderHandleDotStyle {
    color?: string;
    size?: string;
}

export interface SliderProps {
    min?: number;
    max?: number;
    step?: number;
    value?: MaybeTracked<SliderValue>;
    defaultValue?: SliderValue;
    range?: boolean;
    marks?: Record<number, string>;
    included?: boolean;
    vertical?: boolean;
    verticalReverse?: boolean;
    disabled?: MaybeTracked<boolean>;
    tipFormatter?: ((value: number) => any) | null;
    /** 手柄圆点自定义样式；range 模式下可传数组分别配置两个手柄。 */
    handleDot?: SliderHandleDotStyle | SliderHandleDotStyle[];
    /** 轨道自定义样式。 */
    railStyle?: Record<string, any>;
    /** 拖拽提示 Tooltip 是否带箭头。 */
    showArrow?: boolean;
    /** hover 时是否展示最大值/最小值边界提示。 */
    showBoundary?: boolean;
    /** marks 刻度标签是否显示。 */
    showMarkLabel?: boolean;
    /** 轨道上的 mark 刻度点是否也带 Tooltip。 */
    tooltipOnMark?: boolean;
    /** 是否始终显示 Tooltip（不传时仅拖拽/聚焦态显示）。 */
    tooltipVisible?: boolean;
    /** 为滑块当前值提供用户友好的可访问性名称；参数 index 是 range 模式下的手柄序号（0=min，1=max）。 */
    getAriaValueText?: (value: number, index?: number) => string;
    /** 静态覆盖 aria-valuetext；`getAriaValueText` 同时存在时优先级更高（对齐 Semi）。 */
    'aria-valuetext'?: string;
    onChange?: (value: SliderValue) => void;
    onAfterChange?: (value: SliderValue) => void;
    onMouseUp?: (event: MouseEvent) => void;
    'aria-label'?: string;
    'aria-labelledby'?: string;
    style?: Record<string, any>;
    class?: string;
}

function isPair(value: SliderValue): value is [number, number] {
    return Array.isArray(value);
}

function defaultValueFor(range: boolean, min: number): SliderValue {
    return range ? [min, min] : min;
}

/**
 * Slider：滑动输入条，单值/range 双滑块共用同一组件（对齐 Semi 用 `range` prop
 * 切换而非拆两个组件）。拖拽状态机移植自 Semi semi-foundation/slider/foundation.ts
 * 的算法思路：Foundation 只做像素↔数值换算和纯状态计算，轨道尺寸
 * （getBoundingClientRect）和 document 级 mousemove/mouseup 监听留给本组件，
 * 复用 Resizable 已验证的"effect() 里无条件注册 document 监听、handler 内部
 * 按 state.dragging 判断是否是当前活跃拖拽"模式，不在 mousedown/mouseup 时
 * 反复增删监听器。
 */
export function Slider({
    min = 0,
    max = 100,
    step = 1,
    value: valueProp,
    defaultValue,
    range = false,
    marks,
    included = true,
    vertical = false,
    verticalReverse = false,
    disabled: disabledProp = false,
    tipFormatter,
    handleDot,
    railStyle,
    showArrow = true,
    showBoundary = false,
    showMarkLabel = true,
    tooltipOnMark = false,
    tooltipVisible,
    getAriaValueText,
    'aria-valuetext': ariaValueText,
    onChange,
    onAfterChange,
    onMouseUp,
    'aria-label': ariaLabel,
    'aria-labelledby': ariaLabelledBy,
    style,
    class: className,
}: SliderProps) @{
    const value = track(() => resolveProp(valueProp));
    const disabled = track(() => !!resolveProp(disabledProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const isControlled = valueProp !== undefined;

    const state = track<SliderState>({
        value: isControlled ? value.value! : (defaultValue ?? defaultValueFor(range, min)),
        dragging: false,
        focusPos: false,
    });

    const foundationOpts: SliderFoundationOptions = { min, max, step, range, vertical, verticalReverse, isRtl: untrack(() => locale.value).dir === 'rtl' };

    // min/max/step 等其它配置项对齐全代码库既定架构，都是挂载时固化、不响应
    // 后续 prop 变化——但方向是运行时可能切换的全局状态（ConfigProvider.direction
    // 或 locale 切换），Slider 若一直固化挂载时的方向会导致"切换语言方向后，
    // 已经渲染在页面上的 Slider 拖拽方向和视觉位置不再对应"这个真实可用性问题，
    // 所以这一项需要显式保持同步（复用同一个 opts 对象引用，Foundation 内部
    // 读的是 this.opts，不需要重新构造 Foundation 实例）。
    effect(() => {
        foundationOpts.isRtl = locale.value.dir === 'rtl';
    });

    const foundation = new SliderFoundation(
        {
            getState: () => untrack(() => state.value),
            setState: (patch: Partial<SliderState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
        },
        foundationOpts,
    );

    const hasBeenControlled = track<boolean>(false);
    effect(() => {
        if (value.value === undefined) return;
        untrack(() => { hasBeenControlled.value = true; });
        untrack(() => { state.value = { ...state.value, value: value.value! }; });
    });

    let railNode: HTMLElement | null = null;
    const railRect = track<RailRect>({ left: 0, top: 0, width: 0, height: 0 });

    function measureRail(): RailRect {
        if (!railNode) return untrack(() => railRect.value);
        const r = railNode.getBoundingClientRect();
        const measured: RailRect = { left: r.left, top: r.top, width: r.width, height: r.height };
        untrack(() => { railRect.value = measured; });
        return measured;
    }

    function emitChange(next: SliderValue) {
        onChange?.(next);
    }

    function emitAfterChange() {
        onAfterChange?.(untrack(() => state.value).value);
    }

    function handlePointerDownOnHandle(handler: SliderHandle) {
        if (disabled.value) return;
        measureRail();
        foundation.onHandleDown(handler);
    }

    function handleRailPointerDown(event: MouseEvent) {
        if (disabled.value) return;
        if (event.target instanceof HTMLElement && event.target.closest('.lotus-slider-handle')) return;
        const rect = measureRail();
        const result = foundation.onRailClick(event.clientX, event.clientY, rect);
        if (result?.changed) emitChange(result.value);
        foundation.onHandleDown(result?.handler ?? 'min');
    }

    effect(() => {
        const handleMove = (event: MouseEvent) => {
            const current = untrack(() => state.value);
            if (!current.dragging) return;
            const rect = untrack(() => railRect.value);
            const result = foundation.onHandleMove(event.clientX, event.clientY, rect);
            if (result?.changed) emitChange(result.value);
        };
        const handleUp = (event: MouseEvent) => {
            const current = untrack(() => state.value);
            if (!current.dragging) return;
            foundation.onHandleUp();
            emitAfterChange();
            onMouseUp?.(event);
        };
        document.addEventListener('mousemove', handleMove);
        document.addEventListener('mouseup', handleUp);
        return () => {
            document.removeEventListener('mousemove', handleMove);
            document.removeEventListener('mouseup', handleUp);
        };
    });

    function handleKeyDown(event: KeyboardEvent, handler: SliderHandle) {
        if (disabled.value) return;
        const navigationKeys = ['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'PageUp', 'PageDown', 'Home', 'End'];
        if (!navigationKeys.includes(event.key)) return;
        event.preventDefault();
        const result = foundation.handleKeyDown(event.key, handler);
        if (result?.changed) {
            emitChange(result.value);
            emitAfterChange();
        }
    }

    function handleBlur() {
        foundation.onBlur();
    }

    const minValue = track<number>(() => (isPair(state.value.value) ? state.value.value[0] : (state.value.value as number)));
    const maxValue = track<number>(() => (isPair(state.value.value) ? state.value.value[1] : (state.value.value as number)));

    const trackStyle = track<Record<string, any>>(() => {
        const startPercent = range ? foundation.valueToPercent(minValue.value) : 0;
        const endPercent = foundation.valueToPercent(maxValue.value);
        if (!included) return { display: 'none' };
        if (vertical) {
            return verticalReverse
                ? { top: `${startPercent}%`, height: `${endPercent - startPercent}%` }
                : { bottom: `${startPercent}%`, height: `${endPercent - startPercent}%` };
        }
        return { insetInlineStart: `${startPercent}%`, width: `${endPercent - startPercent}%` };
    });

    function handlePositionStyle(percent: number): Record<string, any> {
        if (vertical) {
            return verticalReverse ? { top: `${percent}%` } : { bottom: `${percent}%` };
        }
        return { insetInlineStart: `${percent}%` };
    }

    function formatTip(v: number): any {
        if (tipFormatter === null) return undefined;
        return tipFormatter ? tipFormatter(v) : v;
    }

    /** handleDot 可以是单个配置（两个手柄共用）或数组（index 0=min，1=max）。 */
    function resolveHandleDotStyle(index: number): Record<string, any> {
        if (!handleDot) return {};
        const dot = Array.isArray(handleDot) ? handleDot[index] : handleDot;
        if (!dot) return {};
        const style: Record<string, any> = {};
        if (dot.color) style.background = dot.color;
        if (dot.size) { style.width = dot.size; style.height = dot.size; }
        return style;
    }

    function resolveAriaValueText(v: number, index?: number): string | undefined {
        return getAriaValueText ? getAriaValueText(v, index) : ariaValueText;
    }

    const markList = track<Array<{ value: number; percent: number; label: string; active: boolean }>>(() => {
        if (!marks) return [];
        return Object.keys(marks).map((key) => {
            const v = Number(key);
            return { value: v, percent: foundation.valueToPercent(v), label: marks[v]!, active: foundation.isMarkActive(v) };
        });
    });

    const classes = track<string>(() =>
        [
            'lotus-slider',
            vertical ? 'lotus-slider-vertical' : 'lotus-slider-horizontal',
            disabled.value ? 'lotus-slider-disabled' : '',
            range ? 'lotus-slider-range' : '',
            className ?? '',
        ].filter(Boolean).join(' '),
    );

    <>
        <div class={classes.value} style={style}>
            <div
                class="lotus-slider-rail-wrapper"
                ref={(node: HTMLElement) => { railNode = node; }}
                onMouseDown={handleRailPointerDown}
            >
                <div class="lotus-slider-rail" style={railStyle}>
                    <div class="lotus-slider-track" style={trackStyle.value} />
                    @if (marks) {
                        <div class="lotus-slider-dots">
                            @for (const mark of markList.value; index mi; key mark.value) {
                                @if (tooltipOnMark) {
                                    <Tooltip trigger="hover" content={formatTip(mark.value)} position={vertical ? 'right' : 'top'}>
                                        <div
                                            class={['lotus-slider-dot', mark.active ? 'lotus-slider-dot-active' : ''].filter(Boolean).join(' ')}
                                            style={handlePositionStyle(mark.percent)}
                                        />
                                    </Tooltip>
                                } @else {
                                    <div
                                        class={['lotus-slider-dot', mark.active ? 'lotus-slider-dot-active' : ''].filter(Boolean).join(' ')}
                                        style={handlePositionStyle(mark.percent)}
                                    />
                                }
                            }
                        </div>
                    }
                </div>
                @if (marks && showMarkLabel) {
                    <div class="lotus-slider-marks">
                        @for (const mark of markList.value; index mi2; key mark.value) {
                            <div class="lotus-slider-mark" style={handlePositionStyle(mark.percent)}>{mark.label}</div>
                        }
                    </div>
                }

                @if (showBoundary) {
                    <>
                        <div class="lotus-slider-boundary lotus-slider-boundary-min">{min}</div>
                        <div class="lotus-slider-boundary lotus-slider-boundary-max">{max}</div>
                    </>
                }

                <Tooltip
                    trigger="custom"
                    visible={track(() => tooltipVisible ?? (state.value.dragging === 'min' || state.value.focusPos === 'min'))}
                    content={formatTip(minValue.value)}
                    position={vertical ? 'right' : 'top'}
                    showArrow={showArrow}
                >
                    <div
                        class="lotus-slider-handle"
                        style={{ ...handlePositionStyle(foundation.valueToPercent(minValue.value)), ...resolveHandleDotStyle(0) }}
                        role="slider"
                        tabIndex={disabled.value ? -1 : 0}
                        aria-label={ariaLabel}
                        aria-labelledby={ariaLabelledBy}
                        aria-valuemin={min}
                        aria-valuemax={range ? maxValue.value : max}
                        aria-valuenow={minValue.value}
                        aria-valuetext={resolveAriaValueText(minValue.value, range ? 0 : undefined)}
                        aria-disabled={disabled.value}
                        onMouseDown={() => handlePointerDownOnHandle('min')}
                        onKeyDown={(e: KeyboardEvent) => handleKeyDown(e, 'min')}
                        onBlur={handleBlur}
                    />
                </Tooltip>

                @if (range) {
                    <Tooltip
                        trigger="custom"
                        visible={track(() => tooltipVisible ?? (state.value.dragging === 'max' || state.value.focusPos === 'max'))}
                        content={formatTip(maxValue.value)}
                        position={vertical ? 'right' : 'top'}
                        showArrow={showArrow}
                    >
                        <div
                            class="lotus-slider-handle"
                            style={{ ...handlePositionStyle(foundation.valueToPercent(maxValue.value)), ...resolveHandleDotStyle(1) }}
                            role="slider"
                            tabIndex={disabled.value ? -1 : 0}
                            aria-label={ariaLabel}
                            aria-labelledby={ariaLabelledBy}
                            aria-valuemin={minValue.value}
                            aria-valuemax={max}
                            aria-valuenow={maxValue.value}
                            aria-valuetext={resolveAriaValueText(maxValue.value, 1)}
                            aria-disabled={disabled.value}
                            onMouseDown={() => handlePointerDownOnHandle('max')}
                            onKeyDown={(e: KeyboardEvent) => handleKeyDown(e, 'max')}
                            onBlur={handleBlur}
                        />
                    </Tooltip>
                }
            </div>
        </div>

        <style>
            .lotus-slider {
                display: inline-block;
                width: 100%;
                padding: 8px 0;
            }

            .lotus-slider-vertical {
                width: auto;
                height: 100%;
                padding: 0 8px;
            }

            .lotus-slider-rail-wrapper {
                position: relative;
            }

            /* hover 到轨道时展示最大值/最小值边界提示（showBoundary），默认隐藏。 */
            .lotus-slider-boundary {
                position: absolute;
                top: -20px;
                font-size: var(--lotus-font-caption-size);
                color: var(--lotus-color-text-2);
                opacity: 0;
                transition: opacity 0.2s ease;
                pointer-events: none;
            }

            .lotus-slider-rail-wrapper:hover .lotus-slider-boundary {
                opacity: 1;
            }

            .lotus-slider-boundary-min {
                inset-inline-start: 0;
            }

            .lotus-slider-boundary-max {
                inset-inline-end: 0;
            }

            .lotus-slider-rail {
                position: relative;
                height: 4px;
                border-radius: 2px;
                background: var(--lotus-color-fill-1);
                cursor: pointer;
            }

            .lotus-slider-vertical .lotus-slider-rail-wrapper {
                height: 100%;
            }

            .lotus-slider-vertical .lotus-slider-rail {
                width: 4px;
                height: 100%;
            }

            .lotus-slider-disabled .lotus-slider-rail {
                cursor: not-allowed;
                opacity: 0.5;
            }

            .lotus-slider-track {
                position: absolute;
                top: 0;
                bottom: 0;
                height: 4px;
                border-radius: 2px;
                background: var(--lotus-color-primary);
            }

            .lotus-slider-vertical .lotus-slider-track {
                top: auto;
                left: 0;
                right: 0;
                width: 4px;
                height: auto;
            }

            .lotus-slider-handle {
                position: absolute;
                top: 50%;
                width: 14px;
                height: 14px;
                margin-inline-start: -7px;
                margin-top: -7px;
                border-radius: 50%;
                background: var(--lotus-color-bg-1);
                border: 2px solid var(--lotus-color-primary);
                cursor: pointer;
                box-sizing: border-box;
                touch-action: none;
            }

            .lotus-slider-vertical .lotus-slider-handle {
                top: auto;
                left: 50%;
                margin-left: -7px;
                margin-top: -7px;
            }

            .lotus-slider-handle:focus-visible {
                box-shadow: 0 0 0 3px var(--lotus-color-primary-light, rgba(0, 100, 250, 0.2));
                outline: none;
            }

            .lotus-slider-disabled .lotus-slider-handle {
                cursor: not-allowed;
                border-color: var(--lotus-color-text-3);
            }

            .lotus-slider-dots {
                position: absolute;
                inset: 0;
            }

            .lotus-slider-dot {
                position: absolute;
                top: 50%;
                width: 6px;
                height: 6px;
                margin-inline-start: -3px;
                margin-top: -3px;
                border-radius: 50%;
                background: var(--lotus-color-bg-1);
                border: 1px solid var(--lotus-color-border);
            }

            .lotus-slider-dot-active {
                border-color: var(--lotus-color-primary);
            }

            .lotus-slider-marks {
                position: relative;
                margin-top: 8px;
                height: 18px;
            }

            .lotus-slider-mark {
                position: absolute;
                transform: translateX(-50%);
                font-size: var(--lotus-font-caption-size);
                color: var(--lotus-color-text-2);
                white-space: nowrap;
            }

            .lotus-slider-vertical .lotus-slider-marks {
                position: absolute;
                inset-inline-start: 16px;
                top: 0;
                bottom: 0;
                width: auto;
                margin-top: 0;
            }

            .lotus-slider-vertical .lotus-slider-mark {
                transform: translateY(50%);
            }
        </style>
    </>
}
