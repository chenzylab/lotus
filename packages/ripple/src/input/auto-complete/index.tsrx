import { useInputGroup } from '../input-group/input-group-context.js';
import { track, untrack, effect } from 'ripple';
import {
    AutoCompleteFoundation,
    normalizeOptions,
    type AutoCompleteState,
    type AutoCompleteValue,
    type AutoCompleteDataItem,
    type AutoCompleteOptionItem,
} from '@lotus/foundation/input/auto-complete';
import type { FloatingPosition } from '@lotus/foundation/base/floating-position';
import { Popover } from '../../show/popover/index.tsrx';
import { Input, type InputSize, type InputValidateStatus } from '../input/index.tsrx';
import { Spin } from '../../feedback/spin/index.tsrx';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';

export type AutoCompleteSize = InputSize;
export type AutoCompleteValidateStatus = InputValidateStatus;
export type { AutoCompleteValue, AutoCompleteDataItem };

function getOptionConfig(option: AutoCompleteOptionItem): { class?: string; style?: Record<string, any> } {
    return typeof option.raw === 'object' && option.raw !== null ? option.raw : {};
}

export interface AutoCompleteTriggerRenderProps {
    inputValue: AutoCompleteValue;
    value: AutoCompleteOptionItem[];
    open: boolean;
}

export interface AutoCompleteProps {
    data?: MaybeTracked<AutoCompleteDataItem[]>;
    value?: MaybeTracked<AutoCompleteValue>;
    defaultValue?: AutoCompleteValue;
    disabled?: MaybeTracked<boolean>;
    placeholder?: string;
    size?: MaybeTracked<AutoCompleteSize>;
    validateStatus?: MaybeTracked<AutoCompleteValidateStatus>;
    borderless?: boolean;
    showClear?: boolean;
    clearIcon?: any;
    position?: FloatingPosition;
    /** 打开面板时默认高亮第一个候选项，回车可直接选中，默认 false（对齐 Semi）。 */
    defaultActiveFirstOption?: boolean;
    loading?: MaybeTracked<boolean>;
    emptyContent?: any;
    /** 自定义候选项渲染。 */
    renderItem?: (option: AutoCompleteOptionItem) => any;
    /** 选中候选项后回填 input 的自定义转换，必须返回 string（对齐 Semi）。 */
    renderSelectedItem?: (option: AutoCompleteOptionItem) => string;
    /** 完全自定义触发器渲染，替换默认的 Input。 */
    triggerRender?: (props: AutoCompleteTriggerRenderProps) => any;
    id?: string;
    autoFocus?: boolean;
    /** onSelect 回调传 option 全量对象还是仅 value，默认 false（对齐 Semi）。 */
    onSelectWithObject?: boolean;
    getPopupContainer?: () => HTMLElement | null;
    zIndex?: number;
    stopPropagation?: boolean;
    autoAdjustOverflow?: boolean;
    motion?: boolean;
    mouseEnterDelay?: number;
    mouseLeaveDelay?: number;
    /** 下拉面板最小宽度是否对齐触发器宽度，默认 true（对齐 Semi）。 */
    dropdownMatchSelectWidth?: boolean;
    dropdownClassName?: string;
    dropdownStyle?: Record<string, any>;
    maxHeight?: string | number;
    prefix?: any;
    suffix?: any;
    insetLabel?: any;
    insetLabelId?: string;
    onChange?: (value: AutoCompleteValue) => void;
    onSearch?: (inputValue: AutoCompleteValue) => void;
    onSelect?: (option: AutoCompleteOptionItem | AutoCompleteValue) => void;
    onClear?: () => void;
    onFocus?: (event: FocusEvent) => void;
    onBlur?: (event: FocusEvent) => void;
    onDropdownVisibleChange?: (visible: boolean) => void;
    onKeyDown?: (event: KeyboardEvent) => void;
    'aria-label'?: string;
    'aria-labelledby'?: string;
    'aria-invalid'?: MaybeTracked<string | boolean | undefined>;
    'aria-errormessage'?: MaybeTracked<string | undefined>;
    'aria-describedby'?: MaybeTracked<string | undefined>;
    'aria-required'?: boolean;
    style?: Record<string, any>;
    class?: string;
}

