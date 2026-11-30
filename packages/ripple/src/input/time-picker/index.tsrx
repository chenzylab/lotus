import { useInputGroup } from '../input-group/input-group-context.js';
import { track, untrack, effect } from 'ripple';
import {
    TimePickerFoundation,
    type TimePickerState,
    type TimePickerPair,
    buildHourOptions,
    buildMinuteOptions,
    buildSecondOptions,
    applyHideDisabled,
    parseFormatSpec,
    formatTime,
    to12Hour,
    meridiemOf,
    type TimeOption,
} from '@lotus/foundation/input/time-picker';
import type { FloatingPosition } from '@lotus/foundation/base/floating-position';
import { isValidTimeZone, utcToZonedTime, zonedTimeToUtc } from '@lotus/foundation/base/timezone';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { ConfigContext } from '../../other/config-provider/config-context.js';
import { Popover } from '../../show/popover/index.tsrx';
import { Input, type InputSize, type InputValidateStatus } from '../input/index.tsrx';
import { ScrollList } from '../../show/scroll-list/index.tsrx';
import { ScrollItem, type ScrollItemProps, type ScrollListItemData } from '../../show/scroll-list/item.tsrx';
import { IconClock } from '@lotus/icons';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type TimePickerType = 'time' | 'timeRange';
export type TimePickerSize = InputSize;
export type TimePickerValidateStatus = InputValidateStatus;
export type TimePickerValue = Date | string | null;

export interface DisabledTimeRules {
    disabledHours?: () => number[];
    disabledMinutes?: (hour: number) => number[];
    disabledSeconds?: (hour: number, minute: number) => number[];
}

