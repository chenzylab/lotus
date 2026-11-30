import { useInputGroup } from '../input-group/input-group-context.js';
import { track, untrack, effect, type Tracked } from 'ripple';
import {
    DatePickerFoundation,
    getMonthTable,
    getDayOfWeek,
    getDayStatus,
    getTodayText,
    isValidDate,
    isRangeType,
    isDateTimeType,
    isYearOrMonthType,
    emptyInsetInputValue,
    getFullDateOffset,
    type DatePickerState,
    type DatePickerFoundationOptions,
    type PickerType,
    type PanelType,
    type RangeValue,
    type PresetType,
    type BaseValueType,
    type WeekStartNumber,
    type MonthDayInfo,
} from '@lotus/foundation/input/date-picker';
import type { FloatingPosition } from '@lotus/foundation/base/floating-position';
import { isValidTimeZone, utcToZonedTime, zonedTimeToUtc } from '@lotus/foundation/base/timezone';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { ConfigContext } from '../../other/config-provider/config-context.js';
import { Popover } from '../../show/popover/index.tsrx';
import { Input, type InputSize, type InputValidateStatus } from '../input/index.tsrx';
import { Button } from '../../basic/button/index.tsrx';
import { IconButton } from '../../basic/icon-button/index.tsrx';
import { ScrollList } from '../../show/scroll-list/index.tsrx';
import { ScrollItem, type ScrollListItemData } from '../../show/scroll-list/item.tsrx';
import { TimeColumns } from '../time-picker/index.tsrx';
import { IconCalendar, IconChevronLeft, IconChevronRight, IconDoubleChevronLeft, IconDoubleChevronRight } from '@lotus/icons';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type DatePickerType = PickerType;
export type DatePickerSize = InputSize;
export type DatePickerValidateStatus = InputValidateStatus;
export type DatePickerValue = Date | Date[] | RangeValue | null;

export interface DisabledDateOptions {
    rangeStart: string;
    rangeEnd: string;
    rangeInputFocus: 'rangeStart' | 'rangeEnd' | false;
}

export interface DisabledTimeRulesDP {
    disabledHours?: () => number[];
    disabledMinutes?: (hour: number) => number[];
    disabledSeconds?: (hour: number, minute: number) => number[];
}

export interface DatePickerProps {
    type?: DatePickerType;
    value?: MaybeTracked<DatePickerValue>;
    defaultValue?: DatePickerValue;
    defaultPickerValue?: Date | Date[];
    format?: string;
    open?: MaybeTracked<boolean>;
    defaultOpen?: boolean;
    onOpenChange?: (open: boolean) => void;
    disabled?: MaybeTracked<boolean>;
    disabledDate?: (date: Date, options?: DisabledDateOptions) => boolean;
    disabledTime?: (date: Date | Date[] | null, panelType?: PanelType) => DisabledTimeRulesDP | undefined;
    placeholder?: string;
    size?: MaybeTracked<DatePickerSize>;
    validateStatus?: MaybeTracked<DatePickerValidateStatus>;
    borderless?: boolean;
    showClear?: boolean;
    position?: FloatingPosition;
    weekStartsOn?: WeekStartNumber;
    rangeSeparator?: string;
    multiple?: boolean;
    max?: number;
    syncSwitchMonth?: boolean;
    presets?: PresetType[];
    presetPosition?: 'left' | 'right' | 'top' | 'bottom';
    onPresetClick?: (item: PresetType) => void;
    needConfirm?: boolean;
    use12Hours?: boolean;
    hourStep?: number;
    minuteStep?: number;
    secondStep?: number;
    startYear?: number;
    endYear?: number;
    /** 面板内直接输入日期（分段 Input），而非只能点选（对齐 Semi insetInput）；
     * 开启后触发器本身禁用，焦点转移到面板内输入框。 */
    insetInput?: boolean;
    /** 紧凑面板样式（对齐 Semi density）。 */
    density?: 'default' | 'compact';
    /** 完全自定义触发器渲染，替换默认 Input（对齐 Semi triggerRender）；
     * 需自行处理点击展开等交互。 */
    triggerRender?: (props: { value: DatePickerValue; placeholder: any; open: boolean; disabled: boolean }) => any;
    /** 自定义单个日期格渲染内容（对齐 Semi renderDate），仅替换格内文案，不影响选中/禁用等状态样式。 */
    renderDate?: (dayNumber: number | string, fullDate: string) => any;
    /** 自定义单个日期格完整渲染（对齐 Semi renderFullDate），替换整个格子内容，
     * 优先级高于 renderDate。 */
    renderFullDate?: (dayNumber: number | string, fullDate: string, selectedDate: Date[]) => any;
    /** dateTime/dateTimeRange 下禁止切换到时间面板（对齐 Semi disabledTimePicker）。 */
    disabledTimePicker?: boolean;
    /** 时间列表隐藏禁用项而非置灰显示（对齐 Semi hideDisabledOptions）。 */
    hideDisabledOptions?: boolean;
    /** dateTime/dateTimeRange 时批量透传时间列配置，逐项覆盖同名的顶层
     * use12Hours/hourStep/minuteStep/secondStep/hideDisabledOptions/
     * disabledHours/disabledMinutes/disabledSeconds（对齐 Semi timePickerOpts，
     * 简化为 lotus 内部 TimeColumns 实际支持的字段子集）。 */
    timePickerOpts?: {
        use12Hours?: boolean;
        hourStep?: number;
        minuteStep?: number;
        secondStep?: number;
        hideDisabledOptions?: boolean;
        disabledHours?: () => number[];
        disabledMinutes?: (hour: number) => number[];
        disabledSeconds?: (hour: number, minute: number) => number[];
    };
    /** needConfirm 模式下点击取消按钮时触发（对齐 Semi onCancel）。 */
    onCancel?: () => void;
    /** needConfirm 模式下点击确认按钮时触发（对齐 Semi onConfirm）。 */
    onConfirm?: (value: DatePickerValue) => void;
    /** 面板最外层顶部固定区域（对齐 Semi topSlot）。 */
    topSlot?: any;
    /** 面板最外层底部固定区域（对齐 Semi bottomSlot）。 */
    bottomSlot?: any;
    /** 浮层挂载的目标容器，不传则挂载在 Popover 默认位置（对齐 Semi getPopupContainer）。 */
    getPopupContainer?: () => HTMLElement;
    /** 浮层层级（对齐 Semi zIndex），不传由 CSS 层级 token 控制。 */
    zIndex?: number;
    /** 自定义清除按钮图标（对齐 Semi clearIcon），桥接到内部 Input。 */
    clearIcon?: any;
    /** 输入框前缀内容（对齐 Semi prefix），与 insetLabel 同时传入时 prefix 优先
     * （对齐 Semi dateInput.tsx `labelNode = prefix || insetLabel` 的既有语义）。 */
    prefix?: any;
    /** 内嵌标签文案，渲染在输入框内部（对齐 Semi insetLabel，桥接到 Input 的 prefix）。 */
    insetLabel?: any;
    /** insetLabel 关联的 id（对齐 Semi insetLabelId），桥接到 Input 内部 label 元素。 */
    insetLabelId?: string;
    /** 浮层内容自定义样式（对齐 Semi dropdownStyle），透传给内部 Popover。 */
    dropdownStyle?: Record<string, any>;
    /** 浮层内容自定义类名（对齐 Semi dropdownClassName），透传给内部 Popover。 */
    dropdownClassName?: string;
    /** 浮层与触发器的间距微调（对齐 Semi dropdownMargin），透传给 Popover spacing。 */
    dropdownMargin?: number;
    /** 浮层超出可视区域时是否自动调整弹出方向（对齐 Semi autoAdjustOverflow）。 */
    autoAdjustOverflow?: boolean;
    /** 面板展开/收起是否带过渡动画（对齐 Semi motion）。 */
    motion?: boolean;
    /** 挂载时是否自动聚焦触发器（对齐 Semi autoFocus）；range 类型且面板默认展开时
     * Semi 会自动置为 true，lotus 不做这层隐式推导，由调用方显式传入。 */
    autoFocus?: boolean;
    /** 聚焦时是否阻止浏览器自动滚动到视口，透传给原生 focus() 同名选项
     * （对齐 Semi preventScroll，配合 autoFocus 使用）。 */
    preventScroll?: boolean;
    /** 浮层内容点击是否阻止事件冒泡到 document（对齐 Semi stopPropagation，默认 true）。 */
    stopPropagation?: boolean;
    /** range 类型下，选择区间起点后面板是否自动跳转展示终点所在月（对齐 Semi autoSwitchDate，默认 true）。 */
    autoSwitchDate?: boolean;
    /** 仅 `type="dateRange"` 生效：传入后点击任意日期格会以该日期为基准，用
     * `startDateOffset(date)` 算出的日期作为区间起点，一次点击直接确定完整
     * 区间（如周选择场景：点一天自动选中所在周）。hover 时同步预览偏移区间
     * （对齐 Semi startDateOffset）。 */
    startDateOffset?: (date: Date) => Date;
    /** 与 `startDateOffset` 配套，计算区间终点（对齐 Semi endDateOffset）。 */
    endDateOffset?: (date: Date) => Date;
    /** 输入框是否只读（对齐 Semi inputReadOnly），透传给内部 Input。 */
    inputReadOnly?: boolean;
    /** 输入框自定义样式（对齐 Semi inputStyle），透传给内部 Input。 */
    inputStyle?: Record<string, any>;
    /** 触发器/浮层间距微调（对齐 Semi spacing），与 dropdownMargin 同时传入时
     * dropdownMargin 优先（对齐既有 Popover spacing 透传惯例）。 */
    spacing?: number;
    /** 输入框失焦时的回调（对齐 Semi onBlur），与内部 range 焦点管理逻辑并存。 */
    onBlur?: (event: FocusEvent) => void;
    /** 输入框聚焦时的回调（对齐 Semi onFocus），第二参数标识 range 场景下聚焦的是起点还是终点。 */
    onFocus?: (event: FocusEvent, rangeType: 'rangeStart' | 'rangeEnd' | false) => void;
    /** 点击触发器/浮层以外区域时的回调（对齐 Semi onClickOutSide）。 */
    onClickOutSide?: (event: MouseEvent) => void;
    /** 面板最外层右侧固定区域（对齐 Semi rightSlot）。 */
    rightSlot?: any;
    /** 面板最外层左侧固定区域（对齐 Semi leftSlot）。 */
    leftSlot?: any;
    /** range 分隔符的自定义渲染内容，仅影响展示，不影响字符串解析/格式化
     * （对齐 Semi rangeSeparatorNode）；不传则展示 rangeSeparator 原文。 */
    rangeSeparatorNode?: any;
    'aria-labelledby'?: string;
    'aria-describedby'?: MaybeTracked<string | undefined>;
    'aria-errormessage'?: MaybeTracked<string | undefined>;
    'aria-invalid'?: MaybeTracked<string | boolean | undefined>;
    'aria-required'?: boolean;
    id?: string;
    /** onChange 回调携带的两个参数在 (value, dateString) 与 (dateString, value)
     * 之间互换（对齐 Semi onChangeWithDateFirst；lotus 默认 (value, dateString)，
     * Semi 的默认行为反而是 (dateString, value)——命名与实际参数顺序相反，是
     * Semi 自己历史遗留的命名坑，核对 semi-foundation `disposeCallbackArgs`
     * 确认过：notifyValue 是格式化字符串、notifyDate 才是 Date 对象。lotus
     * 保留自己更直觉的默认顺序，仅提供这个开关兼容需要对齐 Semi 行为的场景）。 */
    onChangeWithDateFirst?: boolean;
    onChange?: (value: DatePickerValue, dateString: string | string[]) => void;
    onPanelChange?: (date: Date) => void;
    /** 时区（IANA 名/`GMT±HH:00`/数值小时偏移），未传时读取 ConfigProvider 的全局默认值。
     * 语义对齐 Semi：组件内部始终按“本机墙钟时间”保存 state，value 传入与 onChange 传出
     * 这两个边界把 timeZone 时刻与本机时刻做互转（不是整体切换显示时区），date/dateTime/
     * month/dateRange/dateTimeRange/monthRange、单值与 multiple 全部生效。 */
    timeZone?: string | number;
    'aria-label'?: string;
    style?: Record<string, any>;
    class?: string;
}