/**
 * AutoComplete：自由文本输入 + 候选建议。与 Select 的本质区别（对齐 Semi
 * 源码注释）：Select 是选择器，点击展开会清空/不依赖输入；AutoComplete 是
 * 增强型 Input，允许用户输入任意文本，候选项只是"建议"，不强制从中选择。
 *
 * 不做候选项过滤——`data` 展示什么完全由外部决定，消费方在 `onSearch`
 * 回调里算好新的候选数组传回 `data` prop（对齐 Semi 源码：AutoComplete
 * 本身没有过滤/匹配算法，这是刻意的设计留白）。
 *
 * 架构：直接组合现有 `Input` 组件作为触发器（不重新实现输入框），浮层开关
 * 复用 Cascader 已验证的 Popover(trigger="custom") + document mousedown
 * 双 contains 判断模式。键盘导航（上下键移动焦点、循环回绕、跳过 disabled
 * 项、Enter 选中、Esc 关闭）完整对齐 Semi——这是本次调研发现 Semi 少数
 * 键盘支持较完整的组件，值得对齐而非简化。
 */
export function AutoComplete({
    data: dataProp = [],
    value: valueProp,
    defaultValue,
    disabled: disabledProp,
    placeholder,
    size: sizeProp,
    validateStatus: validateStatusProp = 'default',
    borderless = false,
    showClear = false,
    clearIcon,
    position = 'bottomLeft',
    defaultActiveFirstOption = false,
    loading: loadingProp = false,
    emptyContent,
    renderItem,
    renderSelectedItem,
    triggerRender,
    id,
    autoFocus = false,
    onSelectWithObject = false,
    getPopupContainer,
    zIndex = 1030,
    stopPropagation = false,
    autoAdjustOverflow = true,
    dropdownMatchSelectWidth = true,
    dropdownClassName,
    dropdownStyle,
    maxHeight = 300,
    prefix,
    suffix,
    insetLabel,
    insetLabelId,
    onChange,
    onSearch,
    onSelect,
    onClear,
    onFocus: onFocusProp,
    onBlur: onBlurProp,
    onDropdownVisibleChange,
    onKeyDown,
    'aria-label': ariaLabel,
    'aria-labelledby': ariaLabelledby,
    'aria-invalid': ariaInvalid,
    'aria-errormessage': ariaErrormessage,
    'aria-describedby': ariaDescribedby,
    'aria-required': ariaRequired,
    style,
    class: className,
}: AutoCompleteProps) @{
    const data = track(() => resolveProp(dataProp));
    const value = track(() => resolveProp(valueProp));
    const { size, disabled, onFocus, onBlur } = useInputGroup(sizeProp, disabledProp, onFocusProp, onBlurProp);
    const validateStatus = track(() => resolveProp(validateStatusProp));
    const loading = track(() => !!resolveProp(loadingProp));
    const options = track<AutoCompleteOptionItem[]>(() => normalizeOptions(data.value));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const isControlled = valueProp !== undefined;
    const state = track<AutoCompleteState>({
        inputValue: isControlled ? (untrack(() => value.value) ?? '') : (defaultValue ?? ''),
        visible: false,
        focusIndex: -1,
    });
    const rootNode = track<HTMLElement | null>(null);
    const listNode = track<HTMLElement | null>(null);
    const triggerMinWidth = track<number | null>(null);

    const foundation = new AutoCompleteFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<AutoCompleteState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });

    // 受控 value 同步：外部传入新值时直接替换展示值（对齐 Semi handleValueChange
    // 的效果——受控下 inputValue 完全由外部决定）。同 Select/Cascader 已验证的
    // hasBeenControlled 处理，避免非受控写入后又变回 undefined 时残留陈旧值。
    const hasBeenControlled = track<boolean>(false);
    effect(() => {
        const next = value.value;
        if (next !== undefined) {
            hasBeenControlled.value = true;
            untrack(() => { state.value = { ...state.value, inputValue: next }; });
        } else if (untrack(() => hasBeenControlled.value)) {
            untrack(() => { state.value = { ...state.value, inputValue: '' }; });
        }
    });

    effect(() => {
        const nextOptions = options.value;
        untrack(() => foundation.handleDataChange(nextOptions, defaultActiveFirstOption, renderSelectedItem));
    });

    // 等候本轮 DOM 更新后只滚动本实例的列表，避免把整个页面一并滚动。
    effect(() => {
        const { visible, focusIndex } = state.value;
        const panel = listNode.value;
        if (!visible || focusIndex < 0 || focusIndex >= options.value.length || loading.value || !panel) return;
        const frame = requestAnimationFrame(() => {
            const list = panel.querySelector<HTMLElement>('.lotus-auto-complete-list');
            const option = list?.children.item(focusIndex) as HTMLElement | null;
            if (!list || !option) return;
            const listRect = list.getBoundingClientRect();
            const optionRect = option.getBoundingClientRect();
            const scaleY = list.offsetHeight > 0 ? listRect.height / list.offsetHeight : 1;
            if (scaleY <= 0) return;
            if (optionRect.top < listRect.top) list.scrollTop -= (listRect.top - optionRect.top) / scaleY;
            else if (optionRect.bottom > listRect.bottom) list.scrollTop += (optionRect.bottom - listRect.bottom) / scaleY;
        });
        return () => cancelAnimationFrame(frame);
    });

    function handleInputChange(nextValue: string) {
        const wasVisible = untrack(() => state.value).visible;
        foundation.handleSearch(nextValue, untrack(() => options.value), defaultActiveFirstOption, isControlled, renderSelectedItem);
        if (!wasVisible) onDropdownVisibleChange?.(true);
        onSearch?.(nextValue);
        onChange?.(nextValue);
    }

    function handleOptionSelect(option: AutoCompleteOptionItem, index: number) {
        if (option.disabled) return;
        const value = foundation.handleSelect(option, index, isControlled, renderSelectedItem);
        onSelect?.(onSelectWithObject ? option : option.value);
        onChange?.(value);
        onDropdownVisibleChange?.(false);
    }

    function handleInputFocus(event: FocusEvent) {
        onFocus?.(event);
    }

    function handleInputBlur(event: FocusEvent) {
        onBlur?.(event);
    }

    function handleInputClear() {
        if (onClear) onClear();
    }

    function handleTriggerClick() {
        if (disabled.value) return;
        const wasVisible = untrack(() => state.value).visible;
        if (wasVisible) return;
        foundation.openOnTriggerClick(untrack(() => options.value), defaultActiveFirstOption, renderSelectedItem);
        onDropdownVisibleChange?.(true);
    }

    function handleKeyDown(event: KeyboardEvent) {
        onKeyDown?.(event);
        if (disabled.value) return;
        if (event.key === 'ArrowDown') {
            event.preventDefault();
            const wasVisible = untrack(() => state.value).visible;
            foundation.handleArrowKey(untrack(() => options.value), 1, defaultActiveFirstOption, renderSelectedItem);
            if (!wasVisible) onDropdownVisibleChange?.(true);
            return;
        }
        if (event.key === 'ArrowUp') {
            event.preventDefault();
            const wasVisible = untrack(() => state.value).visible;
            foundation.handleArrowKey(untrack(() => options.value), -1, defaultActiveFirstOption, renderSelectedItem);
            if (!wasVisible) onDropdownVisibleChange?.(true);
            return;
        }
        if (event.key === 'Enter') {
            event.preventDefault();
            const current = untrack(() => state.value);
            if (!current.visible) {
                foundation.open(untrack(() => options.value), defaultActiveFirstOption, renderSelectedItem);
                onDropdownVisibleChange?.(true);
                return;
            }
            if (current.focusIndex >= 0) {
                const option = untrack(() => options.value)[current.focusIndex];
                if (option) handleOptionSelect(option, current.focusIndex);
            } else {
                foundation.close();
                onDropdownVisibleChange?.(false);
            }
            return;
        }
        if (event.key === 'Escape') {
            if (untrack(() => state.value).visible) {
                foundation.close();
                onDropdownVisibleChange?.(false);
            }
            return;
        }
        if (event.key === 'Tab') {
            if (untrack(() => state.value).visible) {
                foundation.close();
                onDropdownVisibleChange?.(false);
            }
        }
    }

    // 同 Cascader：document 级常驻 mousedown 监听，双 contains 判断处理 Portal 场景。
    effect(() => {
        const handleDocumentMouseDown = (event: MouseEvent) => {
            if (!untrack(() => state.value).visible) return;
            if (!(event.target instanceof Node)) return;
            const root = untrack(() => rootNode.value);
            if (root?.contains(event.target)) return;
            const list = untrack(() => listNode.value);
            if (list?.contains(event.target)) return;
            foundation.close();
            onDropdownVisibleChange?.(false);
        };
        document.addEventListener('mousedown', handleDocumentMouseDown);
        return () => document.removeEventListener('mousedown', handleDocumentMouseDown);
    });

    // dropdownMatchSelectWidth：面板打开时把触发器实测宽度写入 state，
    // 供面板容器设置 min-width（对齐 Semi getTriggerWidth/setOptionWrapperWidth）。
    effect(() => {
        if (!dropdownMatchSelectWidth) return;
        if (!state.value.visible) return;
        const root = untrack(() => rootNode.value);
        if (!root) return;
        untrack(() => { triggerMinWidth.value = root.getBoundingClientRect().width; });
    });

    effect(() => {
        if (!autoFocus) return;
        const root = untrack(() => rootNode.value);
        const inputEl = root?.querySelector('input') as HTMLInputElement | null;
        inputEl?.focus();
    });

    const displayValue = track<string>(() => String(state.value.inputValue ?? ''));

    const classes = track<string>(() =>
        ['lotus-auto-complete', disabled.value ? 'lotus-auto-complete-disabled' : '', className ?? ''].filter(Boolean).join(' '),
    );

    <>
        <div class={classes.value} style={style} id={id} ref={(node: HTMLElement) => { rootNode.value = node; }} onKeyDown={handleKeyDown}>
            <Popover
                trigger="custom"
                visible={track(() => state.value.visible && (loading.value || options.value.length > 0 || emptyContent !== undefined))}
                position={position}
                spacing={4}
                closeOnEsc={false}
                getPopupContainer={getPopupContainer}
                zIndex={zIndex}
                stopPropagation={stopPropagation}
                autoAdjustOverflow={autoAdjustOverflow}
                content={
                    <div
                        class={['lotus-auto-complete-panel', dropdownClassName ?? ''].filter(Boolean).join(' ')}
                        style={{
                            ...(dropdownMatchSelectWidth && triggerMinWidth.value !== null ? { minWidth: `${triggerMinWidth.value}px` } : {}),
                            maxHeight: typeof maxHeight === 'number' ? `${maxHeight}px` : maxHeight,
                            ...dropdownStyle,
                        }}
                        ref={(node: HTMLElement) => { listNode.value = node; }}
                    >
                        @if (loading.value) {
                            <div class="lotus-auto-complete-loading"><Spin size="small" /></div>
                        } @else {
                            @if (options.value.length === 0) {
                                @if (emptyContent !== undefined) {
                                    <div class="lotus-auto-complete-empty">{emptyContent}</div>
                                }
                            } @else {
                                <ul
                                    class="lotus-auto-complete-list"
                                    role="listbox"
                                    aria-label={ariaLabel ? `${ariaLabel} ${locale.value.AutoComplete.optionListLabel}` : locale.value.AutoComplete.optionListLabel}
                                    tabIndex={0}
                                    onKeyDown={(event: KeyboardEvent) => { event.stopPropagation(); handleKeyDown(event); }}
                                >
                                    @for (const option of options.value; index i; key option.value) {
                                        <li
                                            role="option"
                                            aria-selected={i === state.value.focusIndex}
                                            aria-disabled={option.disabled}
                                            class={[
                                                'lotus-auto-complete-option',
                                                i === state.value.focusIndex ? 'lotus-auto-complete-option-focused' : '',
                                                option.disabled ? 'lotus-auto-complete-option-disabled' : '',
                                                getOptionConfig(option).class ?? '',
                                            ].filter(Boolean).join(' ')}
                                            style={getOptionConfig(option).style}
                                            onClick={() => handleOptionSelect(option, i)}
                                            onMouseEnter={() => { if (!option.disabled) untrack(() => { state.value = { ...state.value, focusIndex: i }; }); }}
                                        >
                                            {renderItem ? renderItem(option) : option.label}
                                        </li>
                                    }
                                </ul>
                            }
                        }
                    </div>
                }
            >
                @if (triggerRender) {
                    <div onClick={handleTriggerClick} tabIndex={-1}>
                        <span style="display:contents">{triggerRender({ inputValue: state.value.inputValue, value: options.value.filter((o) => String(o.value) === String(state.value.inputValue)), open: state.value.visible })}</span>
                    </div>
                } @else {
                    <div onClick={handleTriggerClick}>
                        <Input
                            value={displayValue}
                            disabled={disabled}
                            size={size}
                            validateStatus={validateStatus}
                            borderless={borderless}
                            showClear={showClear}
                            clearIcon={clearIcon}
                            placeholder={placeholder}
                            prefix={prefix ?? insetLabel}
                            suffix={suffix}
                            aria-label={ariaLabel}
                            aria-labelledby={ariaLabelledby}
                            aria-invalid={ariaInvalid}
                            aria-errormessage={ariaErrormessage}
                            aria-describedby={ariaDescribedby}
                            aria-required={ariaRequired}
                            onChange={handleInputChange}
                            onFocus={handleInputFocus}
                            onBlur={handleInputBlur}
                            onClear={handleInputClear}
                        />
                    </div>
                }
            </Popover>
        </div>

        <style>
            .lotus-auto-complete {
                display: inline-block;
                width: 100%;
            }

            .lotus-auto-complete-panel {
                min-width: 160px;
            }

            .lotus-auto-complete-list {
                list-style: none;
                margin: 0;
                padding: 4px;
                max-height: inherit;
                overflow-y: auto;
            }

            .lotus-auto-complete-option {
                padding: 6px 8px;
                border-radius: var(--lotus-border-radius-small);
                cursor: pointer;
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-0);
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
            }

            .lotus-auto-complete-option:hover,
            .lotus-auto-complete-option-focused {
                background: var(--lotus-color-fill-0);
            }

            .lotus-auto-complete-option-disabled {
                color: var(--lotus-color-disabled-text);
                cursor: not-allowed;
            }

            .lotus-auto-complete-option-disabled:hover {
                background: transparent;
            }

            .lotus-auto-complete-empty {
                padding: var(--lotus-spacing-base);
                text-align: center;
                color: var(--lotus-color-text-2);
            }

            .lotus-auto-complete-loading {
                display: flex;
                align-items: center;
                justify-content: center;
                padding: var(--lotus-spacing-base);
            }
        </style>
    </>
}