export interface TimePickerProps {
    type?: TimePickerType;
    value?: MaybeTracked<TimePickerValue | [TimePickerValue, TimePickerValue]>;
    defaultValue?: TimePickerValue | [TimePickerValue, TimePickerValue];
    format?: string;
    open?: MaybeTracked<boolean>;
    defaultOpen?: boolean;
    onOpenChange?: (open: boolean) => void;
    placeholder?: string;
    size?: MaybeTracked<TimePickerSize>;
    validateStatus?: MaybeTracked<TimePickerValidateStatus>;
    disabled?: MaybeTracked<boolean>;
    borderless?: boolean;
    showClear?: boolean;
    position?: FloatingPosition;
    hourStep?: number;
    minuteStep?: number;
    secondStep?: number;
    use12Hours?: boolean;
    disabledHours?: () => number[];
    disabledMinutes?: (hour: number) => number[];
    disabledSeconds?: (hour: number, minute: number) => number[];
    /** 按已选值返回禁用规则，覆盖顶层 disabledHours/Minutes/Seconds（仅 timeRange 生效，对齐 Semi）。 */
    disabledTime?: (dates: Date[], panelType?: 'left' | 'right') => DisabledTimeRules | undefined;
    hideDisabledOptions?: boolean;
    rangeSeparator?: string;
    /** onChange 回调参数顺序交换为 (dateString, value)（对齐 Semi
     * onChangeWithDateFirst；lotus 默认 (value, dateString)，核对
     * semi-foundation `_notifyChange` 确认过 Semi 自己默认值 true 的实际
     * 顺序反而是 (value, dateString)——命名与实际参数顺序相反，是 Semi
     * 历史遗留的命名坑，同 DatePicker 已核实的结论。lotus 保留自己更直觉
     * 的默认顺序，仅提供这个开关兼容需要 (dateString, value) 顺序的场景）。 */
    onChangeWithDateFirst?: boolean;
    onChange?: (value: Date | null | [Date | null, Date | null] | string | string[], dateString: string | string[]) => void;
    onClear?: () => void;
    /** 完全自定义触发器渲染，替换默认 Input（对齐 Semi triggerRender）；
     * 不传时用内置 Input 触发器。 */
    triggerRender?: (props: { value: string; placeholder: string; open: boolean; disabled: boolean }) => any;
    /** 浮层挂载的目标容器，不传则挂载在 Popover 默认位置（对齐 Semi getPopupContainer）。 */
    getPopupContainer?: () => HTMLElement | null;
    /** 浮层层级（对齐 Semi zIndex）。 */
    zIndex?: number;
    /** 浮层与触发器的间距微调（对齐 Semi dropdownMargin，透传给 Popover spacing）。 */
    dropdownMargin?: number;
    /** 浮层内容点击是否阻止事件冒泡到 document（对齐 Semi stopPropagation，默认 true）。 */
    stopPropagation?: boolean;
    /** 挂载时是否自动聚焦并全选输入框内容（对齐 Semi focusOnOpen）。 */
    focusOnOpen?: boolean;
    /** 浮层展开/收起是否带 fade+scale 过渡动画（对齐 Semi motion，默认开启）。 */
    motion?: boolean;
    /** 聚焦时是否阻止浏览器自动滚动到视口，透传给原生 focus() 同名选项
     * （对齐 Semi preventScroll，配合 focusOnOpen 使用）。 */
    preventScroll?: boolean;
    onFocus?: (event: FocusEvent) => void;
    onBlur?: (event: FocusEvent) => void;
    /** 自定义清除按钮图标（对齐 Semi clearIcon）。 */
    clearIcon?: any;
    /** 输入框是否只读，阻止软键盘弹出等移动端场景（对齐 Semi inputReadOnly）。 */
    inputReadOnly?: boolean;
    /** 内嵌标签文案，渲染在输入框内部（对齐 Semi insetLabel，桥接到 Input 的 prefix）。 */
    insetLabel?: any;
    /** insetLabel 关联的 id，用于 aria-labelledby（对齐 Semi insetLabelId）。 */
    insetLabelId?: string;
    /** 输入框自定义样式（对齐 Semi inputStyle），透传给内部 Input。 */
    inputStyle?: Record<string, any>;
    /** 原样透传给每一列（时/分/秒/AM-PM）ScrollItem 的 props（对齐 Semi scrollItemProps）。 */
    scrollItemProps?: Partial<ScrollItemProps<number | 'AM' | 'PM'>>;
    /** 面板顶部自定义内容（对齐 Semi panelHeader）。timeRange 下传数组分别指定左右两侧，
     * 不传则该面板不展示；传单个值时两侧面板共用同一内容。 */
    panelHeader?: any | [any, any];
    /** 面板底部自定义内容（对齐 Semi panelFooter），传值规则同 panelHeader。 */
    panelFooter?: any | [any, any];
    /** 浮层内容自定义类名（对齐 Semi popupClassName）。 */
    popupClassName?: string;
    /** 浮层内容自定义样式（对齐 Semi popupStyle）。 */
    popupStyle?: Record<string, any>;
    /** 时区（IANA 名/`GMT±HH:00`/数值小时偏移），未传时读取 ConfigProvider 的全局默认值。
     * 语义对齐 Semi：组件内部始终按“本机墙钟时间”保存 state，value 传入与 onChange 传出
     * 这两个边界把 timeZone 时刻与本机时刻做互转（不是整体切换显示时区）。 */
    timeZone?: string | number;
    'aria-label'?: string;
    style?: Record<string, any>;
    class?: string;
}

function toDateValue(input: TimePickerValue): Date | null {
    if (input == null) return null;
    if (input instanceof Date) return input;
    const m = /^(\d{1,2}):(\d{1,2})(?::(\d{1,2}))?$/.exec(input.trim());
    if (!m) return null;
    const d = new Date();
    d.setHours(Number(m[1]), Number(m[2]), m[3] ? Number(m[3]) : 0, 0);
    return d;
}