function resolveBaseValue(v: BaseValueType | (() => BaseValueType) | undefined): Date | null {
    const raw = typeof v === 'function' ? v() : v;
    if (raw == null) return null;
    if (raw instanceof Date) return raw;
    return new Date(raw);
}

/** value 入口：外部传入的 timeZone 时刻 → 组件内部保存的本机墙钟时刻。 */
function applyTimeZoneIn(value: DatePickerValue, timeZone: string | number | undefined): DatePickerValue {
    if (!isValidTimeZone(timeZone)) return value;
    if (value == null) return value;
    if (Array.isArray(value)) return value.map((d) => (d ? utcToZonedTime(d, timeZone) : d)) as DatePickerValue;
    return utcToZonedTime(value, timeZone);
}

/** onChange 出口：组件内部的本机墙钟时刻 → 对外通知的 timeZone 时刻。 */
function applyTimeZoneOut(value: DatePickerValue, timeZone: string | number | undefined): DatePickerValue {
    if (!isValidTimeZone(timeZone)) return value;
    if (value == null) return value;
    if (Array.isArray(value)) return value.map((d) => (d ? zonedTimeToUtc(d, timeZone) : d)) as DatePickerValue;
    return zonedTimeToUtc(value, timeZone);
}

function toValueArray(value: DatePickerValue): Array<Date | null> {
    if (Array.isArray(value)) return value;
    if (value) return [value];
    return [];
}

interface NavigationProps {
    /** 必须传 `Tracked<string>` 容器本身而非解出的 `.value`——Navigation 左右
     * 两个面板实例挂载后长期存在（切月不会重新挂载），`monthText` 依赖父组件
     * `state` 后续持续变化，若传普通类型已挂载实例不会响应更新（真机复现：
     * 点击"下个月"后日历网格正确翻页，但标题文本"2026年 9月"纹丝不动——
     * MonthGrid 因为已改造成 Tracked props 能正确更新，Navigation 未改造
     * 前仍卡在挂载时的初始值，同 `feedback_ripple_tracked_prop_must_pass_container`
     * 记录的通用模式）。 */
    monthText: Tracked<string>;
    onPrevYear: () => void;
    onPrevMonth: () => void;
    onNextMonth: () => void;
    onNextYear: () => void;
    onHeaderClick: () => void;
    prevYearLabel: string;
    prevMonthLabel: string;
    nextMonthLabel: string;
    nextYearLabel: string;
    /** RTL 模式下上/下月、上/下年箭头需要水平镜像（对齐 Semi 一手来源
     * semi-foundation/datePicker/rtl.scss 的 transform: scaleX(-1) 方案），
     * 由父组件读取 locale.dir 后传入，Navigation 自身不直接依赖 LocaleContext。 */
    rtlIconStyle?: MaybeTracked<Record<string, any> | undefined>;
}

function Navigation({
    monthText,
    onPrevYear,
    onPrevMonth,
    onNextMonth,
    onNextYear,
    onHeaderClick,
    prevYearLabel,
    prevMonthLabel,
    nextMonthLabel,
    nextYearLabel,
    rtlIconStyle,
}: NavigationProps) @{
    <>
        <div class="lotus-date-picker-navigation">
            <IconButton icon={<IconDoubleChevronLeft style={rtlIconStyle} />} theme="borderless" size="small" onClick={onPrevYear} aria-label={prevYearLabel} />
            <IconButton icon={<IconChevronLeft style={rtlIconStyle} />} theme="borderless" size="small" onClick={onPrevMonth} aria-label={prevMonthLabel} />
            <button type="button" class="lotus-date-picker-navigation-text" onClick={onHeaderClick}>{monthText.value}</button>
            <IconButton icon={<IconChevronRight style={rtlIconStyle} />} theme="borderless" size="small" onClick={onNextMonth} aria-label={nextMonthLabel} />
            <IconButton icon={<IconDoubleChevronRight style={rtlIconStyle} />} theme="borderless" size="small" onClick={onNextYear} aria-label={nextYearLabel} />
        </div>

        <style>
            .lotus-date-picker-navigation {
                display: flex;
                align-items: center;
                justify-content: space-between;
                padding: 8px;
            }

            .lotus-date-picker-navigation-text {
                border: none;
                background: transparent;
                cursor: pointer;
                font-size: var(--lotus-font-body-size);
                font-weight: 600;
                color: var(--lotus-color-text-0);
                padding: 4px 8px;
                border-radius: var(--lotus-border-radius-small);
            }

            .lotus-date-picker-navigation-text:hover {
                background: var(--lotus-color-fill-0);
            }
        </style>
    </>
}

interface MonthGridProps {
    /** `pickerDate`/`selected`/`rangeStart`/`rangeEnd`/`offsetRangeStart`/
     * `offsetRangeEnd`/`rangeInputFocus`/`weekdayLabels`/`selectedDate` 必须
     * 传 `Tracked<T>` 容器本身而非解出的 `.value`——MonthGrid 左右两个面板
     * 实例挂载后长期存在（切月/hover 不会重新挂载），这些字段依赖父组件
     * `state`/`offsetRangeStart`/`offsetRangeEnd` 后续持续变化，若传普通类型
     * 已挂载实例不会响应更新（同 `feedback_ripple_tracked_prop_must_pass_container`
     * 记录的 TreeSelect 案例）。 */
    pickerDate: Tracked<Date>;
    weekStartsOn: WeekStartNumber;
    selected: Tracked<Set<string>>;
    rangeStart: Tracked<string>;
    rangeEnd: Tracked<string>;
    isRange: boolean;
    offsetRangeStart: Tracked<string>;
    offsetRangeEnd: Tracked<string>;
    rangeInputFocus: Tracked<'rangeStart' | 'rangeEnd' | false>;
    disabledDate?: (date: Date, options?: DisabledDateOptions) => boolean;
    weekdayLabels: Tracked<string[]>;
    onDayClick: (fullDate: string) => void;
    /** hover 某个日期格时触发，用于 startDateOffset/endDateOffset 场景下
     * 联动顶层 state.offsetRangeStart/offsetRangeEnd 计算预览区间。 */
    onDayHover?: (fullDate: string) => void;
    /** 自定义单个日期格渲染内容，仅替换格内文案（对齐 Semi renderDate）。 */
    renderDate?: (dayNumber: number | string, fullDate: string) => any;
    /** 自定义单个日期格完整渲染，替换整个格子内容，优先级高于 renderDate
     * （对齐 Semi renderFullDate）。 */
    renderFullDate?: (dayNumber: number | string, fullDate: string, selectedDate: Date[]) => any;
    /** 当前完整选中日期数组，透传给 renderFullDate（对齐 Semi）。 */
    selectedDate?: Tracked<Date[]>;
}

/**
 * hoverDay 是本组件的局部 state，不经过顶层 DatePicker 的共享 Foundation state
 * 往返——真机 e2e 排查发现，若 hover 写入顶层共享 state，会级联触发整个
 * DatePicker（含另一侧面板）重渲染，父组件重渲染又会给两个 MonthGrid 实例
 * 传入全新的内联箭头函数 prop（onDayClick 等），足以让 Playwright 判定目标
 * 元素"不稳定"甚至短暂从 DOM 摘除重挂载，导致 click 事件在按下与抬起之间丢失
 * （现象：日期格点击偶发无响应，`locator.click` 报 "element was detached"）。
 * hover 预览态本身只需要影响"当前鼠标所在这一侧面板"，本就没有必要经过顶层
 * 状态往返，改成局部 state 后重渲染范围收窄到本面板自身，问题消失。
 */
