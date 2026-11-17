import { track, untrack, effect } from 'ripple';
import {
    PinCodeFoundation,
    type PinCodeState,
    type PinCodeFormat,
} from '@lotus/foundation/input/pin-code';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type PinCodeSize = 'small' | 'default' | 'large';
export type PinCodeValidateStatus = 'default' | 'error' | 'warning';

export interface PinCodeApi {
    /** 命令式聚焦指定格（对齐 Semi ref.current.focus(index)，比如校验失败后
     * 聚焦第一格）。index 必填，忠实对齐 Semi 签名（Semi 源码 focus 没有
     * 默认值分支，调研已核实），聚焦后同 Semi 一样把光标定位到该格内容
     * 末尾（setSelectionRange(1,1)，避免全选态影响后续输入）。 */
    focus: (index: number) => void;
    /** 命令式移出指定格的焦点，对齐 Semi ref.current.blur(index)，index
     * 同样必填。 */
    blur: (index: number) => void;
}

export interface PinCodeProps {
    value?: MaybeTracked<string>;
    defaultValue?: string;
    count?: number;
    format?: MaybeTracked<PinCodeFormat>;
    size?: PinCodeSize;
    disabled?: MaybeTracked<boolean>;
    autoFocus?: boolean;
    validateStatus?: MaybeTracked<PinCodeValidateStatus>;
    onChange?: (value: string) => void;
    onComplete?: (value: string) => void;
    getPinCodeApi?: (api: PinCodeApi) => void;
    'aria-label'?: string;
    style?: Record<string, any>;
    class?: string;
}

function inputModeFor(format: PinCodeFormat): 'numeric' | 'text' {
    return format === 'number' ? 'numeric' : 'text';
}

/**
 * PinCode：验证码/密码分格输入框。定位为"可见分格短码"，不做遮罩显示
 * （Semi 源码没有 format='mask' 这个能力，需要遮蔽显示的场景应该用
 * Input type="password"，调研已核实）。format 只支持 'number'/'mixed'/
 * RegExp/function 四种，忠实对齐 Semi 类型签名，不引入测试文件里出现但
 * 源码类型不支持的 'text' 幽灵值。
 *
 * 每格是手写裸 <input>（不复用 Input 组件——lotus Input 没有暴露 DOM
 * ref/裸态模式，调研已核实，对齐 TagInput/TextArea 已验证的裸 input +
 * ref 数组模式）。字符校验走"onInput 后回退"而非 onKeyPress 拦截：非法
 * 字符触发原生 input 事件后，Foundation.writeChar 返回 null，不写入
 * state，随后用 DOM 值同步回 state.valueList[index] 强制拉回，实现
 * "非法字符不留痕"的视觉效果（对齐 Semi 受控组件的隐式回退机制）。
 *
 * 焦点自动跳转/Backspace/Delete/方向键忠实对齐 Semi 行为（含"Backspace
 * 无条件清空当前格并回退"、"onComplete 判定写入索引是否为末格，不是
 * valueList 全部非空"这两条容易被误解为 bug 实则是 Semi 真实语义的细节，
 * Foundation 层已加注释说明）。IME 组合输入处理对齐参考实现 chenzy.design
 * 更严谨的方案（显式 onCompositionStart/onCompositionEnd 追踪组合中索引，
 * 组合结束后重新处理最终字符，而非仅被动检测 isComposing 标志位）。
 *
 * 键盘无障碍（role="group"+位次 aria-label+autocomplete="one-time-code"）
 * 对齐参考实现 chenzy.design 已验证的完整方案——Semi 源码在这一点完全
 * 空白（根容器无 role、单格无 aria-label，调研已核实），这是本次调研中
 * 少见的"Semi 全面空白、chenzy.design 全面补齐"的组件，直接采纳其方案
 * 作为 lotus 基线。
 */