function toPair(input: TimePickerProps['value'], timeZone?: string | number): TimePickerPair {
    const pair: TimePickerPair = Array.isArray(input)
        ? [toDateValue(input[0] ?? null), toDateValue(input[1] ?? null)]
        : [toDateValue((input ?? null) as TimePickerValue), null];
    if (!isValidTimeZone(timeZone)) return pair;
    return [pair[0] ? utcToZonedTime(pair[0], timeZone) : null, pair[1] ? utcToZonedTime(pair[1], timeZone) : null];
}

function pad2(n: number): string {
    return n < 10 ? `0${n}` : `${n}`;
}

export interface ColumnsProps {
    date: MaybeTracked<Date | null>;
    format: string;
    use12Hours: boolean;
    hourStep: number;
    minuteStep: number;
    secondStep: number;
    hideDisabledOptions: boolean;
    disabledHours?: () => number[];
    disabledMinutes?: (hour: number) => number[];
    disabledSeconds?: (hour: number, minute: number) => number[];
    hourLabel: string;
    minuteLabel: string;
    secondLabel: string;
    hourUnit: string;
    minuteUnit: string;
    secondUnit: string;
    amText: string;
    pmText: string;
    triggerLabel: string;
    onSelect: (h: number, m: number, s: number) => void;
    scrollItemProps?: Partial<ScrollItemProps<number | 'AM' | 'PM'>>;
    /** 面板顶部/底部自定义内容，透传给内部 ScrollList 的 header/footer
     * （对齐 Semi panelHeader/panelFooter，渲染在滚动列表内部而非整个浮层外层）。 */
    panelHeader?: any;
    panelFooter?: any;
    class?: string;
}