function MonthGrid({
    pickerDate,
    weekStartsOn,
    selected,
    rangeStart,
    rangeEnd,
    isRange,
    offsetRangeStart,
    offsetRangeEnd,
    rangeInputFocus,
    disabledDate,
    weekdayLabels,
    onDayClick,
    onDayHover,
    renderDate,
    renderFullDate,
    selectedDate,
}: MonthGridProps) @{
    const table = track(() => getMonthTable(pickerDate.value, weekStartsOn));
    const todayText = track<string>(() => getTodayText());
    const hoverDay = track<string>('');

    function dayClass(day: MonthDayInfo): string {
        if (!day.fullDate) return 'lotus-date-picker-day lotus-date-picker-day-empty';
        const status = getDayStatus({
            fullDate: day.fullDate,
            todayText: todayText.value,
            selected: selected.value,
            disabledDate,
            rangeStart: rangeStart.value,
            rangeEnd: rangeEnd.value,
            hoverDay: hoverDay.value,
            offsetRangeStart: offsetRangeStart.value,
            offsetRangeEnd: offsetRangeEnd.value,
            rangeInputFocus: rangeInputFocus.value,
        });
        return [
            'lotus-date-picker-day',
            status.isToday ? 'lotus-date-picker-day-today' : '',
            status.isSelected ? 'lotus-date-picker-day-selected' : '',
            status.isDisabled ? 'lotus-date-picker-day-disabled' : '',
            status.isSelectedStart ? 'lotus-date-picker-day-selected-start' : '',
            status.isSelectedEnd ? 'lotus-date-picker-day-selected-end' : '',
            status.isInRange ? 'lotus-date-picker-day-inrange' : '',
            status.isHover ? 'lotus-date-picker-day-hover' : '',
            status.isOffsetRangeStart ? 'lotus-date-picker-day-offset-start' : '',
            status.isOffsetRangeEnd ? 'lotus-date-picker-day-offset-end' : '',
            status.isInOffsetRange ? 'lotus-date-picker-day-inoffsetrange' : '',
        ].filter(Boolean).join(' ');
    }

    // 事件委托到容器（handleGridClick/handleGridMouseEnter，见下方渲染部分的
    // .lotus-date-picker-weeks 绑定），不在每个日期格 <div> 上各自绑
    // `onClick={() => handleClick(day)}` 这种内联箭头函数——offsetRangeStart/
    // offsetRangeEnd 变化时 dayClass(day) 的返回值改变，Ripple 判定这个日期
    // 格元素的渲染输出变化，若 onClick/onMouseEnter 是每次求值都重新创建的
    // 闭包，会被当作"这个元素需要整体重建"处理，导致格子在 hover 后被替换成
    // 全新 DOM 节点（真机复现：hover 触发 offsetRange 预览后，日期格元素与
    // hover 前不是同一个节点，紧随其后的 click 因元素已被替换而丢失，
    // mousedown 命中的是父级容器而非格子本身）。事件委托只在容器上绑一次
    // 稳定引用，从根源上不受任何子级重渲染影响。
    function findDayInfo(fullDate: string): MonthDayInfo | undefined {
        for (const week of untrack(() => table.value).weeks) {
            for (const day of week) {
                if (day.fullDate === fullDate) return day;
            }
        }
        return undefined;
    }

    function handleGridClick(event: MouseEvent) {
        const target = (event.target as HTMLElement).closest('[data-fulldate]') as HTMLElement | null;
        const fullDate = target?.dataset.fulldate;
        if (!fullDate) return;
        const day = findDayInfo(fullDate);
        if (!day) return;
        const status = getDayStatus({
            fullDate: day.fullDate,
            todayText: untrack(() => todayText.value),
            selected: untrack(() => selected.value),
            disabledDate,
            rangeStart: untrack(() => rangeStart.value),
            rangeEnd: untrack(() => rangeEnd.value),
            hoverDay: untrack(() => hoverDay.value),
            offsetRangeStart: untrack(() => offsetRangeStart.value),
            offsetRangeEnd: untrack(() => offsetRangeEnd.value),
            rangeInputFocus: untrack(() => rangeInputFocus.value),
        });
        if (status.isDisabled) return;
        onDayClick(day.fullDate);
    }

    function handleGridMouseOver(event: MouseEvent) {
        if (!isRange) return;
        const target = (event.target as HTMLElement).closest('[data-fulldate]') as HTMLElement | null;
        const fullDate = target?.dataset.fulldate;
        if (!fullDate) return;
        untrack(() => { hoverDay.value = fullDate; });
        onDayHover?.(fullDate);
    }

    <>
        <div class="lotus-date-picker-month">
            <div class="lotus-date-picker-weekdays">
                @for (const w of weekdayLabels.value; index i) {
                    <div class="lotus-date-picker-weekday">{w}</div>
                }
            </div>
            <div class="lotus-date-picker-weeks" onClick={handleGridClick} onMouseOver={handleGridMouseOver}>
                @for (const week of table.value.weeks; index wi) {
                    <div class="lotus-date-picker-week">
                        @for (const day of week; index di; key day.dayNumberFull || day.fullDate) {
                            <div
                                role={day.fullDate ? 'gridcell' : undefined}
                                tabIndex={day.fullDate ? 0 : undefined}
                                class={dayClass(day)}
                                data-fulldate={day.fullDate || undefined}
                            >
                                {(day.fullDate && renderFullDate) ? renderFullDate(day.dayNumber, day.fullDate, selectedDate?.value ?? []) : (day.fullDate && renderDate) ? renderDate(day.dayNumber, day.fullDate) : day.dayNumber}
                            </div>
                        }
                    </div>
                }
            </div>
        </div>

        <style>
            .lotus-date-picker-month {
                padding: 0 8px 8px;
            }

            .lotus-date-picker-weekdays,
            .lotus-date-picker-week {
                display: flex;
            }

            .lotus-date-picker-weekday {
                flex: 1;
                text-align: center;
                font-size: var(--lotus-font-caption-size);
                color: var(--lotus-color-text-2);
                padding: 4px 0;
            }

            .lotus-date-picker-day {
                flex: 1;
                display: flex;
                align-items: center;
                justify-content: center;
                height: 32px;
                margin: 1px 0;
                cursor: pointer;
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-0);
                border-radius: var(--lotus-border-radius-small);
            }

            .lotus-date-picker-day-empty {
                cursor: default;
            }

            .lotus-date-picker-day:not(.lotus-date-picker-day-empty):hover {
                background: var(--lotus-color-fill-0);
            }

            .lotus-date-picker-day-today {
                font-weight: 600;
                color: var(--lotus-color-primary);
            }

            .lotus-date-picker-day-selected {
                background: var(--lotus-color-primary);
                color: var(--lotus-color-text-inverse, #fff);
            }

            .lotus-date-picker-day-inrange,
            .lotus-date-picker-day-hover,
            .lotus-date-picker-day-inoffsetrange {
                background: var(--lotus-color-fill-0);
                border-radius: 0;
            }

            .lotus-date-picker-day-selected-start {
                border-start-end-radius: 0;
                border-end-end-radius: 0;
            }

            .lotus-date-picker-day-selected-end {
                border-start-start-radius: 0;
                border-end-start-radius: 0;
            }

            .lotus-date-picker-day-offset-start,
            .lotus-date-picker-day-offset-end {
                background: var(--lotus-color-primary);
                color: var(--lotus-color-text-inverse, #fff);
            }

            .lotus-date-picker-day-disabled {
                color: var(--lotus-color-text-3);
                cursor: not-allowed;
            }

            .lotus-date-picker-day-disabled:hover {
                background: transparent;
            }
        </style>
    </>
}

interface YearMonthWheelProps {
    years: MaybeTracked<Array<{ value: number; disabled: boolean }>>;
    months: MaybeTracked<Array<{ value: number; disabled: boolean }>>;
    selectedYear: MaybeTracked<number>;
    selectedMonth: MaybeTracked<number>;
    monthLabels: string[];
    showMonth: boolean;
    onSelectYear: (year: number) => void;
    onSelectMonth: (month: number) => void;
    onBack: () => void;
    backLabel: string;
    yearLabel: string;
    monthLabel: string;
    /** "返回"箭头是方向性图标，RTL 下语义镜像（LTR 指向左表示返回，RTL
     * 下阅读顺序反转，返回箭头应指向右）。 */
    rtlIconStyle?: MaybeTracked<Record<string, any> | undefined>;
}

function YearMonthWheel({
    years,
    months,
    selectedYear,
    selectedMonth,
    monthLabels,
    showMonth,
    onSelectYear,
    onSelectMonth,
    onBack,
    backLabel,
    yearLabel,
    monthLabel,
    rtlIconStyle,
}: YearMonthWheelProps) @{
    const yearList = track<ScrollListItemData<number>[]>(() => resolveProp(years).map((y) => ({ value: y.value, text: `${y.value}`, disabled: y.disabled })));
    const monthList = track<ScrollListItemData<number>[]>(() => resolveProp(months).map((m) => ({ value: m.value, text: monthLabels[m.value - 1] ?? `${m.value}`, disabled: m.disabled })));
    const yearIndex = track<number>(() => { const y = resolveProp(selectedYear); return resolveProp(years).findIndex((item) => item.value === y); });
    const monthIndex = track<number>(() => { const m = resolveProp(selectedMonth); return resolveProp(months).findIndex((item) => item.value === m); });

    <>
        <div class="lotus-date-picker-yam">
            <div class="lotus-date-picker-yam-header">
                <IconButton icon={<IconChevronLeft style={rtlIconStyle} />} theme="borderless" size="small" onClick={onBack} aria-label={backLabel} />
            </div>
            <ScrollList bodyHeight={224}>
                <ScrollItem mode="normal" list={yearList} selectedIndex={yearIndex} onSelect={(item) => onSelectYear(item.value)} aria-label={yearLabel} />
                @if (showMonth) {
                    <ScrollItem mode="normal" list={monthList} selectedIndex={monthIndex} onSelect={(item) => onSelectMonth(item.value)} aria-label={monthLabel} />
                }
            </ScrollList>
        </div>

        <style>
            .lotus-date-picker-yam-header {
                padding: 4px 8px;
            }
        </style>
    </>
}

/**
 * DatePicker：日期/日期范围/日期时间/月份/年份选择。触发器复用 Input，浮层复用
 * Popover(trigger="custom")，日历网格/年月滚轮/时间列均为组件内私有子组件。
 * 状态机完整移植自参考实现（对齐 Semi 多协作 Foundation 的合集），合并为单一
 * DatePickerFoundation。dateTime 系列复用 TimePicker 拆出的 TimeColumns 时间列。
 */
export function DatePicker({
    type = 'date',
    value: valueProp,
    defaultValue,
    defaultPickerValue,
    format,
    open: openProp,
    defaultOpen = false,
    onOpenChange,
    disabled: disabledProp,
    disabledDate,
    disabledTime,
    placeholder,
    size: sizeProp,
    validateStatus: validateStatusProp = 'default',
    borderless = false,
    showClear = true,
    position = 'bottomLeft',
    weekStartsOn = 0,
    rangeSeparator = ' ~ ',
    multiple = false,
    max,
    syncSwitchMonth = false,
    presets = [],
    presetPosition = 'bottom',
    onPresetClick,
    needConfirm = false,
    use12Hours = false,
    hourStep = 1,
    minuteStep = 1,
    secondStep = 1,
    startYear,
    endYear,
    insetInput = false,
    density = 'default',
    triggerRender,
    renderDate,
    renderFullDate,
    disabledTimePicker = false,
    hideDisabledOptions = false,
    timePickerOpts,
    onCancel,
    onConfirm,
    topSlot,
    bottomSlot,
    getPopupContainer,
    zIndex,
    clearIcon,
    prefix,
    insetLabel,
    insetLabelId,
    dropdownStyle,
    dropdownClassName,
    dropdownMargin,
    autoAdjustOverflow = true,
    motion = true,
    autoFocus = false,
    preventScroll,
    stopPropagation = true,
    autoSwitchDate = true,
    startDateOffset,
    endDateOffset,
    inputReadOnly,
    inputStyle,
    spacing,
    onBlur: onBlurInputProp,
    onFocus: onFocusInputProp,
    onClickOutSide,
    rightSlot,
    leftSlot,
    rangeSeparatorNode,
    onChangeWithDateFirst = false,
    onChange,
    onPanelChange,
    timeZone,
    'aria-label': ariaLabel,
    'aria-labelledby': ariaLabelledby,
    'aria-describedby': ariaDescribedby,
    'aria-errormessage': ariaErrormessage,
    'aria-invalid': ariaInvalid,
    'aria-required': ariaRequired,
    id,
    style,
    class: className,
}: DatePickerProps) @{
    const value = track(() => resolveProp(valueProp));
    const open = track(() => resolveProp(openProp));
    const { size, disabled, onFocus: groupOnFocus, onBlur: groupOnBlur } = useInputGroup(sizeProp, disabledProp);
    const onFocusProp: DatePickerProps['onFocus'] = onFocusInputProp ?? groupOnFocus;
    const onBlurProp = onBlurInputProp ?? groupOnBlur;
    const validateStatus = track(() => resolveProp(validateStatusProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    const configTracked = ConfigContext.get();
    const effTimeZone = track(() => timeZone ?? configTracked?.value.timeZone);
    const tzValue = track<DatePickerValue>(() => applyTimeZoneIn((value.value ?? null) as DatePickerValue, effTimeZone.value));
    const tzDefaultValue = track<DatePickerValue>(() => applyTimeZoneIn((defaultValue ?? null) as DatePickerValue, effTimeZone.value));

    // 上/下月、上/下年箭头是方向性图标，RTL 下需要水平镜像（对齐 Semi
    // 一手来源 semi-foundation/datePicker/rtl.scss 的 scaleX(-1) 方案）。
    const rtlIconStyle = track<Record<string, any> | undefined>(() => (locale.value.dir === 'rtl' ? { transform: 'scaleX(-1)' } : undefined));

    const isRange = isRangeType(type);
    const isDateTime = isDateTimeType(type);
    const isYearOrMonth = isYearOrMonthType(type);
    const isControlled = valueProp !== undefined;
    const effectiveNeedConfirm = needConfirm && isDateTime;

    function toRangePair(v: DatePickerValue): RangeValue {
        if (Array.isArray(v)) return [(v[0] as Date) ?? null, (v[1] as Date) ?? null];
        return [null, null];
    }

    function initialSingle(): Date | Date[] | null {
        const dv = untrack(() => (isControlled ? tzValue.value : tzDefaultValue.value)) as Date | Date[] | null | undefined;
        if (multiple) {
            if (Array.isArray(dv)) return dv;
            if (dv instanceof Date) return [dv];
            return [];
        }
        if (Array.isArray(dv)) return (dv[0] as Date) ?? null;
        return (dv as Date | null) ?? null;
    }

    const state = track<DatePickerState>({
        value: isRange ? null : initialSingle(),
        rangeValue: isRange ? toRangePair(untrack(() => (isControlled ? tzValue.value : tzDefaultValue.value)) ?? null) : [null, null],
        visible: untrack(() => open.value) ?? defaultOpen,
        cachedValue: null,
        cachedRange: null,
        selected: new Set<string>(),
        rangeStart: '',
        rangeEnd: '',
        rangeInputFocus: false,
        hoverDay: '',
        offsetRangeStart: '',
        offsetRangeEnd: '',
        monthLeft: { pickerDate: new Date(), showDate: new Date(), isTimePickerOpen: false, isYearPickerOpen: false },
        monthRight: { pickerDate: new Date(), showDate: new Date(), isTimePickerOpen: false, isYearPickerOpen: false },
        yamYear: { left: 0, right: 0 },
        yamMonth: { left: 0, right: 0 },
        showYearMonthPicker: false,
        insetInputValue: emptyInsetInputValue(),
    });

    const foundationOpts: DatePickerFoundationOptions = {
        type,
        multiple,
        format,
        weekStartsOn,
        rangeSeparator,
        onChangeDateFirst: true,
    };

    const foundation = new DatePickerFoundation(
        {
            getState: () => untrack(() => state.value),
            setState: (patch: Partial<DatePickerState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
        },
        foundationOpts,
    );

    untrack(() => {
        foundation.initPanels(defaultPickerValue);
        const dv = isControlled ? tzValue.value : tzDefaultValue.value;
        if (isYearOrMonth) foundation.initYearMonth(dv ?? null);
        else if (isRange) foundation.syncPanelsFromRangeValue(toRangePair(dv ?? null));
        else {
            const v = initialSingle();
            foundation.syncSelectedFromValue(v);
            // 对齐 Semi _initDatePickerFromValue：面板定位到值所在月份（显式 defaultPickerValue 优先）
            const base = Array.isArray(v) ? v[0] : v;
            if (base && defaultPickerValue === undefined) foundation.syncPanelToBase(base);
        }
    });

    const hasBeenControlled = track<boolean>(false);
    effect(() => {
        if (value.value === undefined) return;
        const dv = tzValue.value;
        untrack(() => { hasBeenControlled.value = true; });
        if (isRange) {
            const pair = toRangePair(dv);
            untrack(() => { state.value = { ...state.value, rangeValue: pair }; foundation.syncPanelsFromRangeValue(pair); if (insetInput) foundation.syncInsetInputFromValue(pair); });
        } else if (isYearOrMonth) {
            untrack(() => { foundation.initYearMonth(dv); });
        } else {
            const v = multiple ? ((Array.isArray(dv) ? dv : []) as Date[]) : ((Array.isArray(dv) ? dv[0] : dv) as Date | null);
            const base = Array.isArray(v) ? v[0] : v;
            untrack(() => { state.value = { ...state.value, value: v }; foundation.syncSelectedFromValue(v); if (base) foundation.syncPanelToBase(base); if (insetInput) foundation.syncInsetInputFromValue(Array.isArray(v) ? v : [v]); });
        }
    });

    effect(() => {
        const nextOpen = open.value;
        if (nextOpen !== undefined) untrack(() => { state.value = { ...state.value, visible: nextOpen }; });
    });

    const rootNode = track<HTMLElement | null>(null);
    const panelNode = track<HTMLElement | null>(null);
    let inputApi: { focus: (options?: { preventScroll?: boolean }) => void; blur: () => void } | null = null;

    // 挂载后自动聚焦触发器（对齐 Semi autoFocus）。range 类型且面板默认展开时
    // Semi 会隐式推导 autoFocus=true，lotus 不做这层隐式推导（同 TimePicker
    // focusOnOpen 的既有取舍），由调用方显式传 autoFocus。
    effect(() => {
        if (!autoFocus || disabled.value) return;
        untrack(() => {
            inputApi?.focus(preventScroll !== undefined ? { preventScroll } : undefined);
        });
    });

    function notifyOpenChange(next: boolean) {
        onOpenChange?.(next);
    }

    function emit(notifyValue: unknown) {
        if (insetInput) {
            const arr = Array.isArray(notifyValue) ? (notifyValue as Array<Date | null>) : [notifyValue as Date | null];
            foundation.syncInsetInputFromValue(arr);
        }
        if (!onChange) return;
        if (Array.isArray(notifyValue) && notifyValue.length === 0) {
            const emptyValue = isRange ? [] : (multiple ? [] : null);
            const emptyDateString = isRange || multiple ? [] : '';
            if (onChangeWithDateFirst) onChange(emptyDateString as any, emptyValue as any);
            else onChange(emptyValue, emptyDateString);
            return;
        }
        const outValue = applyTimeZoneOut(notifyValue as DatePickerValue, untrack(() => effTimeZone.value));
        const token = foundation.getValidDateFormat();
        const arr = Array.isArray(outValue) ? (outValue as Array<Date | null>) : [outValue as Date | null];
        const strs = arr.filter((d): d is Date => !!d).map((d) => foundation.localeFormat(d, token));
        const dateString = isRange ? strs : (multiple ? strs : (strs[0] ?? ''));
        // onChangeWithDateFirst：回调参数顺序交换为 (dateString, value)（对齐 Semi
        // _notifyChange 的 onChangeWithDateFirst 分支——注意 Semi 命名的"date"实际
        // 指格式化字符串，"value"指 Date 对象，与直觉相反，此处严格对齐其真实行为）。
        if (onChangeWithDateFirst) onChange(dateString as any, outValue as any);
        else onChange(outValue, dateString as string | string[]);
    }

    function handleTriggerClick() {
        if (disabled.value) return;
        if (untrack(() => state.value).visible) return;
        if (insetInput) {
            const s = untrack(() => state.value);
            foundation.syncInsetInputFromValue(isRange ? s.rangeValue : (Array.isArray(s.value) ? s.value : [s.value]));
        }
        foundation.open();
        notifyOpenChange(true);
    }

    function closePanel() {
        if (!untrack(() => state.value).visible) return;
        foundation.close();
        notifyOpenChange(false);
    }

    /**
     * dateTime/dateTimeRange 选完日期后不自动关闭——用户很可能还要点 Switch
     * 切到时间列调整时分秒，提前关闭面板会让这个交互路径完全不可达。
     * 仅 needConfirm=false 时的纯 date/dateRange（不含时间维度）才自动关闭。
     */
    function maybeAutoClose() {
        if (effectiveNeedConfirm || isDateTime) return;
        if (isRange) {
            const s = untrack(() => state.value);
            if (s.rangeStart && s.rangeEnd) closePanel();
        } else if (!multiple) {
            closePanel();
        }
    }

    // offsetRangeStart/offsetRangeEnd 不走 foundation.setState/顶层 state——
    // Foundation 的 setState 是 `state = { ...untrack(() => state), ...patch }`
    // 整体重新赋值，这个 state 是单个 track<DatePickerState> 大对象，任何字段
    // 写入都会让 Ripple 判定整个 state 已变化，进而所有 `state.xxx` 读取点
    // （包括 MonthGrid 的 pickerDate/selected 等其它 prop 表达式，即使它们的
    // 值实际没变）在下一次渲染都要重新求值，最终导致 MonthGrid 内 `@for`
    // 产出的日期格 DOM 节点被当作全新一轮渲染的产物（真机复现：node identity
    // 对比确认 hover 后日期格不再是同一个 DOM 对象）。原生浏览器 click 合成
    // 要求 mousedown/mouseup 落在同一元素上，节点被替换导致 click 事件丢失。
    // 修复：offsetRangeStart/offsetRangeEnd 改用独立的细粒度 track 变量，
    // 完全绕开顶层 state，hover 时只有这两个变量对应的窄依赖范围
    // （MonthGrid 的这两个 prop 表达式）重新求值，不连带其它 state 字段的
    // 读取者一起重跑，日期格 DOM 节点在 hover 前后保持同一对象。
    const offsetRangeStart = track<string>('');
    const offsetRangeEnd = track<string>('');

    function handleDayHover(fullDate: string) {
        if (!isRange || !startDateOffset && !endDateOffset) return;
        untrack(() => {
            offsetRangeStart.value = getFullDateOffset(startDateOffset, fullDate);
            offsetRangeEnd.value = getFullDateOffset(endDateOffset, fullDate);
        });
    }

    // 拆成两个具名函数（而非在 JSX 里写 `onDayClick={(fd) => handleDayClick(fd, 'left')}`
    // 这种内联箭头函数），避免每次父组件渲染都给 MonthGrid 传入全新的
    // onDayClick 引用——引用不稳定同样可能被 Ripple 判定为 props 变化。
    function handleDayClickLeft(fullDate: string) {
        handleDayClick(fullDate, 'left');
    }

    function handleDayClickRight(fullDate: string) {
        handleDayClick(fullDate, 'right');
    }

    function handleDayClick(fullDate: string, panelType: PanelType) {
        if (isRange) {
            const result = foundation.handleRangeSelected(fullDate, isControlled, effectiveNeedConfirm, {
                startDateOffset,
                endDateOffset,
                onFocusChange: (focus) => foundation.setRangeInputFocus(focus),
            });
            if (result?.shouldNotify) emit(result.notifyValue);
        } else {
            const result = foundation.handleDateSelected(fullDate, panelType, isControlled, effectiveNeedConfirm, max, undefined);
            if (result.shouldNotify) emit(result.notifyValue);
        }
        maybeAutoClose();
    }

    function handleTimeSelect(panelType: PanelType, h: number, m: number, s: number) {
        const panel = panelType === 'right' ? untrack(() => state.value).monthRight : untrack(() => state.value).monthLeft;
        const base = new Date(panel.showDate);
        base.setHours(h, m, s, 0);
        const result = foundation.handleTimeChange(panelType, base.getTime(), isControlled, effectiveNeedConfirm);
        if (result?.shouldNotify) emit(result.notifyValue);
    }

    function resolveDisabledTimeRules(panelType: PanelType): DisabledTimeRulesDP | undefined {
        if (!disabledTime) return undefined;
        const currentValue = isRange
            ? untrack(() => state.value).rangeValue.filter((d): d is Date => d != null)
            : (untrack(() => state.value).value as Date | Date[] | null);
        return disabledTime(currentValue, panelType);
    }

    const effUse12Hours = timePickerOpts?.use12Hours ?? use12Hours;
    const effHourStep = timePickerOpts?.hourStep ?? hourStep;
    const effMinuteStep = timePickerOpts?.minuteStep ?? minuteStep;
    const effSecondStep = timePickerOpts?.secondStep ?? secondStep;
    const effHideDisabledOptions = timePickerOpts?.hideDisabledOptions ?? hideDisabledOptions;

    function resolveTimeColumnDisabledHours(panelType: PanelType) {
        return timePickerOpts?.disabledHours ?? resolveDisabledTimeRules(panelType)?.disabledHours;
    }
    function resolveTimeColumnDisabledMinutes(panelType: PanelType) {
        return timePickerOpts?.disabledMinutes ?? resolveDisabledTimeRules(panelType)?.disabledMinutes;
    }
    function resolveTimeColumnDisabledSeconds(panelType: PanelType) {
        return timePickerOpts?.disabledSeconds ?? resolveDisabledTimeRules(panelType)?.disabledSeconds;
    }

    function switchMonth(switchType: 'prevMonth' | 'nextMonth' | 'prevYear' | 'nextYear', panelType: PanelType) {
        const updated = foundation.switchMonthOrYear(
            switchType,
            panelType,
            syncSwitchMonth,
            onPanelChange,
            autoSwitchDate,
            disabledDate ? (d: Date) => disabledDate(d) : undefined,
        );
        if (updated) emit(updated);
    }

    function handleConfirm() {
        const result = foundation.commitCached(isControlled);
        if (result.shouldNotify) emit(result.notifyValue);
        onConfirm?.(applyTimeZoneOut(result.notifyValue as DatePickerValue, untrack(() => effTimeZone.value)));
        closePanel();
    }

    function handleCancel() {
        foundation.clearCached();
        if (onCancel) onCancel();
        closePanel();
    }

    function handleClear() {
        const result = foundation.clear(isControlled);
        emit(result.notifyValue);
    }

    /** insetInput 某一格改值：写入分段值并重新拼接，拼接后的完整字符串复用
     * handleInputComplete 的解析+提交路径（对齐 Semi handleInsetInputChange
     * 最终调用与手输 blur 同一套 parseInput 校验逻辑，不重复实现）。 */
    function handleInsetInputPartChange(path: 'monthLeft.dateInput' | 'monthLeft.timeInput' | 'monthRight.dateInput' | 'monthRight.timeInput', value: string) {
        const { insetInputStr } = foundation.handleInsetInputChange(path, value);
        const result = foundation.handleInputComplete(insetInputStr, isControlled);
        if (result?.shouldNotify) emit(result.notifyValue);
    }

    function handlePresetClick(item: PresetType) {
        const start = resolveBaseValue(item.start);
        if (isRange) {
            const end = resolveBaseValue(item.end);
            const result = foundation.handleRangeSelectedChange([start, end], isControlled, effectiveNeedConfirm);
            foundation.syncPanelsFromRangeValue([start, end]);
            if (result.shouldNotify) emit(result.notifyValue);
        } else if (start) {
            foundation.syncSelectedFromValue(start);
            const result = foundation.handleSelectedChange(multiple ? [start] : start, isControlled, effectiveNeedConfirm);
            if (result.shouldNotify) emit(result.notifyValue);
        }
        onPresetClick?.(item);
        maybeAutoClose();
    }

    function handleYamSelectYear(panelType: PanelType, year: number) {
        foundation.selectYear(year, panelType, disabledDate ? (d: Date) => disabledDate(d) : undefined);
        // type='year' 无月份列可选，选年即定终局，需在此直接提交（month/monthRange 由选月/确认按钮提交）。
        if (type === 'year') {
            const result = foundation.commitYearMonth(isControlled, effectiveNeedConfirm);
            if (result.shouldNotify) emit(result.notifyValue);
            maybeAutoClose();
        }
    }

    function handleYamSelectMonth(panelType: PanelType, month: number) {
        foundation.selectMonth(month, panelType);
        if (type === 'year' || type === 'month') {
            const result = foundation.commitYearMonth(isControlled, effectiveNeedConfirm);
            if (result.shouldNotify) emit(result.notifyValue);
            maybeAutoClose();
        } else if (!isYearOrMonth) {
            // date/dateRange/dateTime/dateTimeRange：YAM 只是"跳转日历游标"的导航
            // 辅助入口（对齐 Navigation 点标题 drill-down），选完年月要跳回日历网格
            // 定位到该年月，不能停留在滚轮视图——否则用户点了年月却回不去选日。
            const s = untrack(() => state.value);
            const y = s.yamYear[panelType];
            const target = new Date(y, month - 1, 1);
            foundation.toYearMonth(panelType, target);
            foundation.showDatePanel(panelType);
        }
    }

    function handleYamConfirmRange() {
        const result = foundation.commitYearMonth(isControlled, effectiveNeedConfirm);
        if (result.shouldNotify) emit(result.notifyValue);
        maybeAutoClose();
    }

    function handleInputBlur(raw: string) {
        // 点击日历前输入框先失焦；未编辑的展示值不应重新提交，否则受控回流
        // 会在 mousedown 与 click 之间重建日期格，吞掉本次选择。
        const displayed = untrack(() => isRange ? `${rangeLeftValue.value}${rangeSeparator}${rangeRightValue.value}` : displayValue.value);
        if (raw === displayed) return;
        const result = foundation.handleInputComplete(raw, isControlled);
        if (result?.shouldNotify) emit(result.notifyValue);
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

    // Esc 关闭面板（对齐 Popconfirm 已验证的模式）：面板打开时按 Esc 直接关闭，
    // 不触发任何值提交，语义上等同于点击外部区域取消当前操作。
    effect(() => {
        if (typeof window === 'undefined') return;
        const handleKeyDown = (event: KeyboardEvent) => {
            if (event.key !== 'Escape') return;
            if (!untrack(() => state.value).visible) return;
            closePanel();
        };
        window.addEventListener('keydown', handleKeyDown);
        return () => window.removeEventListener('keydown', handleKeyDown);
    });

    const displayValue = track<string>(() => {
        if (isRange) return '';
        const v = state.value.cachedValue ?? state.value.value;
        return foundation.formatShowText(v);
    });

    const rangeLeftValue = track<string>(() => {
        const [s] = state.value.cachedRange ?? state.value.rangeValue;
        return s ? foundation.localeFormat(s, foundation.getValidDateFormat()) : '';
    });
    const rangeRightValue = track<string>(() => {
        const [, e] = state.value.cachedRange ?? state.value.rangeValue;
        return e ? foundation.localeFormat(e, foundation.getValidDateFormat()) : '';
    });

    const weekdayLabels = track<string[]>(() => {
        const order = getDayOfWeek(weekStartsOn);
        const map: Record<string, string> = { Sun: locale.value.DatePicker.weeks[0], Mon: locale.value.DatePicker.weeks[1], Tue: locale.value.DatePicker.weeks[2], Wed: locale.value.DatePicker.weeks[3], Thu: locale.value.DatePicker.weeks[4], Fri: locale.value.DatePicker.weeks[5], Sat: locale.value.DatePicker.weeks[6] };
        return order.map((k) => map[k] ?? k);
    });

    const effPlaceholder = track<string>(() => placeholder ?? locale.value.DatePicker.placeholder[type]);

    const insetInputPlaceholders = track<{ datePlaceholder: string; timePlaceholder: string }>(() => foundation.getInsetInputPlaceholder());

    /** renderFullDate 需要的当前完整选中日期数组（对齐 Semi selectedDate 参数）。 */
    const selectedDateArray = track<Date[]>(() => {
        if (isRange) return (state.value.cachedRange ?? state.value.rangeValue).filter((d): d is Date => d != null);
        const v = state.value.cachedValue ?? state.value.value;
        return Array.isArray(v) ? v.filter((d): d is Date => d != null) : (v ? [v] : []);
    });

    const classes = track<string>(() =>
        ['lotus-date-picker', disabled.value ? 'lotus-date-picker-disabled' : '', className ?? ''].filter(Boolean).join(' '),
    );

    const panelClasses = track<string>(() =>
        ['lotus-date-picker-panel', density === 'compact' ? 'lotus-date-picker-panel-compact' : '', dropdownClassName ?? ''].filter(Boolean).join(' '),
    );

    function panelDisabledDate(d: Date, opts?: DisabledDateOptions) {
        return disabledDate ? disabledDate(d, opts) : false;
    }

    // prefix 与 insetLabel 同时传入时 prefix 优先（对齐 Semi dateInput.tsx
    // `labelNode = prefix || insetLabel` 的既有语义），insetLabelId 只在渲染
    // insetLabel（而非 prefix）时才附着，同样对齐 Semi 只把 id 关联给 insetLabel 场景。
    function renderLabelNode() {
        if (prefix) return prefix;
        if (insetLabel) return <span id={insetLabelId}>{insetLabel}</span>;
        return undefined;
    }

    const isVisible = track<boolean>(() => state.value.visible);

    function yamProps(panelType: PanelType) {
        const showMonth = type !== 'year';
        const disabledFn = disabledDate ? (d: Date) => disabledDate(d) : undefined;
        return {
            // 年月滚轮常驻挂载，数据/选中项须传 track 容器，否则子组件只拿到挂载时快照
            years: track(() => { void state.value.yamYear[panelType]; return foundation.yearList(panelType, startYear, endYear, disabledFn); }),
            months: track(() => { void state.value.yamYear[panelType]; return foundation.monthList(panelType, disabledFn); }),
            selectedYear: track(() => state.value.yamYear[panelType]),
            selectedMonth: track(() => state.value.yamMonth[panelType]),
            monthLabels: locale.value.DatePicker.months,
            showMonth,
            onSelectYear: (y: number) => handleYamSelectYear(panelType, y),
            onSelectMonth: (m: number) => handleYamSelectMonth(panelType, m),
            onBack: () => { if (!isYearOrMonth) foundation.showDatePanel(panelType); },
            backLabel: locale.value.DatePicker.cancel,
            yearLabel: locale.value.DatePicker.months[0],
            monthLabel: locale.value.DatePicker.months[0],
            rtlIconStyle,
        };
    }

    <>
        <div class={classes.value} style={style} ref={(node: HTMLElement) => { rootNode.value = node; }}>
            <Popover
                trigger="custom"
                visible={isVisible}
                position={position}
                spacing={dropdownMargin ?? spacing ?? 4}
                closeOnEsc={false}
                getPopupContainer={getPopupContainer}
                zIndex={zIndex}
                autoAdjustOverflow={autoAdjustOverflow}
                motion={motion}
                stopPropagation={stopPropagation}
                onClickOutSide={onClickOutSide}
                content={
                    <div class={panelClasses.value} data-type={type} style={dropdownStyle} ref={(node: HTMLElement) => { panelNode.value = node; }}>
                        <div class="lotus-date-picker-container">
                        @if (leftSlot) {
                            <div class="lotus-date-picker-left-slot">{leftSlot}</div>
                        }
                        <div class="lotus-date-picker-content">
                        @if (topSlot) {
                            <div class="lotus-date-picker-top-slot">{topSlot}</div>
                        }
                        @if (insetInput && !isYearOrMonth) {
                            <div class="lotus-date-picker-inset-input-wrapper">
                                <Input
                                    value={track(() => state.value.insetInputValue.monthLeft.dateInput)}
                                    placeholder={insetInputPlaceholders.value.datePlaceholder}
                                    onChange={(v: string) => handleInsetInputPartChange('monthLeft.dateInput', v)}
                                />
                                @if (isDateTime) {
                                    <Input
                                        value={track(() => state.value.insetInputValue.monthLeft.timeInput)}
                                        disabled={track(() => !state.value.insetInputValue.monthLeft.dateInput)}
                                        placeholder={insetInputPlaceholders.value.timePlaceholder}
                                        onChange={(v: string) => handleInsetInputPartChange('monthLeft.timeInput', v)}
                                    />
                                }
                                @if (isRange) {
                                    <>
                                        <span class="lotus-date-picker-inset-input-separator">{rangeSeparator}</span>
                                        <Input
                                            value={track(() => state.value.insetInputValue.monthRight.dateInput)}
                                            placeholder={insetInputPlaceholders.value.datePlaceholder}
                                            onChange={(v: string) => handleInsetInputPartChange('monthRight.dateInput', v)}
                                        />
                                        @if (isDateTime) {
                                            <Input
                                                value={track(() => state.value.insetInputValue.monthRight.timeInput)}
                                                disabled={track(() => !state.value.insetInputValue.monthRight.dateInput)}
                                                placeholder={insetInputPlaceholders.value.timePlaceholder}
                                                onChange={(v: string) => handleInsetInputPartChange('monthRight.timeInput', v)}
                                            />
                                        }
                                    </>
                                }
                            </div>
                        }
                        @if (isYearOrMonth) {
                            <div class="lotus-date-picker-panel-body">
                                @if (type === 'monthRange') {
                                    <>
                                        <div class="lotus-date-picker-yam-double">
                                            <YearMonthWheel {...yamProps('left')} />
                                            <YearMonthWheel {...yamProps('right')} />
                                        </div>
                                        <div class="lotus-date-picker-yam-footer">
                                            <Button theme="solid" onClick={handleYamConfirmRange}>{locale.value.DatePicker.confirm}</Button>
                                        </div>
                                    </>
                                } @else {
                                    <YearMonthWheel {...yamProps('left')} />
                                }
                            </div>
                        } @else {
                            <div class="lotus-date-picker-container">
                                @if (presetPosition === 'left' && presets.length > 0) {
                                    <div class="lotus-date-picker-presets lotus-date-picker-presets-side">
                                        @for (const item of presets; index pi) {
                                            <div class="lotus-date-picker-preset-item" onClick={() => handlePresetClick(typeof item === 'function' ? (item as any)() : item)}>{(typeof item === 'function' ? (item as any)() : item).text}</div>
                                        }
                                    </div>
                                }
                                <div class="lotus-date-picker-body">
                                    @if (presetPosition === 'top' && presets.length > 0) {
                                        <div class="lotus-date-picker-presets">
                                            @for (const item of presets; index pi) {
                                                <Button theme="borderless" size="small" onClick={() => handlePresetClick(typeof item === 'function' ? (item as any)() : item)}>{(typeof item === 'function' ? (item as any)() : item).text}</Button>
                                            }
                                        </div>
                                    }
                                    <div class="lotus-date-picker-panels">
                                        <div class="lotus-date-picker-single-panel">
                                            @if (state.value.monthLeft.isYearPickerOpen) {
                                                <YearMonthWheel {...yamProps('left')} />
                                            } @else if (state.value.monthLeft.isTimePickerOpen) {
                                                <TimeColumns
                                                    date={track(() => state.value.monthLeft.showDate)}
                                                    format="HH:mm:ss"
                                                    use12Hours={effUse12Hours}
                                                    hourStep={effHourStep}
                                                    minuteStep={effMinuteStep}
                                                    secondStep={effSecondStep}
                                                    hideDisabledOptions={effHideDisabledOptions}
                                                    disabledHours={resolveTimeColumnDisabledHours('left')}
                                                    disabledMinutes={resolveTimeColumnDisabledMinutes('left')}
                                                    disabledSeconds={resolveTimeColumnDisabledSeconds('left')}
                                                    hourLabel={locale.value.TimePicker.hourLabel}
                                                    minuteLabel={locale.value.TimePicker.minuteLabel}
                                                    secondLabel={locale.value.TimePicker.secondLabel}
                                                    hourUnit={locale.value.TimePicker.hour}
                                                    minuteUnit={locale.value.TimePicker.minute}
                                                    secondUnit={locale.value.TimePicker.second}
                                                    amText={locale.value.TimePicker.AM}
                                                    pmText={locale.value.TimePicker.PM}
                                                    triggerLabel={locale.value.TimePicker.hourLabel}
                                                    onSelect={(h, m, s) => handleTimeSelect('left', h, m, s)}
                                                />
                                            } @else {
                                                <>
                                                    <Navigation
                                                        monthText={track(() => locale.value.DatePicker.monthText(state.value.monthLeft.pickerDate.getFullYear(), state.value.monthLeft.pickerDate.getMonth() + 1))}
                                                        onPrevYear={() => switchMonth('prevYear', 'left')}
                                                        onPrevMonth={() => switchMonth('prevMonth', 'left')}
                                                        onNextMonth={() => switchMonth('nextMonth', 'left')}
                                                        onNextYear={() => switchMonth('nextYear', 'left')}
                                                        onHeaderClick={() => { foundation.initYearMonth(state.value.monthLeft.pickerDate); foundation.showYearPicker('left'); }}
                                                        prevYearLabel={locale.value.DatePicker.prevYearLabel}
                                                        prevMonthLabel={locale.value.DatePicker.prevMonthLabel}
                                                        nextMonthLabel={locale.value.DatePicker.nextMonthLabel}
                                                        nextYearLabel={locale.value.DatePicker.nextYearLabel}
                                                        rtlIconStyle={rtlIconStyle}
                                                    />
                                                    <MonthGrid
                                                        pickerDate={track(() => state.value.monthLeft.pickerDate)}
                                                        weekStartsOn={weekStartsOn}
                                                        selected={track(() => state.value.selected)}
                                                        rangeStart={track(() => state.value.rangeStart)}
                                                        rangeEnd={track(() => state.value.rangeEnd)}
                                                        isRange={isRange}
                                                        offsetRangeStart={offsetRangeStart}
                                                        offsetRangeEnd={offsetRangeEnd}
                                                        rangeInputFocus={track(() => state.value.rangeInputFocus)}
                                                        disabledDate={disabledDate ? panelDisabledDate : undefined}
                                                        weekdayLabels={weekdayLabels}
                                                        onDayClick={handleDayClickLeft}
                                                        onDayHover={handleDayHover}
                                                        renderDate={renderDate}
                                                        renderFullDate={renderFullDate}
                                                        selectedDate={selectedDateArray}
                                                    />
                                                    @if (isDateTime) {
                                                        <div class="lotus-date-picker-switch">
                                                            <button type="button" class="lotus-date-picker-switch-item lotus-date-picker-switch-item-active">{locale.value.DatePicker.today}</button>
                                                            <button
                                                                type="button"
                                                                class={['lotus-date-picker-switch-item', disabledTimePicker ? 'lotus-date-picker-switch-item-disabled' : ''].filter(Boolean).join(' ')}
                                                                disabled={disabledTimePicker}
                                                                onClick={() => { if (!disabledTimePicker) foundation.showTimePicker('left'); }}
                                                            >{locale.value.DatePicker.now}</button>
                                                        </div>
                                                    }
                                                </>
                                            }
                                        </div>
                                        @if (isRange) {
                                            <div class="lotus-date-picker-single-panel">
                                                @if (state.value.monthRight.isYearPickerOpen) {
                                                    <YearMonthWheel {...yamProps('right')} />
                                                } @else if (state.value.monthRight.isTimePickerOpen) {
                                                    <TimeColumns
                                                        date={track(() => state.value.monthRight.showDate)}
                                                        format="HH:mm:ss"
                                                        use12Hours={effUse12Hours}
                                                        hourStep={effHourStep}
                                                        minuteStep={effMinuteStep}
                                                        secondStep={effSecondStep}
                                                        hideDisabledOptions={effHideDisabledOptions}
                                                        disabledHours={resolveTimeColumnDisabledHours('right')}
                                                        disabledMinutes={resolveTimeColumnDisabledMinutes('right')}
                                                        disabledSeconds={resolveTimeColumnDisabledSeconds('right')}
                                                        hourLabel={locale.value.TimePicker.hourLabel}
                                                        minuteLabel={locale.value.TimePicker.minuteLabel}
                                                        secondLabel={locale.value.TimePicker.secondLabel}
                                                        hourUnit={locale.value.TimePicker.hour}
                                                        minuteUnit={locale.value.TimePicker.minute}
                                                        secondUnit={locale.value.TimePicker.second}
                                                        amText={locale.value.TimePicker.AM}
                                                        pmText={locale.value.TimePicker.PM}
                                                        triggerLabel={locale.value.TimePicker.hourLabel}
                                                        onSelect={(h, m, s) => handleTimeSelect('right', h, m, s)}
                                                    />
                                                } @else {
                                                    <>
                                                        <Navigation
                                                            monthText={track(() => locale.value.DatePicker.monthText(state.value.monthRight.pickerDate.getFullYear(), state.value.monthRight.pickerDate.getMonth() + 1))}
                                                            onPrevYear={() => switchMonth('prevYear', 'right')}
                                                            onPrevMonth={() => switchMonth('prevMonth', 'right')}
                                                            onNextMonth={() => switchMonth('nextMonth', 'right')}
                                                            onNextYear={() => switchMonth('nextYear', 'right')}
                                                            onHeaderClick={() => { foundation.initYearMonth(state.value.monthRight.pickerDate); foundation.showYearPicker('right'); }}
                                                            prevYearLabel={locale.value.DatePicker.prevYearLabel}
                                                            prevMonthLabel={locale.value.DatePicker.prevMonthLabel}
                                                            nextMonthLabel={locale.value.DatePicker.nextMonthLabel}
                                                            nextYearLabel={locale.value.DatePicker.nextYearLabel}
                                                            rtlIconStyle={rtlIconStyle}
                                                        />
                                                        <MonthGrid
                                                            pickerDate={track(() => state.value.monthRight.pickerDate)}
                                                            weekStartsOn={weekStartsOn}
                                                            selected={track(() => state.value.selected)}
                                                            rangeStart={track(() => state.value.rangeStart)}
                                                            rangeEnd={track(() => state.value.rangeEnd)}
                                                            isRange={isRange}
                                                            offsetRangeStart={offsetRangeStart}
                                                            offsetRangeEnd={offsetRangeEnd}
                                                            rangeInputFocus={track(() => state.value.rangeInputFocus)}
                                                            disabledDate={disabledDate ? panelDisabledDate : undefined}
                                                            weekdayLabels={weekdayLabels}
                                                            onDayClick={handleDayClickRight}
                                                            onDayHover={handleDayHover}
                                                            renderDate={renderDate}
                                                            renderFullDate={renderFullDate}
                                                            selectedDate={selectedDateArray}
                                                        />
                                                    </>
                                                }
                                            </div>
                                        }
                                    </div>
                                    @if (presetPosition === 'bottom' && presets.length > 0) {
                                        <div class="lotus-date-picker-presets">
                                            @for (const item of presets; index pi) {
                                                <Button theme="borderless" size="small" onClick={() => handlePresetClick(typeof item === 'function' ? (item as any)() : item)}>{(typeof item === 'function' ? (item as any)() : item).text}</Button>
                                            }
                                        </div>
                                    }
                                </div>
                                @if (presetPosition === 'right' && presets.length > 0) {
                                    <div class="lotus-date-picker-presets lotus-date-picker-presets-side">
                                        @for (const item of presets; index pi) {
                                            <div class="lotus-date-picker-preset-item" onClick={() => handlePresetClick(typeof item === 'function' ? (item as any)() : item)}>{(typeof item === 'function' ? (item as any)() : item).text}</div>
                                        }
                                    </div>
                                }
                            </div>
                        }
                        @if (bottomSlot) {
                            <div class="lotus-date-picker-bottom-slot">{bottomSlot}</div>
                        }
                        </div>
                        @if (rightSlot) {
                            <div class="lotus-date-picker-right-slot">{rightSlot}</div>
                        }
                        </div>
                        @if (effectiveNeedConfirm) {
                            <div class="lotus-date-picker-footer">
                                <Button theme="borderless" onClick={handleCancel}>{locale.value.DatePicker.cancel}</Button>
                                <Button theme="solid" onClick={handleConfirm}>{locale.value.DatePicker.confirm}</Button>
                            </div>
                        }
                    </div>
                }
            >
                @if (triggerRender) {
                    <div class="lotus-date-picker-trigger" onClick={handleTriggerClick}>
                        {triggerRender({ value: (isRange ? state.value.rangeValue : state.value.value) as DatePickerValue, placeholder: effPlaceholder.value, open: state.value.visible, disabled: disabled.value })}
                    </div>
                } @else if (isRange) {
                    <div class={['lotus-date-picker-trigger', 'lotus-date-picker-trigger-range', insetInput ? 'lotus-date-picker-trigger-inset' : ''].filter(Boolean).join(' ')} onClick={handleTriggerClick}>
                        <Input
                            id={id}
                            value={rangeLeftValue}
                            disabled={disabled}
                            size={size}
                            validateStatus={validateStatus}
                            borderless={borderless}
                            placeholder={effPlaceholder.value}
                            prefix={renderLabelNode()}
                            suffix={<IconCalendar />}
                            clearIcon={clearIcon}
                            readOnly={inputReadOnly}
                            style={inputStyle}
                            aria-label={ariaLabel}
                            aria-labelledby={ariaLabelledby}
                            aria-describedby={ariaDescribedby}
                            aria-errormessage={ariaErrormessage}
                            aria-invalid={ariaInvalid}
                            aria-required={ariaRequired}
                            getInputApi={(api) => { inputApi = api; }}
                            onFocus={(e: FocusEvent) => { foundation.setRangeInputFocus('rangeStart'); onFocusProp?.(e, 'rangeStart'); }}
                            onBlur={(e: FocusEvent) => { handleInputBlur(`${(e.target as HTMLInputElement).value}${rangeSeparator}${untrack(() => rangeRightValue.value)}`); onBlurProp?.(e); }}
                        />
                        <span class="lotus-date-picker-range-separator">{rangeSeparatorNode ?? rangeSeparator}</span>
                        <Input
                            value={rangeRightValue}
                            disabled={disabled}
                            size={size}
                            validateStatus={validateStatus}
                            borderless={borderless}
                            showClear={showClear && !insetInput}
                            placeholder={effPlaceholder.value}
                            clearIcon={clearIcon}
                            readOnly={inputReadOnly}
                            style={inputStyle}
                            onFocus={(e: FocusEvent) => { foundation.setRangeInputFocus('rangeEnd'); onFocusProp?.(e, 'rangeEnd'); }}
                            onBlur={(e: FocusEvent) => { handleInputBlur(`${untrack(() => rangeLeftValue.value)}${rangeSeparator}${(e.target as HTMLInputElement).value}`); onBlurProp?.(e); }}
                            onClear={handleClear}
                        />
                    </div>
                } @else {
                    <div class={['lotus-date-picker-trigger', insetInput ? 'lotus-date-picker-trigger-inset' : ''].filter(Boolean).join(' ')} onClick={handleTriggerClick}>
                        <Input
                            id={id}
                            value={displayValue}
                            disabled={disabled}
                            size={size}
                            validateStatus={validateStatus}
                            borderless={borderless}
                            showClear={showClear && !insetInput}
                            placeholder={effPlaceholder.value}
                            prefix={renderLabelNode()}
                            suffix={<IconCalendar />}
                            clearIcon={clearIcon}
                            aria-label={ariaLabel}
                            aria-labelledby={ariaLabelledby}
                            aria-describedby={ariaDescribedby}
                            aria-errormessage={ariaErrormessage}
                            aria-invalid={ariaInvalid}
                            aria-required={ariaRequired}
                            readOnly={inputReadOnly}
                            style={inputStyle}
                            getInputApi={(api) => { inputApi = api; }}
                            onFocus={(e: FocusEvent) => onFocusProp?.(e, false)}
                            onBlur={(e: FocusEvent) => { handleInputBlur((e.target as HTMLInputElement).value); onBlurProp?.(e); }}
                            onClear={handleClear}
                        />
                    </div>
                }
            </Popover>
        </div>

        <style>
            .lotus-date-picker {
                display: inline-block;
                width: 100%;
            }

            .lotus-date-picker-trigger-range {
                display: flex;
                align-items: center;
                gap: 4px;
            }

            .lotus-date-picker-range-separator {
                color: var(--lotus-color-text-2);
            }

            /* insetInput：trigger 视觉呈现为不可编辑（同 disabled 外观），但不使用
               原生 disabled 属性——浏览器标准行为下 disabled 表单元素完全阻止鼠标
               事件冒泡，会导致点击 trigger 无法打开面板（真机复现：insetInput 模式
               下 Input 撑满容器无空隙，用户点击必然先命中 Input 本身）。改用
               pointer-events:none 让点击穿透到外层 onClick 所在的 div，同时保留
               灰底/not-allowed 光标的视觉禁用效果。 */
            .lotus-date-picker-trigger-inset :global(.lotus-input-native) {
                pointer-events: none;
                background: var(--lotus-color-disabled-bg);
                color: var(--lotus-color-disabled-text);
                cursor: not-allowed;
            }

            .lotus-date-picker-panel {
                display: flex;
                flex-direction: column;
            }

            .lotus-date-picker-panel-compact .lotus-date-picker-navigation,
            .lotus-date-picker-panel-compact .lotus-date-picker-top-slot,
            .lotus-date-picker-panel-compact .lotus-date-picker-bottom-slot,
            .lotus-date-picker-panel-compact .lotus-date-picker-inset-input-wrapper {
                padding: 4px;
            }

            .lotus-date-picker-panel-compact .lotus-date-picker-day {
                font-size: var(--lotus-font-label-size);
            }

            .lotus-date-picker-container {
                display: flex;
            }

            .lotus-date-picker-body {
                display: flex;
                flex-direction: column;
            }

            .lotus-date-picker-panels {
                display: flex;
            }

            .lotus-date-picker-single-panel {
                min-width: 240px;
            }

            /* 兄弟面板在条件分支里，tsrx 会把兄弟选择器判为未使用删掉，故用 :global */
            :global(.lotus-date-picker-single-panel + .lotus-date-picker-single-panel) {
                border-inline-start: 1px solid var(--lotus-color-border);
            }

            .lotus-date-picker-presets {
                display: flex;
                flex-wrap: wrap;
                gap: 4px;
                padding: 8px;
                border-top: 1px solid var(--lotus-color-border);
            }

            .lotus-date-picker-presets-side {
                flex-direction: column;
                border-top: none;
                border-inline-end: 1px solid var(--lotus-color-border);
                min-width: 100px;
            }

            .lotus-date-picker-preset-item {
                padding: 6px 12px;
                cursor: pointer;
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-1);
                border-radius: var(--lotus-border-radius-small);
            }

            .lotus-date-picker-preset-item:hover {
                background: var(--lotus-color-fill-0);
            }

            .lotus-date-picker-footer {
                display: flex;
                justify-content: flex-end;
                gap: 8px;
                padding: 8px;
                border-top: 1px solid var(--lotus-color-border);
            }

            .lotus-date-picker-switch {
                display: flex;
                border-top: 1px solid var(--lotus-color-border);
            }

            .lotus-date-picker-switch-item {
                flex: 1;
                border: none;
                background: transparent;
                cursor: pointer;
                padding: 8px;
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-1);
            }

            .lotus-date-picker-switch-item-active {
                color: var(--lotus-color-primary);
                font-weight: 600;
            }

            .lotus-date-picker-switch-item-disabled {
                cursor: not-allowed;
                color: var(--lotus-color-disabled-text);
            }

            .lotus-date-picker-yam-double {
                display: flex;
            }

            .lotus-date-picker-top-slot,
            .lotus-date-picker-bottom-slot {
                display: flex;
                flex-direction: column;
                padding: 8px;
            }

            .lotus-date-picker-top-slot {
                border-bottom: 1px solid var(--lotus-color-border);
            }

            .lotus-date-picker-bottom-slot {
                border-top: 1px solid var(--lotus-color-border);
            }

            .lotus-date-picker-container {
                display: flex;
                align-items: stretch;
            }

            .lotus-date-picker-content {
                display: flex;
                flex-direction: column;
                flex: 1;
                min-width: 0;
            }

            .lotus-date-picker-left-slot,
            .lotus-date-picker-right-slot {
                display: flex;
                flex-direction: column;
                padding: 8px;
            }

            .lotus-date-picker-left-slot {
                border-inline-end: 1px solid var(--lotus-color-border);
            }

            .lotus-date-picker-right-slot {
                border-inline-start: 1px solid var(--lotus-color-border);
            }

            .lotus-date-picker-inset-input-wrapper {
                display: flex;
                align-items: center;
                gap: 6px;
                padding: 8px;
                border-bottom: 1px solid var(--lotus-color-border);
            }

            .lotus-date-picker-inset-input-separator {
                color: var(--lotus-color-text-2);
                flex-shrink: 0;
            }

            .lotus-date-picker-yam-footer {
                display: flex;
                justify-content: flex-end;
                padding: 8px;
                border-top: 1px solid var(--lotus-color-border);
            }
        </style>
    </>
}