export function PinCode({
    value: valueProp,
    defaultValue,
    count = 6,
    format: formatProp = 'number',
    size = 'default',
    disabled: disabledProp = false,
    autoFocus = true,
    validateStatus: validateStatusProp = 'default',
    onChange,
    onComplete,
    getPinCodeApi,
    'aria-label': ariaLabel,
    style,
    class: className,
}: PinCodeProps) @{
    const format = track(() => resolveProp(formatProp));
    const value = track(() => resolveProp(valueProp));
    const disabled = track(() => !!resolveProp(disabledProp));
    const validateStatus = track(() => resolveProp(validateStatusProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const isControlled = valueProp !== undefined;

    const state = track<PinCodeState>({
        valueList: (() => {
            const chars = (isControlled ? value.value : defaultValue)?.split('').slice(0, count) ?? [];
            const list = [...chars];
            while (list.length < count) {
                list.push('');
            }
            return list;
        })(),
    });

    const foundationOpts = { count, format: untrack(() => format.value) };
    const foundation = new PinCodeFoundation(
        {
            getState: () => untrack(() => state.value),
            setState: (patch: Partial<PinCodeState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
        },
        foundationOpts,
    );

    // count/format 运行时可能变化（如切换验证码位数/格式），Foundation 内部
    // writeChar/handlePaste 等方法都直接读 this.opts.count/format 做校验和
    // 边界判断——不显式同步会导致这些方法永远沿用挂载时刻的旧配置（对齐
    // Slider RTL opts 固化踩坑 #98 的教训与修复方式：不重新构造 Foundation，
    // 直接修改共享的 opts 对象引用即可让下一次方法调用读到新值）。
    effect(() => {
        foundationOpts.count = count;
        foundationOpts.format = format.value;
    });

    effect(() => {
        if (value.value === undefined) return;
        const v = value.value;
        // 读取 count 建立响应式依赖：count 变化时也要重新归一化 valueList 长度。
        count;
        untrack(() => foundation.syncValueList(v));
    });

    let cellNodes: Array<HTMLInputElement | null> = [];
    let composingIndex: number | null = null;

    getPinCodeApi?.({
        focus: (index) => {
            const node = cellNodes[index];
            node?.focus();
            node?.setSelectionRange(1, 1);
        },
        blur: (index) => cellNodes[index]?.blur(),
    });

    function emitChange(valueList: string[]) {
        onChange?.(valueList.join(''));
    }

    function moveFocus(index: number | null) {
        if (index === null) {
            cellNodes[cellNodes.length - 1]?.blur();
            return;
        }
        cellNodes[index]?.focus();
    }

    function handleCellInput(index: number, event: Event) {
        if (disabled.value) return;
        const input = event.target as HTMLInputElement;
        const raw = input.value;
        if (composingIndex === index) return;
        const char = raw.slice(-1);
        if (char === '') {
            input.value = untrack(() => state.value).valueList[index] ?? '';
            return;
        }
        const result = foundation.writeChar(index, char, isControlled);
        if (!result) {
            input.value = untrack(() => state.value).valueList[index] ?? '';
            return;
        }
        emitChange(result.valueList);
        if (result.completed) onComplete?.(result.valueList.join(''));
        moveFocus(result.focusIndex);
    }

    function handleCompositionStart(index: number) {
        composingIndex = index;
    }

    function handleCompositionEnd(index: number, event: CompositionEvent) {
        composingIndex = null;
        const char = event.data.slice(-1);
        const input = cellNodes[index];
        if (!char) {
            if (input) input.value = untrack(() => state.value).valueList[index] ?? '';
            return;
        }
        const result = foundation.writeChar(index, char, isControlled);
        if (!result) {
            if (input) input.value = untrack(() => state.value).valueList[index] ?? '';
            return;
        }
        emitChange(result.valueList);
        if (result.completed) onComplete?.(result.valueList.join(''));
        moveFocus(result.focusIndex);
    }

    function handleCellKeyDown(index: number, event: KeyboardEvent) {
        if (disabled.value) return;
        if (event.key !== 'Backspace' && event.key !== 'Delete' && event.key !== 'ArrowLeft' && event.key !== 'ArrowRight') return;
        event.preventDefault();
        const result = foundation.handleFocusMoveKey(event.key, index, isControlled);
        if (!result) return;
        if (event.key === 'Backspace' || event.key === 'Delete') emitChange(result.valueList);
        moveFocus(result.focusIndex);
    }

    function handleCellPaste(index: number, event: ClipboardEvent) {
        if (disabled.value) return;
        event.preventDefault();
        const text = event.clipboardData?.getData('text') ?? '';
        if (text === '') return;
        const result = foundation.handlePaste(index, text, isControlled);
        emitChange(result.valueList);
        if (result.completed) onComplete?.(result.valueList.join(''));
        moveFocus(result.focusIndex);
    }

    effect(() => {
        if (!autoFocus || disabled.value) return;
        untrack(() => cellNodes[0]?.focus());
    });

    const classes = track<string>(() =>
        [
            'lotus-pin-code',
            `lotus-pin-code-${size}`,
            validateStatus.value !== 'default' ? `lotus-pin-code-${validateStatus.value}` : '',
            disabled.value ? 'lotus-pin-code-disabled' : '',
            className ?? '',
        ].filter(Boolean).join(' '),
    );

    <>
        <div class={classes.value} style={style} role="group" aria-label={ariaLabel}>
            @for (const cell of state.value.valueList; index ci) {
                <input
                    type="text"
                    inputmode={inputModeFor(format.value)}
                    autocomplete="one-time-code"
                    class="lotus-pin-code-cell"
                    value={cell}
                    disabled={disabled.value}
                    maxlength={1}
                    aria-label={locale.value.PinCode.digitLabel(ci + 1, count)}
                    aria-invalid={validateStatus.value === 'error'}
                    onInput={(e: Event) => handleCellInput(ci, e)}
                    onKeyDown={(e: KeyboardEvent) => handleCellKeyDown(ci, e)}
                    onPaste={(e: ClipboardEvent) => handleCellPaste(ci, e)}
                    onCompositionStart={() => handleCompositionStart(ci)}
                    onCompositionEnd={(e: CompositionEvent) => handleCompositionEnd(ci, e)}
                    ref={(node: HTMLInputElement) => { cellNodes[ci] = node; }}
                />
            }
        </div>

        <style>
            .lotus-pin-code {
                display: inline-flex;
                gap: 8px;
            }

            .lotus-pin-code-cell {
                width: 40px;
                height: var(--lotus-height-control-default, 32px);
                text-align: center;
                border: 1px solid var(--lotus-color-border);
                border-radius: var(--lotus-border-radius-small, 4px);
                background: var(--lotus-color-bg-1);
                color: var(--lotus-color-text-0);
                font-family: var(--lotus-font-family);
                font-size: var(--lotus-font-body-size);
                outline: none;
                box-sizing: border-box;
            }

            .lotus-pin-code-cell:focus {
                border-color: var(--lotus-color-primary);
                box-shadow: 0 0 0 2px var(--lotus-color-primary-light, rgba(0, 100, 250, 0.2));
            }

            .lotus-pin-code-small .lotus-pin-code-cell {
                width: 32px;
                height: 24px;
            }

            .lotus-pin-code-large .lotus-pin-code-cell {
                width: 48px;
                height: 40px;
                font-size: var(--lotus-font-heading-size, 18px);
            }

            .lotus-pin-code-error .lotus-pin-code-cell {
                border-color: var(--lotus-color-danger, #d94711);
            }

            .lotus-pin-code-warning .lotus-pin-code-cell {
                border-color: var(--lotus-color-warning, #fadb14);
            }

            .lotus-pin-code-disabled .lotus-pin-code-cell {
                cursor: not-allowed;
                opacity: 0.6;
                background: var(--lotus-color-fill-0);
            }
        </style>
    </>
}