/** 单侧时间列面板：ampm?/hour/minute/second，对齐参考实现 Combobox（照搬 Semi ComboxFoundation）。 */
export function TimeColumns({
    date,
    format,
    use12Hours,
    hourStep,
    minuteStep,
    secondStep,
    hideDisabledOptions,
    disabledHours,
    disabledMinutes,
    disabledSeconds,
    hourLabel,
    minuteLabel,
    secondLabel,
    hourUnit,
    minuteUnit,
    secondUnit,
    amText,
    pmText,
    triggerLabel,
    onSelect,
    scrollItemProps,
    panelHeader,
    panelFooter,
    class: className,
}: ColumnsProps) @{
    const spec = track(() => parseFormatSpec(format));
    const current = track<Date>(() => {
        const d = resolveProp(date);
        if (d) return d;
        const now = new Date();
        return new Date(now.getFullYear(), now.getMonth(), now.getDate());
    });
    const isAM = track<boolean>(() => meridiemOf(current.value.getHours()) === 'am');

    const hourOptions = track<TimeOption[]>(() =>
        applyHideDisabled(buildHourOptions(hourStep, use12Hours, isAM.value ? 'am' : 'pm', disabledHours), hideDisabledOptions),
    );
    const minuteOptions = track<TimeOption[]>(() =>
        applyHideDisabled(buildMinuteOptions(minuteStep, current.value.getHours(), disabledMinutes), hideDisabledOptions),
    );
    const secondOptions = track<TimeOption[]>(() =>
        applyHideDisabled(buildSecondOptions(secondStep, current.value.getHours(), current.value.getMinutes(), disabledSeconds), hideDisabledOptions),
    );

    const hourDisplay = track<number>(() => (use12Hours ? to12Hour(current.value.getHours()) : current.value.getHours()));

    const hourList = track<ScrollListItemData<number>[]>(() =>
        hourOptions.value.map((o) => ({ value: o.value, text: `${pad2(o.value)}${hourUnit}`, disabled: o.disabled })),
    );
    const minuteList = track<ScrollListItemData<number>[]>(() =>
        minuteOptions.value.map((o) => ({ value: o.value, text: `${pad2(o.value)}${minuteUnit}`, disabled: o.disabled })),
    );
    const secondList = track<ScrollListItemData<number>[]>(() =>
        secondOptions.value.map((o) => ({ value: o.value, text: `${pad2(o.value)}${secondUnit}`, disabled: o.disabled })),
    );
    const ampmList = track<ScrollListItemData<'AM' | 'PM'>[]>(() => [
        { value: 'AM' as const, text: amText },
        { value: 'PM' as const, text: pmText },
    ]);

    function commit(h: number, m: number, s: number) {
        onSelect(h, m, s);
    }

    function handleHourSelect(item: ScrollListItemData<number> & { index: number }) {
        let h = item.value;
        if (use12Hours) h = untrack(() => isAM.value) ? h % 12 : (h % 12) + 12;
        untrack(() => commit(h, current.value.getMinutes(), current.value.getSeconds()));
    }
    function handleMinuteSelect(item: ScrollListItemData<number> & { index: number }) {
        untrack(() => commit(current.value.getHours(), item.value, current.value.getSeconds()));
    }
    function handleSecondSelect(item: ScrollListItemData<number> & { index: number }) {
        untrack(() => commit(current.value.getHours(), current.value.getMinutes(), item.value));
    }
    function handleAmPmSelect(item: ScrollListItemData<'AM' | 'PM'> & { index: number }) {
        let h = untrack(() => current.value.getHours());
        if (item.value === 'PM' && h < 12) h += 12;
        if (item.value === 'AM' && h >= 12) h -= 12;
        untrack(() => commit(h, current.value.getMinutes(), current.value.getSeconds()));
    }

    <ScrollList class={className} bodyHeight={224} header={panelHeader} footer={panelFooter}>
        @if (use12Hours) {
            <ScrollItem
                mode="normal"
                list={ampmList}
                selectedIndex={track(() => isAM.value ? 0 : 1)}
                onSelect={handleAmPmSelect}
                aria-label={triggerLabel}
                {...(scrollItemProps ?? {})}
            />
        }
        @if (spec.value.showHour) {
            <ScrollItem
                mode="normal"
                list={hourList}
                selectedIndex={track(() => hourOptions.value.findIndex((o) => o.value === hourDisplay.value))}
                onSelect={handleHourSelect}
                aria-label={hourLabel}
                {...(scrollItemProps ?? {})}
            />
        }
        @if (spec.value.showMinute) {
            <ScrollItem
                mode="normal"
                list={minuteList}
                selectedIndex={track(() => minuteOptions.value.findIndex((o) => o.value === current.value.getMinutes()))}
                onSelect={handleMinuteSelect}
                aria-label={minuteLabel}
                {...(scrollItemProps ?? {})}
            />
        }
        @if (spec.value.showSecond) {
            <ScrollItem
                mode="normal"
                list={secondList}
                selectedIndex={track(() => secondOptions.value.findIndex((o) => o.value === current.value.getSeconds()))}
                onSelect={handleSecondSelect}
                aria-label={secondLabel}
                {...(scrollItemProps ?? {})}
            />
        }
    </ScrollList>
}

/**
 * TimePicker：触发器复用 Input（可键入时间串，Enter/失焦解析提交），面板复用
 * ScrollList/ScrollItem 滚动列。单选 type='time'；type='timeRange' 左右双列并排选起止，
 * 触发器仍是单个输入框（一段串按 rangeSeparator 分两端，对齐参考实现设计）。
 * 浮层开关复用 Cascader/AutoComplete 已验证的 Popover(trigger="custom") 模式；触发器本身
 * 可编辑，采用"仅关闭态点击才打开"语义（对齐 AutoComplete 踩坑 #76，不能无条件 toggle）。
 */
