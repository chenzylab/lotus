import { track, type Tracked } from 'ripple';
import {
    clampPercent,
    calcCircleGeometry,
    resolveGradientStroke,
    type ProgressType,
    type ProgressDirection,
    type ProgressSize,
    type ProgressStrokeLinecap,
    type ProgressStrokeStop,
} from '@lotus/foundation/feedback/progress';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { ProgressType, ProgressDirection, ProgressSize, ProgressStrokeLinecap, ProgressStrokeStop };

export interface ProgressProps {
    /** 需要外部状态持续驱动（如 Upload 上传中进度条实例持续存在、百分比逐步
     * 推进）时传 `track()` 容器本身而非 `.value`——普通 number 只在挂载时捕获
     * 一次（真机复现：Upload onProgress 回报 20→80，进度条始终停在 0%）。 */
    percent?: MaybeTracked<number>;
    type?: ProgressType;
    direction?: ProgressDirection;
    size?: ProgressSize;
    width?: number;
    strokeWidth?: number;
    strokeLinecap?: ProgressStrokeLinecap;
    stroke?: string | ProgressStrokeStop[];
    strokeGradient?: boolean;
    orbitStroke?: string;
    showInfo?: boolean;
    format?: (percent: number) => any;
    motion?: boolean;
    /** 不确定态：展示进度未知的加载动画，line/circle 均支持。开启后 `percent`
     * 被忽略、`showInfo` 百分比文案隐藏（对齐 Semi）。 */
    indeterminate?: boolean;
    style?: Record<string, any>;
    class?: string;
    id?: string;
    'aria-label'?: MaybeTracked<string>;
    'aria-labelledby'?: string;
    /** 显式覆盖 aria-valuetext；不传时若 `format` 返回字符串/数字会自动同步。 */
    'aria-valuetext'?: string;
}

const DEFAULT_FORMAT = (percent: number) => `${percent}%`;

/**
 * Progress：line/circle 两种类型。数值动画在自研的 `animateValue` 工具上实现
 * （不依赖第三方动画库），多段渐变描边色的插值算法在 Foundation 层自研（对齐
 * Semi `generates.ts` 的算法结构，但移除了其专属调色板 token 语法糖，只保留
 * 标准 hex/rgb/hsl 格式支持）。
 */
export function Progress({
    percent = 0,
    type = 'line',
    direction = 'horizontal',
    size = 'default',
    width,
    strokeWidth = 4,
    strokeLinecap = 'round',
    stroke,
    strokeGradient = false,
    orbitStroke,
    showInfo = false,
    format = DEFAULT_FORMAT,
    motion = true,
    indeterminate = false,
    style,
    class: className,
    id,
    'aria-label': ariaLabel,
    'aria-labelledby': ariaLabelledBy,
    'aria-valuetext': ariaValueTextProp,
}: ProgressProps) @{
    // 数值变化的平滑过渡交给纯 CSS transition（.lotus-progress-track-inner
    // 的 width/height、.lotus-progress-circle-ring-inner 的 stroke-dashoffset），
    // 不用 JS 逐帧计算中间值——核对 Semi 一手来源（progress.scss 只有
    // `transition: width`/`transition: stroke-dashoffset`，没有任何 JS 帧
    // 驱动逻辑）确认纯 CSS 方案就是标准做法，进度条填充这类场景不需要
    // "精确到帧"的控制粒度。displayPercent 现在就是 percent 本身：
    // aria-valuenow/文案应该反映真实目标值，不该跟着视觉动画过程报告
    // 中间态数字。
    const displayPercent = track<number>(() => clampPercent(resolveProp(percent) ?? 0));

    const resolvedStroke = track<string | undefined>(() => {
        if (stroke === undefined) return undefined;
        if (typeof stroke === 'string') return stroke;
        return resolveGradientStroke(stroke, displayPercent.value, strokeGradient);
    });

    const classes = track<string>(() =>
        [
            'lotus-progress',
            `lotus-progress-${type}`,
            `lotus-progress-size-${size}`,
            type === 'line' ? `lotus-progress-direction-${direction}` : '',
            motion ? '' : 'lotus-progress-no-motion',
            indeterminate ? 'lotus-progress-indeterminate' : '',
            className ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    const resolvedWidth = width ?? (size === 'small' ? 24 : 72);
    const geometry = track(() => calcCircleGeometry(resolvedWidth, strokeWidth, displayPercent.value, indeterminate));
    const text = track(() => format(displayPercent.value));
    // aria-valuetext 只接受纯文本，format 可以返回任意 JSX（Progress 展示层不限制
    // 自定义内容的复杂度）——只在 format 的返回值恰好是字符串/数字这类可以安全转
    // 成文本的场景才设置，复杂 JSX 场景保持不设置，退化为屏幕阅读器读原始百分比
    // 数值而非报错或读出 "[object Object]" 这类无意义内容。不设置时不能传空字符串
    // 占位——空字符串会被部分屏幕阅读器当成"显式覆盖为空白"而不是"未设置"，效果
    // 反而比不设置更差，所以用 undefined 让浏览器彻底忽略这个属性。
    // indeterminate 时进度语义无意义，aria-valuenow/aria-valuetext 均不设置
    // （对齐 Semi：indeterminate ? undefined : percNumber）。
    const ariaValueText = track<string | undefined>(() =>
        indeterminate ? undefined : (ariaValueTextProp ?? (typeof text.value === 'string' || typeof text.value === 'number' ? String(text.value) : undefined)),
    );
    const ariaValueNow = track<number | undefined>(() => (indeterminate ? undefined : displayPercent.value));

    <>
        @if (type === 'line') {
            <div
                id={id}
                class={classes.value}
                style={style}
                role="progressbar"
                aria-valuemin={0}
                aria-valuemax={100}
                aria-valuenow={ariaValueNow.value}
                aria-valuetext={ariaValueText.value}
                aria-label={resolveProp(ariaLabel)}
                aria-labelledby={ariaLabelledBy}
            >
                <div class="lotus-progress-track" style={orbitStroke ? { backgroundColor: orbitStroke } : {}} aria-hidden={true}>
                    <div
                        class={['lotus-progress-track-inner', indeterminate ? 'lotus-progress-track-inner-indeterminate' : ''].filter(Boolean).join(' ')}
                        style={{
                            background: resolvedStroke.value ?? '',
                            ...(indeterminate ? {} : { [direction === 'horizontal' ? 'width' : 'height']: `${displayPercent.value}%` }),
                        }}
                        aria-hidden={true}
                    />
                </div>
                @if (showInfo && !indeterminate) {
                    <div class="lotus-progress-line-text">{text.value}</div>
                }
            </div>
        } @if (type === 'circle') {
            <div
                id={id}
                class={classes.value}
                style={style}
                role="progressbar"
                aria-valuemin={0}
                aria-valuemax={100}
                aria-valuenow={ariaValueNow.value}
                aria-valuetext={ariaValueText.value}
                aria-label={resolveProp(ariaLabel)}
                aria-labelledby={ariaLabelledBy}
            >
                <svg class="lotus-progress-circle-ring" height={resolvedWidth} width={resolvedWidth} aria-hidden={true}>
                    <circle
                        class="lotus-progress-circle-ring-track"
                        stroke-dashoffset={0}
                        stroke-width={strokeWidth}
                        stroke-dasharray={geometry.value.strokeDasharray}
                        stroke-linecap={strokeLinecap}
                        fill="transparent"
                        style={orbitStroke ? { stroke: orbitStroke } : {}}
                        r={geometry.value.radius}
                        cx={resolvedWidth / 2}
                        cy={resolvedWidth / 2}
                    />
                    <circle
                        class={['lotus-progress-circle-ring-inner', indeterminate ? 'lotus-progress-circle-ring-inner-indeterminate' : ''].filter(Boolean).join(' ')}
                        stroke-dashoffset={geometry.value.strokeDashoffset}
                        stroke-width={strokeWidth}
                        stroke-dasharray={geometry.value.strokeDasharray}
                        stroke-linecap={strokeLinecap}
                        fill="transparent"
                        style={resolvedStroke.value ? { stroke: resolvedStroke.value } : {}}
                        r={geometry.value.radius}
                        cx={resolvedWidth / 2}
                        cy={resolvedWidth / 2}
                    />
                </svg>
                @if (showInfo && size !== 'small' && !indeterminate) {
                    <span class="lotus-progress-circle-text">{text.value}</span>
                }
            </div>
        }

        <style>
            .lotus-progress-line {
                display: flex;
                align-items: center;
                gap: var(--lotus-spacing-tight);
            }

            .lotus-progress-direction-vertical {
                flex-direction: column;
                height: 100%;
            }

            .lotus-progress-track {
                flex: 1;
                position: relative;
                overflow: hidden;
                border-radius: var(--lotus-border-radius-full);
                background: var(--lotus-color-fill-0);
            }

            .lotus-progress-direction-horizontal .lotus-progress-track {
                height: var(--lotus-progress-track-thickness, 8px);
            }

            .lotus-progress-direction-vertical .lotus-progress-track {
                width: var(--lotus-progress-track-thickness, 8px);
                height: 100%;
            }

            .lotus-progress-size-small .lotus-progress-track {
                --lotus-progress-track-thickness: 6px;
            }

            .lotus-progress-size-large .lotus-progress-track {
                --lotus-progress-track-thickness: 10px;
            }

            .lotus-progress-track-inner {
                position: absolute;
                inset-inline-start: 0;
                bottom: 0;
                background: var(--lotus-color-success);
                border-radius: var(--lotus-border-radius-full);
                transition: background-color 0.2s ease, width 0.3s linear, height 0.3s linear;
            }

            .lotus-progress-direction-horizontal .lotus-progress-track-inner {
                top: 0;
                height: 100%;
            }

            .lotus-progress-direction-vertical .lotus-progress-track-inner {
                right: 0;
                width: 100%;
            }

            .lotus-progress-no-motion .lotus-progress-track-inner {
                transition-duration: 0s;
            }

            .lotus-progress-direction-horizontal .lotus-progress-track-inner-indeterminate {
                width: 35%;
                transition: none;
                animation: lotus-progress-indeterminate-slide 1.6s ease-in-out infinite;
            }

            .lotus-progress-direction-vertical .lotus-progress-track-inner-indeterminate {
                height: 35%;
                width: 100%;
                transition: none;
                animation: lotus-progress-indeterminate-slide-vertical 1.6s ease-in-out infinite;
            }

            @keyframes lotus-progress-indeterminate-slide {
                0% { transform: translateX(-120%); }
                55% { transform: translateX(300%); }
                100% { transform: translateX(300%); }
            }

            @keyframes lotus-progress-indeterminate-slide-vertical {
                0% { transform: translateY(-120%); }
                55% { transform: translateY(300%); }
                100% { transform: translateY(300%); }
            }

            @keyframes lotus-progress-indeterminate-rotate {
                from { transform: rotate(0deg); }
                to { transform: rotate(360deg); }
            }

            .lotus-progress-line-text {
                flex-shrink: 0;
                font-size: var(--lotus-font-label-size);
                color: var(--lotus-color-text-1);
                min-width: 2.5em;
                text-align: end;
            }

            .lotus-progress-circle {
                position: relative;
                display: inline-flex;
                align-items: center;
                justify-content: center;
            }

            .lotus-progress-circle-ring-track {
                stroke: var(--lotus-color-fill-1);
            }

            .lotus-progress-circle-ring-inner {
                stroke: var(--lotus-color-success);
                transform: rotate(-90deg);
                transform-origin: center;
                transition: stroke 0.2s ease, stroke-dashoffset 0.3s linear;
            }

            .lotus-progress-no-motion .lotus-progress-circle-ring-inner {
                transition-duration: 0s;
            }

            .lotus-progress-circle-ring-inner-indeterminate {
                transform: rotate(0deg);
                transform-origin: center;
                animation: lotus-progress-indeterminate-rotate 1.2s linear infinite;
            }

            .lotus-progress-circle-text {
                position: absolute;
                font-size: var(--lotus-font-label-size);
                color: var(--lotus-color-text-0);
            }
        </style>
    </>
}