export function TimePicker({
    type = 'time',
    value: valueProp,
    defaultValue,
    format,
    open: openProp,
    defaultOpen = false,
    onOpenChange,
    placeholder,
    size: sizeProp,
    validateStatus = 'default',
    disabled: disabledProp,
    borderless = false,
    showClear = true,
    position = 'bottomLeft',
    hourStep = 1,
    minuteStep = 1,
    secondStep = 1,
    use12Hours = false,
    disabledHours,
    disabledMinutes,
    disabledSeconds,
    disabledTime,
    hideDisabledOptions = false,
    rangeSeparator = ' ~ ',
    onChangeWithDateFirst = false,
    onChange,
    onClear,
    triggerRender,
    getPopupContainer,
    zIndex,
    dropdownMargin,
    stopPropagation = true,
    focusOnOpen = false,
    motion = true,
    preventScroll,
    onFocus: onFocusProp,
    onBlur: onBlurProp,
    clearIcon,
    inputReadOnly = false,
    insetLabel,
    insetLabelId,
    inputStyle,
    scrollItemProps,
    panelHeader,
    panelFooter,
    popupClassName,
    popupStyle,
    timeZone,
    'aria-label': ariaLabel,
    style,
    class: className,
}: TimePickerProps) @{
    const value = track(() => resolveProp(valueProp));
    const open = track(() => resolveProp(openProp));
    const { size, disabled, onFocus, onBlur } = useInputGroup(sizeProp, disabledProp, onFocusProp, onBlurProp);
    function panelHeaderAt(index: 0 | 1): any {
        return Array.isArray(panelHeader) ? panelHeader[index] : panelHeader;
    }
    function panelFooterAt(index: 0 | 1): any {
        return Array.isArray(panelFooter) ? panelFooter[index] : panelFooter;
    }
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    const configTracked = ConfigContext.get();
    const effTimeZone = track(() => timeZone ?? configTracked?.value.timeZone);

    const isRange = type === 'timeRange';
    const isControlled = valueProp !== undefined;
    const isOpenControlled = openProp !== undefined;

    const effFormat = track<string>(() => format ?? (use12Hours ? 'a h:mm:ss' : 'HH:mm:ss'));

    const state = track<TimePickerState>({
        pair: isControlled ? toPair(value.value, untrack(() => effTimeZone.value)) : toPair(defaultValue, untrack(() => effTimeZone.value)),
        visible: isOpenControlled ? !!open.value : defaultOpen,
        inputDraft: null,
        invalid: false,
    });

    const foundation = new TimePickerFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<TimePickerState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });

    const hasBeenControlled = track<boolean>(false);
    effect(() => {
        const next = value.value;
        const tz = effTimeZone.value;
        if (next !== undefined) {
            hasBeenControlled.value = true;
            untrack(() => { state.value = { ...state.value, pair: toPair(next, tz) }; });
        } else if (untrack(() => hasBeenControlled.value)) {
            untrack(() => { state.value = { ...state.value, pair: [null, null] }; });
        }
    });

    effect(() => {
        const next = open.value;
        if (next !== undefined) {
            untrack(() => { state.value = { ...state.value, visible: next }; });
        }
    });

    const rootNode = track<HTMLElement | null>(null);
    const panelNode = track<HTMLElement | null>(null);
    let inputApi: { focus: (options?: { preventScroll?: boolean }) => void; blur: () => void } | null = null;

    // focusOnOpen 对齐 Semi TimeInput.componentDidMount：挂载后立即聚焦输入框
    // （不是"打开面板"，Semi 文档措辞有误导性，实际代码是 focus()+select()，
    // 调研已核实）。lotus Input 的 getInputApi 未暴露 select() 方法，只做
    // 聚焦这一半——诚实的设计取舍，全选内容不是这个 prop 的核心价值。
    effect(() => {
        if (!focusOnOpen || disabled.value) return;
        untrack(() => {
            inputApi?.focus(preventScroll !== undefined ? { preventScroll } : undefined);
        });
    });

    function notify(pair: TimePickerPair) {
        if (!onChange) return;
        const outPair: TimePickerPair = isValidTimeZone(untrack(() => effTimeZone.value))
            ? [pair[0] ? zonedTimeToUtc(pair[0], untrack(() => effTimeZone.value) as string | number) : null, pair[1] ? zonedTimeToUtc(pair[1], untrack(() => effTimeZone.value) as string | number) : null]
            : pair;
        const outValue = isRange ? outPair : outPair[0];
        const fmt = (d: Date | null) => (d ? formatTime({ hour: d.getHours(), minute: d.getMinutes(), second: d.getSeconds() }, untrack(() => effFormat.value)) : null);
        const strs = [fmt(outPair[0]), fmt(outPair[1])].filter((s): s is string => s !== null);
        const dateString = isRange ? strs : (strs[0] ?? '');
        // onChangeWithDateFirst：回调参数顺序交换为 (dateString, value)（对齐
        // Semi TimePickerFoundation._notifyChange 的分支——命名与实际参数顺序
        // 相反的历史遗留坑，同 DatePicker 已核实的结论）。lotus 保留自己更
        // 直觉的默认顺序 (value, dateString)，仅提供开关兼容 Semi 场景。
        if (onChangeWithDateFirst) onChange(dateString, outValue as any);
        else onChange(outValue, dateString);
    }

    function handleTriggerClick() {
        if (disabled.value) return;
        if (untrack(() => state.value).visible) return;
        foundation.open();
        onOpenChange?.(true);
    }

    function closePanel() {
        if (!untrack(() => state.value).visible) return;
        foundation.close();
        onOpenChange?.(false);
    }

    function handleInputChange(v: string) {
        foundation.onInputChange(v);
    }

    function commitDraftIfAny() {
        const draft = untrack(() => state.value).inputDraft;
        if (draft === null) return;
        const { pair } = foundation.commitDraft(draft, isRange, rangeSeparator, isControlled);
        if (pair) notify(pair);
    }

    function handleInputBlur(event: FocusEvent) {
        commitDraftIfAny();
        onBlur?.(event);
    }

    function handleInputFocus(event: FocusEvent) {
        onFocus?.(event);
    }

    function handleClear() {
        const next = foundation.clear(isControlled);
        notify(next);
        if (onClear) onClear();
    }

    function handleKeyDown(event: KeyboardEvent) {
        if (disabled.value) return;
        if (event.key === 'Enter') {
            commitDraftIfAny();
            if (!untrack(() => state.value).visible) {
                foundation.open();
                onOpenChange?.(true);
            }
            return;
        }
        if (event.key === 'ArrowDown') {
            if (!untrack(() => state.value).visible) {
                event.preventDefault();
                foundation.open();
                onOpenChange?.(true);
            }
            return;
        }
        if (event.key === 'Escape') {
            closePanel();
        }
    }

    function handleColumnSelect(panelIndex: 0 | 1, h: number, m: number, s: number) {
        const next = foundation.commitColumn(panelIndex, h, m, s, isControlled);
        notify(next);
    }

    effect(() => {
        const handleDocumentMouseDown = (event: MouseEvent) => {
            if (!untrack(() => state.value).visible) return;
            if (!(event.target instanceof Node)) return;
            const root = untrack(() => rootNode.value);
            if (root?.contains(event.target)) return;
            const panel = untrack(() => panelNode.value);
            if (panel?.contains(event.target)) return;
            closePanel();
        };
        document.addEventListener('mousedown', handleDocumentMouseDown);
        return () => document.removeEventListener('mousedown', handleDocumentMouseDown);
    });

    const displayValue = track<string>(() => {
        const draft = state.value.inputDraft;
        if (draft !== null) return draft;
        const [s, e] = state.value.pair;
        if (!isRange) return s ? formatTime({ hour: s.getHours(), minute: s.getMinutes(), second: s.getSeconds() }, effFormat.value) : '';
        const fmt = (d: Date | null) => (d ? formatTime({ hour: d.getHours(), minute: d.getMinutes(), second: d.getSeconds() }, effFormat.value) : '');
        if (!s && !e) return '';
        return `${fmt(s)}${rangeSeparator}${fmt(e)}`;
    });

    const effPlaceholder = track<string>(() =>
        placeholder ?? (isRange ? locale.value.TimePicker.placeholderRange : locale.value.TimePicker.placeholder),
    );

    const disabledRulesLeft = track<DisabledTimeRules | undefined>(() => {
        if (!isRange || !disabledTime) return undefined;
        const dates = state.value.pair.filter((d): d is Date => d != null);
        return disabledTime(dates, 'left');
    });
    const disabledRulesRight = track<DisabledTimeRules | undefined>(() => {
        if (!isRange || !disabledTime) return undefined;
        const dates = state.value.pair.filter((d): d is Date => d != null);
        return disabledTime(dates, 'right');
    });

    const classes = track<string>(() =>
        ['lotus-time-picker', disabled.value ? 'lotus-time-picker-disabled' : '', isRange ? 'lotus-time-picker-range' : '', className ?? ''].filter(Boolean).join(' '),
    );

    const isVisible = track<boolean>(() => state.value.visible);

    <>
        <div class={classes.value} style={style} ref={(node: HTMLElement) => { rootNode.value = node; }} onKeyDown={handleKeyDown}>
            <Popover
                trigger="custom"
                visible={isVisible}
                position={position}
                spacing={dropdownMargin ?? 4}
                closeOnEsc={false}
                getPopupContainer={getPopupContainer}
                zIndex={zIndex}
                stopPropagation={stopPropagation}
                motion={motion}
                content={
                    <div
                        class={['lotus-time-picker-panel', popupClassName ?? ''].filter(Boolean).join(' ')}
                        style={popupStyle}
                        ref={(node: HTMLElement) => { panelNode.value = node; }}
                    >
                        @if (isRange) {
                            <div class="lotus-time-picker-lists">
                                <TimeColumns
                                    date={track(() => state.value.pair[0])}
                                    format={effFormat.value}
                                    use12Hours={use12Hours}
                                    hourStep={hourStep}
                                    minuteStep={minuteStep}
                                    secondStep={secondStep}
                                    hideDisabledOptions={hideDisabledOptions}
                                    disabledHours={() => (disabledRulesLeft.value?.disabledHours ?? disabledHours)?.() ?? []}
                                    disabledMinutes={(h: number) => (disabledRulesLeft.value?.disabledMinutes ?? disabledMinutes)?.(h) ?? []}
                                    disabledSeconds={(h: number, m: number) => (disabledRulesLeft.value?.disabledSeconds ?? disabledSeconds)?.(h, m) ?? []}
                                    hourLabel={locale.value.TimePicker.hourLabel}
                                    minuteLabel={locale.value.TimePicker.minuteLabel}
                                    secondLabel={locale.value.TimePicker.secondLabel}
                                    hourUnit={locale.value.TimePicker.hour}
                                    minuteUnit={locale.value.TimePicker.minute}
                                    secondUnit={locale.value.TimePicker.second}
                                    amText={locale.value.TimePicker.AM}
                                    pmText={locale.value.TimePicker.PM}
                                    triggerLabel={locale.value.TimePicker.begin}
                                    onSelect={(h, m, s) => handleColumnSelect(0, h, m, s)}
                                    scrollItemProps={scrollItemProps}
                                    panelHeader={panelHeaderAt(0)}
                                    panelFooter={panelFooterAt(0)}
                                    class="lotus-time-picker-list-left"
                                />
                                <TimeColumns
                                    date={track(() => state.value.pair[1])}
                                    format={effFormat.value}
                                    use12Hours={use12Hours}
                                    hourStep={hourStep}
                                    minuteStep={minuteStep}
                                    secondStep={secondStep}
                                    hideDisabledOptions={hideDisabledOptions}
                                    disabledHours={() => (disabledRulesRight.value?.disabledHours ?? disabledHours)?.() ?? []}
                                    disabledMinutes={(h: number) => (disabledRulesRight.value?.disabledMinutes ?? disabledMinutes)?.(h) ?? []}
                                    disabledSeconds={(h: number, m: number) => (disabledRulesRight.value?.disabledSeconds ?? disabledSeconds)?.(h, m) ?? []}
                                    hourLabel={locale.value.TimePicker.hourLabel}
                                    minuteLabel={locale.value.TimePicker.minuteLabel}
                                    secondLabel={locale.value.TimePicker.secondLabel}
                                    hourUnit={locale.value.TimePicker.hour}
                                    minuteUnit={locale.value.TimePicker.minute}
                                    secondUnit={locale.value.TimePicker.second}
                                    amText={locale.value.TimePicker.AM}
                                    pmText={locale.value.TimePicker.PM}
                                    triggerLabel={locale.value.TimePicker.end}
                                    onSelect={(h, m, s) => handleColumnSelect(1, h, m, s)}
                                    scrollItemProps={scrollItemProps}
                                    panelHeader={panelHeaderAt(1)}
                                    panelFooter={panelFooterAt(1)}
                                    class="lotus-time-picker-list-right"
                                />
                            </div>
                        } @else {
                            <TimeColumns
                                date={track(() => state.value.pair[0])}
                                format={effFormat.value}
                                use12Hours={use12Hours}
                                hourStep={hourStep}
                                minuteStep={minuteStep}
                                secondStep={secondStep}
                                hideDisabledOptions={hideDisabledOptions}
                                disabledHours={disabledHours}
                                disabledMinutes={disabledMinutes}
                                disabledSeconds={disabledSeconds}
                                hourLabel={locale.value.TimePicker.hourLabel}
                                minuteLabel={locale.value.TimePicker.minuteLabel}
                                secondLabel={locale.value.TimePicker.secondLabel}
                                hourUnit={locale.value.TimePicker.hour}
                                minuteUnit={locale.value.TimePicker.minute}
                                secondUnit={locale.value.TimePicker.second}
                                amText={locale.value.TimePicker.AM}
                                pmText={locale.value.TimePicker.PM}
                                triggerLabel={locale.value.TimePicker.hourLabel}
                                onSelect={(h, m, s) => handleColumnSelect(0, h, m, s)}
                                scrollItemProps={scrollItemProps}
                                panelHeader={panelHeaderAt(0)}
                                panelFooter={panelFooterAt(0)}
                            />
                        }
                    </div>
                }
            >
                <div onClick={handleTriggerClick}>
                    {triggerRender ? triggerRender({ value: displayValue.value, placeholder: effPlaceholder.value, open: state.value.visible, disabled: disabled.value }) : (
                        <Input
                            value={displayValue}
                            disabled={disabled}
                            readOnly={inputReadOnly}
                            size={size}
                            validateStatus={track(() => state.value.invalid ? 'error' : resolveProp(validateStatus))}
                            borderless={borderless}
                            showClear={showClear}
                            clearIcon={clearIcon}
                            prefix={insetLabel ? <span id={insetLabelId}>{insetLabel}</span> : undefined}
                            placeholder={effPlaceholder.value}
                            suffix={<IconClock />}
                            style={inputStyle}
                            aria-label={ariaLabel}
                            onChange={handleInputChange}
                            onFocus={handleInputFocus}
                            onBlur={handleInputBlur}
                            onClear={handleClear}
                            getInputApi={(api) => { inputApi = api; }}
                        />
                    )}
                </div>
            </Popover>
        </div>

        <style>
            .lotus-time-picker {
                display: inline-block;
                width: 100%;
            }

            .lotus-time-picker-panel {
                min-width: 120px;
            }

            .lotus-time-picker-lists {
                display: flex;
            }

            .lotus-time-picker-list-left {
                border-inline-end: 1px solid var(--lotus-color-border);
            }
        </style>
    </>
}
