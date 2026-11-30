import { useInputGroup } from '../input-group/input-group-context.js';
import { track, untrack, effect, type Tracked } from 'ripple';
import {
    SelectFoundation,
    filterSelectOptions,
    flattenSelectOptions,
    isSelectOptionGroup,
    type SelectFilter,
    type SelectState,
    type SelectValue,
    type SelectOptionOrGroup,
} from '@lotus/foundation/input/select';
import type { FloatingPosition } from '@lotus/foundation/base/floating-position';
import { calcVirtualRange } from '@lotus/foundation/base/virtual-list';
import { IconChevronDown, IconClear, IconLoading, IconSearch, IconTick } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { Popover } from '../../show/popover/index.tsrx';
import { RootSelectOptionsContext, createRootOptionCollector } from './select-option-context.js';
import { Option as SelectOption } from './option.tsrx';
import { OptGroup as SelectOptGroup } from './opt-group.tsrx';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type SelectSize = 'large' | 'default' | 'small';
export type SelectValidateStatus = 'default' | 'warning' | 'error';
export type SelectSearchPosition = 'trigger' | 'dropdown';
export type { SelectFilter };
/** 组合式候选项声明（对齐 Semi `Select.Option`/`Select.OptGroup`），与配置式
 * `optionList` prop 并存——见 select-option-context.ts 顶部说明。 */
export { SelectOption, SelectOptGroup };

export interface SelectOptionData {
    value: SelectValue;
    label?: any;
    disabled?: boolean;
}

export type SelectOptionListEntry = SelectOptionOrGroup<SelectOptionData>;

/** 大数据量场景下开启固定行高虚拟滚动（对齐 Transfer 组件已验证的实现模式，
 * 复用同一份 `base/virtual-list.ts` 纯算法），仅在 `optionList.length` 较大
 * 时才需要传入；不传则按普通 `@for` 全量渲染。分组场景（含 `<Select.OptGroup>`
 * 或 optionList 内的分组结构）不支持虚拟滚动——同 Semi。 */
export interface SelectVirtualizeConfig {
    /** 下拉面板的固定高度（px），默认 280。 */
    height?: number;
    /** 每个选项行的固定高度（px），必填——虚拟滚动要求固定行高。 */
    itemSize: number;
}

export interface SelectProps {
    /** 选项列表，扁平项与 `{ label, options }` 分组项可混排（对齐 Semi：分组
     * 仅由 `<Select.OptGroup>` 组合式声明产出，`optionList` 数组本身语义上
     * 不支持分组——这里放开混排类型只是为了让组合式收集器产出的快照能直接
     * 复用同一条渲染路径，调用方手写 optionList 时不建议自行构造分组项）。
     * 非空时优先于组合式 `children` 生效。 */
    optionList?: MaybeTracked<SelectOptionListEntry[]>;
    /** 组合式候选项声明：`<Select.Option>`/`<Select.OptGroup>`（对齐 Semi
     * children 声明用法），与 `optionList` 并存，`optionList` 非空时优先。 */
    children?: any;
    /** `onChangeWithObject=true` 时，接受完整 option 对象（多选为数组）
     * 而非纯 value（对齐 Semi）。 */
    value?: MaybeTracked<SelectValue | SelectValue[] | SelectOptionData | SelectOptionData[]>;
    defaultValue?: SelectValue | SelectValue[] | SelectOptionData | SelectOptionData[];
    multiple?: boolean;
    disabled?: MaybeTracked<boolean>;
    placeholder?: any;
    size?: MaybeTracked<SelectSize>;
    validateStatus?: MaybeTracked<SelectValidateStatus>;
    borderless?: boolean;
    showClear?: boolean;
    prefix?: any;
    suffix?: any;
    position?: FloatingPosition;
    virtualize?: SelectVirtualizeConfig;
    /** 对齐 Semi `filter`：`true` 走内置 label 包含匹配（大小写不敏感），
     * 函数则完全交给调用方判断，`false`/不传不过滤（一手来源核对见 specs
     * 踩坑记录）。 */
    filter?: SelectFilter;
    /** 远程搜索模式：不做本地过滤，仅回调 `onSearch`，由外部异步更新
     * `optionList`（对齐 Semi `remote`）。 */
    remote?: boolean;
    /** 远程加载中态：显示 loading 图标，替代下拉箭头（对齐 Semi `loading`）。 */
    loading?: MaybeTracked<boolean>;
    /** 多选最多可选项数，达上限后新增选中被拦截并触发 `onExceed`（对齐 Semi
     * `max`）。取消选中不受限制。 */
    max?: number;
    /** 多选已选 tag 数量超出后折叠为 "+N"（对齐 Semi `maxTagCount`），
     * 0/不传表示不折叠。 */
    maxTagCount?: number;
    /** 打开下拉面板时是否默认高亮第一个可选项（对齐 Semi
     * `defaultActiveFirstOption`，默认 true——a11y 语义：键盘用户按 Enter
     * 能立即选中而不必先按方向键）。 */
    defaultActiveFirstOption?: boolean;
    /** 自定义空状态内容，替代默认的纯文本 locale（对齐 Semi `emptyContent`）。 */
    emptyContent?: any;
    /** 搜索框位置，仅在 `filter` 开启时生效：`'trigger'`（默认，叠加在
     * 触发器本身，与已选值/tags 共存）或 `'dropdown'`（固定在下拉面板
     * 顶部，对齐 Cascader/TreeSelect 已有实现）。 */
    searchPosition?: SelectSearchPosition;
    searchPlaceholder?: string;
    'aria-label'?: string;
    'aria-labelledby'?: string;
    'aria-describedby'?: MaybeTracked<string | undefined>;
    'aria-errormessage'?: MaybeTracked<string | undefined>;
    'aria-invalid'?: MaybeTracked<string | boolean | undefined>;
    'aria-required'?: boolean;
    id?: string;
    /** 挂载后是否自动聚焦（对齐 Semi autoFocus），disabled 时不生效。 */
    autoFocus?: boolean;
    /** 选中后是否清空搜索框内容（对齐 Semi autoClearSearchValue），默认 true。 */
    autoClearSearchValue?: boolean;
    /** 自定义下拉箭头图标（对齐 Semi arrowIcon）。 */
    arrowIcon?: any;
    /** 自定义清除按钮图标（对齐 Semi clearIcon）。 */
    clearIcon?: any;
    /** 是否显示下拉箭头（对齐 Semi showArrow），默认 true。 */
    showArrow?: boolean;
    /** 下拉面板最大高度（对齐 Semi maxHeight）。 */
    maxHeight?: string | number;
    /** 点击折叠的 "+N" 标签时是否展开全部已选 tag（对齐 Semi expandRestTagsOnClick）。 */
    expandRestTagsOnClick?: boolean;
    /** 折叠时 "+N" 是否 hover 弹出展示被折叠的标签（对齐 Semi showRestTagsPopover）。 */
    showRestTagsPopover?: boolean;
    /** 折叠气泡 Popover 的透传配置（对齐 Semi restTagsPopoverProps）。 */
    restTagsPopoverProps?: Record<string, any>;
    /** 浮层挂载的目标容器（对齐 Semi getPopupContainer）。 */
    getPopupContainer?: () => HTMLElement | null;
    /** 浮层层级（对齐 Semi zIndex）。 */
    zIndex?: number;
    /** 下拉面板自定义类名（对齐 Semi dropdownClassName）。 */
    dropdownClassName?: string;
    /** 下拉面板自定义样式（对齐 Semi dropdownStyle）。 */
    dropdownStyle?: Record<string, any>;
    /** 下拉面板与触发器的间距（对齐 Semi dropdownMargin）。 */
    dropdownMargin?: number;
    /** 下拉面板宽度是否匹配触发器宽度（对齐 Semi dropdownMatchSelectWidth），默认 true。 */
    dropdownMatchSelectWidth?: boolean;
    /** 挂载时是否默认展开面板（对齐 Semi defaultOpen）。 */
    defaultOpen?: boolean;
    /** 触发器文本是否用省略号截断（对齐 Semi ellipsisTrigger）。 */
    ellipsisTrigger?: boolean;
    /** onChange 回调传完整 option 对象（数组）而非 value（对齐 Semi onChangeWithObject）。 */
    onChangeWithObject?: boolean;
    /** 内嵌标签文案，渲染在触发器内部（对齐 Semi insetLabel）。 */
    insetLabel?: any;
    /** insetLabel 的 id，用于 aria-labelledby 关联（对齐 Semi insetLabelId）。 */
    insetLabelId?: string;
    /** 透传给搜索框的 Input props（对齐 Semi inputProps）。 */
    inputProps?: Record<string, any>;
    /** 面板外层顶部固定区域（对齐 Semi outerTopSlot）。 */
    outerTopSlot?: any;
    /** 面板内层顶部固定区域（对齐 Semi innerTopSlot）。 */
    innerTopSlot?: any;
    /** 面板外层底部固定区域（对齐 Semi outerBottomSlot）。 */
    outerBottomSlot?: any;
    /** 面板内层底部固定区域（对齐 Semi innerBottomSlot）。 */
    innerBottomSlot?: any;
    /** 点击弹出层及内部任一元素时是否自动关闭浮层（对齐 Semi clickToHide）。 */
    clickToHide?: boolean;
    /** autoFocus 挂载聚焦时是否阻止浏览器滚动到该元素（对齐 Semi preventScroll）。 */
    preventScroll?: boolean;
    /** 触发器/浮层间距微调（对齐 Popover spacing 的 Semi 同名字段透传）。 */
    spacing?: number;
    /** 浮层超出视口时是否自动调整弹出方向（对齐 Semi autoAdjustOverflow）。 */
    autoAdjustOverflow?: boolean;
    /** 浮层内容点击是否阻止事件冒泡到 document（对齐 Semi stopPropagation）。 */
    stopPropagation?: boolean;
    /** 更新该值可手动触发浮层重新定位（对齐 Semi rePosKey）。 */
    rePosKey?: string | number;
    /** hover 触发相关：进入延迟（对齐 Semi mouseEnterDelay，仅特定 trigger 场景有意义）。 */
    mouseEnterDelay?: number;
    /** hover 触发相关：离开延迟（对齐 Semi mouseLeaveDelay）。 */
    mouseLeaveDelay?: number;
    /** `onChangeWithObject=true` 时携带完整 option 对象（多选为数组）而非纯 value（对齐 Semi）。 */
    onChange?: (value: SelectValue | SelectValue[] | SelectOptionData | SelectOptionData[] | undefined) => void;
    /** 选中某项时触发（对齐 Semi `onSelect`）：单选/多选新增选中均触发，
     * 携带被选中项的 value——与 `onChange` 的区别是只含"当次操作的单项"，
     * 不是全量 value。 */
    onSelect?: (value: SelectValue) => void;
    /** 多选取消某项选中时触发（对齐 Semi `onDeselect`），携带被取消项的 value。 */
    onDeselect?: (value: SelectValue) => void;
    /** 多选达到 `max` 上限、新增选中被拦截时触发（对齐 Semi `onExceed`）。 */
    onExceed?: () => void;
    onClear?: () => void;
    onSearch?: (input: string) => void;
    onFocus?: (event: FocusEvent) => void;
    onBlur?: (event: FocusEvent) => void;
    onDropdownVisibleChange?: (visible: boolean) => void;
    onMouseEnter?: (event: MouseEvent) => void;
    onMouseLeave?: (event: MouseEvent) => void;
    /** 下拉面板滚动时的回调（对齐 Semi onListScroll）。 */
    onListScroll?: (event: Event) => void;
    style?: Record<string, any>;
    class?: string;
}

interface SelectOptionItemProps {
    option: SelectOptionData;
    /** 必须传 `Tracked<boolean>` 容器本身而非解出的 `.value`——这两个字段
     * 依赖父组件 `displayValue`/`activeIndex` 后续变化持续更新，已挂载的
     * `SelectOptionItem` 实例不会响应普通类型 prop 的变化（同
     * `feedback_ripple_tracked_prop_must_pass_container` 记录的 TreeSelect
     * 案例）。单选场景选中后面板会立即关闭、实例被卸载重建，掩盖了这个
     * 问题；多选场景面板保持打开，已勾选项的 tick 图标不会响应式更新。 */
    selected: Tracked<boolean>;
    active: Tracked<boolean>;
    id?: MaybeTracked<string>;
    onSelect: (option: SelectOptionData) => void;
}

/** 单个选项 `<li>` 的渲染抽成子组件，供虚拟化/非虚拟化两条渲染路径共用，
 * 避免重复维护同一份 class/aria 拼装逻辑。`active` 是键盘导航的虚拟焦点
 * （aria-activedescendant 模式——DOM 焦点始终留在 trigger 上，只用样式和
 * aria 属性标记"当前高亮到哪一项"，不是浏览器原生的 :focus）。 */
function SelectOptionItem({ option, selected, active, id, onSelect }: SelectOptionItemProps) @{
    <>
    <li
        id={resolveProp(id)}
        role="option"
        aria-selected={selected.value}
        aria-disabled={option.disabled}
        class={['lotus-select-option', selected.value ? 'lotus-select-option-selected' : '', active.value ? 'lotus-select-option-active' : '', option.disabled ? 'lotus-select-option-disabled' : ''].filter(Boolean).join(' ')}
        onClick={() => onSelect(option)}
    >
        <span class="lotus-select-option-label">{option.label ?? String(option.value)}</span>
        @if (selected.value) {
            <span class="lotus-select-option-tick"><IconTick /></span>
        }
    </li>

    <style>
        .lotus-select-option {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
            padding: 6px 8px;
            border-radius: var(--lotus-border-radius-small);
            cursor: pointer;
            font-size: var(--lotus-font-body-size);
            color: var(--lotus-color-text-0);
        }

        .lotus-select-option:hover {
            background: var(--lotus-color-fill-0);
        }

        .lotus-select-option-selected {
            color: var(--lotus-color-primary);
            font-weight: var(--lotus-font-weight-semibold);
        }

        .lotus-select-option-disabled {
            color: var(--lotus-color-disabled-text);
            cursor: not-allowed;
        }

        .lotus-select-option-active {
            background: var(--lotus-color-fill-0);
        }

        .lotus-select-option-disabled:hover {
            background: transparent;
        }

        .lotus-select-option-tick {
            display: inline-flex;
            align-items: center;
            color: var(--lotus-color-primary);
            font-size: 12px;
        }

        .lotus-select-option-label {
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
    </style>
    </>
}

export function Select({
    optionList: optionListProp = [],
    children,
    value: valueProp,
    defaultValue,
    multiple = false,
    disabled: disabledProp,
    placeholder,
    size: sizeProp,
    validateStatus: validateStatusProp = 'default',
    borderless = false,
    showClear = false,
    prefix,
    suffix,
    virtualize,
    filter,
    remote = false,
    loading: loadingProp = false,
    max,
    maxTagCount,
    defaultActiveFirstOption = true,
    emptyContent,
    searchPosition = 'trigger',
    searchPlaceholder,
    position = 'bottomLeft',
    'aria-label': ariaLabel,
    'aria-labelledby': ariaLabelledby,
    'aria-describedby': ariaDescribedby,
    'aria-errormessage': ariaErrormessage,
    'aria-invalid': ariaInvalid,
    'aria-required': ariaRequired,
    id,
    autoFocus = false,
    autoClearSearchValue = true,
    arrowIcon,
    clearIcon,
    showArrow = true,
    maxHeight,
    expandRestTagsOnClick = false,
    showRestTagsPopover = false,
    restTagsPopoverProps,
    getPopupContainer,
    zIndex,
    dropdownClassName,
    dropdownStyle,
    dropdownMargin,
    dropdownMatchSelectWidth = true,
    defaultOpen = false,
    ellipsisTrigger = false,
    onChangeWithObject = false,
    insetLabel,
    insetLabelId,
    inputProps,
    outerTopSlot,
    innerTopSlot,
    outerBottomSlot,
    innerBottomSlot,
    clickToHide,
    preventScroll,
    spacing = 4,
    autoAdjustOverflow,
    stopPropagation,
    rePosKey,
    mouseEnterDelay,
    mouseLeaveDelay,
    onChange,
    onSelect,
    onDeselect,
    onExceed,
    onClear,
    onSearch,
    onFocus: onFocusProp,
    onBlur: onBlurProp,
    onDropdownVisibleChange,
    onMouseEnter,
    onMouseLeave,
    onListScroll,
    style,
    class: className,
}: SelectProps) @{
    const optionList = track(() => resolveProp(optionListProp));
    const value = track(() => resolveProp(valueProp));
    const { size, disabled, onFocus, onBlur } = useInputGroup(sizeProp, disabledProp, onFocusProp, onBlurProp);
    const validateStatus = track(() => resolveProp(validateStatusProp));
    const loading = track(() => !!resolveProp(loadingProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    // onChangeWithObject 时外部 value/defaultValue/onChange 传的是完整
    // option 对象（多选为数组），内部 state.value 永远只存纯 value——这样
    // isSingleChecked/isMultipleChecked/选项匹配等内部逻辑完全不需要感知
    // onChangeWithObject 是否开启，只有输入/输出的这两层转换需要处理。
    function toInternalValue(v: SelectValue | SelectValue[] | SelectOptionData | SelectOptionData[] | undefined): SelectValue | SelectValue[] | undefined {
        if (v === undefined) return undefined;
        if (!onChangeWithObject) return v as SelectValue | SelectValue[];
        if (Array.isArray(v)) return (v as SelectOptionData[]).map((item) => item.value);
        return (v as SelectOptionData).value;
    }

    function toExternalValue(v: SelectValue | SelectValue[] | undefined): SelectValue | SelectValue[] | SelectOptionData | SelectOptionData[] | undefined {
        if (!onChangeWithObject || v === undefined) return v;
        const options = untrack(() => flatOptions.value);
        if (Array.isArray(v)) {
            return v.map((itemValue) => options.find((o) => o.value === itemValue) ?? { value: itemValue });
        }
        return options.find((o) => o.value === v) ?? { value: v };
    }

    // track() 而非普通 const——见 input/index.tsrx 同名注释，受控身份要能随
    // value 的 undefined↔有值 变化重新判定，否则外部表单 reset 无法清空展示值。
    const isControlled = track<boolean>(() => value.value !== undefined);
    const state = track<SelectState>({
        value: toInternalValue(isControlled.value ? value.value : defaultValue),
        searchInput: '',
    });
    const isOpen = track<boolean>(defaultOpen);
    const rootNode = track<HTMLElement | null>(null);
    const listNode = track<HTMLElement | null>(null);
    let triggerInputNode: HTMLInputElement | null = null;
    let triggerNode: HTMLElement | null = null;
    const scrollTop = track<number>(0);
    // 键盘导航的虚拟焦点（aria-activedescendant 模式）：DOM 焦点始终留在
    // trigger 上，activeIndex 只是"当前高亮到 optionList 里第几项"，通过
    // aria-activedescendant 让屏幕阅读器感知，通过 CSS class 给出视觉反馈。
    const activeIndex = track<number>(-1);
    const componentId = Math.random().toString(36).slice(2);

    function optionDomId(index: number): string {
        return `lotus-select-option-${componentId}-${index}`;
    }

    // 组合式 <Select.Option>/<Select.OptGroup> 收集：optionList 非空时优先
    // 使用 optionList（配置式/组合式双写法惯例），否则用收集器快照——收集器
    // 只在 optionList 为空时才需要驱动重渲染，version 变化即代表快照内容
    // 发生了变化（见 select-option-context.ts 的 bump 回调）。
    //
    // bump 回调必须用 untrack() 包裹写操作——这个闭包被传给 rootOptionCollector
    // 后交给 Option/OptGroup 子组件在各自挂载/卸载时机调用，脱离了 Select 自身
    // 当次渲染周期；若不 untrack，Ripple 会把这次跨渲染周期的写入误判为当前
    // effect 依赖图的一部分，导致 "Maximum update depth exceeded"（真机复现：
    // 仅声明这个 bump 闭包、从未真正触发过，就已经让 trigger 点击展开面板失败，
    // 详见排查记录——与 getCheckboxApi 等模式的关键区别是那些闭包只读普通变量
    // 从不写 track state）。
    const optionsVersion = track<number>(0);
    const rootOptionCollector = createRootOptionCollector(() => {
        untrack(() => { optionsVersion.value = optionsVersion.value + 1; });
    });
    RootSelectOptionsContext.set(rootOptionCollector);

    const effectiveOptionList = track<SelectOptionOrGroup<SelectOptionData>[]>(() => {
        if (optionList.value.length > 0) return optionList.value;
        return optionsVersion.value >= 0 ? untrack(() => rootOptionCollector.snapshot()) : [];
    });

    const hasGroups = track<boolean>(() => effectiveOptionList.value.some(isSelectOptionGroup));

    // 扁平选项序列（拍平分组）——键盘导航/filter/虚拟滚动/回显/点击选中
    // 全部基于这份列表，分组信息只在渲染时体现为组标题分隔。
    const flatOptions = track<SelectOptionData[]>(() => flattenSelectOptions(effectiveOptionList.value));

    // 过滤后的候选列表：未开启 filter/remote 或搜索框为空时等价于原始扁平
    // 列表（引用不变，避免无谓的虚拟化区间重算）。remote 模式下外部已按
    // query 更新 optionList，本地不再过滤（对齐 Semi remote 语义）。键盘
    // 导航/虚拟滚动/点击选中全部基于这份列表——搜索时方向键只应在可见候选间移动。
    const filteredOptions = track<SelectOptionData[]>(() => {
        if (remote || !filter || !state.value.searchInput) return flatOptions.value;
        return filterSelectOptions(flatOptions.value, state.value.searchInput, filter);
    });

    function firstEnabledIndex(): number {
        return untrack(() => filteredOptions.value).findIndex((o) => !o.disabled);
    }

    function nextEnabledIndex(from: number, step: 1 | -1): number {
        const options = untrack(() => filteredOptions.value);
        if (options.length === 0) return -1;
        let i = from;
        for (let count = 0; count < options.length; count++) {
            i = (i + step + options.length) % options.length;
            if (!options[i]?.disabled) return i;
        }
        return -1;
    }

    function handleVirtualScroll(event: Event) {
        untrack(() => { scrollTop.value = (event.target as HTMLElement).scrollTop; });
    }

    const virtualRange = track(() => {
        if (!virtualize) return null;
        return calcVirtualRange({
            itemCount: filteredOptions.value.length,
            itemHeight: virtualize.itemSize,
            containerHeight: virtualize.height ?? 280,
            scrollTop: scrollTop.value,
        });
    });

    const virtualVisibleOptions = track<Array<{ option: SelectOptionData; index: number }>>(() => {
        if (!virtualRange.value) return [];
        const result: Array<{ option: SelectOptionData; index: number }> = [];
        const options = filteredOptions.value;
        for (let i = virtualRange.value.startIndex; i <= virtualRange.value.endIndex; i++) {
            const option = options[i];
            if (option) result.push({ option, index: i });
        }
        return result;
    });

    const foundation = new SelectFoundation({
        getState: () => untrack(() => state.value),
        setState: (patch: Partial<SelectState>) => { state.value = { ...untrack(() => state.value), ...patch }; },
    });

    effect(() => {
        if (!autoFocus || disabled.value) return;
        untrack(() => triggerNode?.focus({ preventScroll }));
    });

    // dropdownMatchSelectWidth（默认 true）：下拉面板宽度对齐触发器实测宽度
    // （对齐 Semi _setDropdownWidth，触发器尺寸可能随内容/响应式布局变化，
    // 用 ResizeObserver 持续测量而非只在挂载时读一次）。测量对象用 rootNode
    // 而非 triggerNode——Popover 用 `<span class="lotus-popover-trigger">`
    // 包裹 children（display:inline-block），triggerNode 是这个 span 的子级，
    // 实测宽度会被 span 的"内容自然宽度"限制住而非撑满外部容器（真机验证
    // 发现的真实 bug：一个 200px 宽的容器测出 triggerNode 宽度只有 64px）；
    // rootNode 是 `.lotus-select` 最外层 div，直接继承调用方设置的容器宽度，
    // 不经过这层 inline-block 包裹。
    const triggerWidth = track<number | null>(null);
    effect(() => {
        const node = untrack(() => rootNode.value);
        if (!node || !dropdownMatchSelectWidth || typeof ResizeObserver === 'undefined') return;
        const observer = new ResizeObserver((entries) => {
            const entry = entries[0];
            if (!entry) return;
            const width = entry.contentRect.width;
            if (untrack(() => triggerWidth.value) !== width) triggerWidth.value = width;
        });
        observer.observe(node);
        return () => observer.disconnect();
    });

    // 受控身份会随 value 的 undefined↔有值 重新判定，但内部 state 只在非受控
    // 分支被写入——一旦组件经历过"非受控写入 state → 变为受控 → 又变回
    // undefined"（如 Form 字段初始 undefined、用户选择后受控、reset 又变回
    // undefined），如果不同步，state 会残留陈旧值。详见 input-number/index.tsrx
    // 同名注释与 specs/cross-cutting/foundation-adapter-pattern.md。
    const hasBeenControlled = track<boolean>(false);
    effect(() => {
        if (value.value !== undefined) {
            hasBeenControlled.value = true;
            untrack(() => { state.value = { ...state.value, value: toInternalValue(value.value) }; });
        } else if (untrack(() => hasBeenControlled.value)) {
            untrack(() => { state.value = { ...state.value, value: undefined }; });
        }
    });

    const displayValue = track<SelectValue | SelectValue[] | undefined>(() => (isControlled.value ? toInternalValue(value.value) : state.value.value));

    const handleSingleChange = (v: SelectValue | SelectValue[] | undefined) => {
        onChange?.(toExternalValue(v));
    };
    const handleMultipleChange = (v: SelectValue[]) => {
        onChange?.(toExternalValue(v));
    };

    /** 统一的面板关闭出口：选中/Esc/点击外部均要清空搜索框（filter 开启且
     * autoClearSearchValue 未被显式关闭时），避免散落多处 `isOpen = false`
     * 各自决定是否重置、遗漏其中一处。 */
    function closePanel() {
        isOpen.value = false;
        if (filter && autoClearSearchValue) foundation.resetSearch();
        onDropdownVisibleChange?.(false);
    }

    const handleOptionClick = (option: SelectOptionData) => {
        if (option.disabled) return;
        if (multiple) {
            foundation.selectMultiple(option.value, isControlled.value, handleMultipleChange, { max, onExceed, onSelect, onDeselect });
            if (filter && autoClearSearchValue) foundation.resetSearch();
            return;
        }
        foundation.selectSingle(option.value, isControlled.value, handleSingleChange, onSelect);
        closePanel();
    };

    function handleSearchInput(event: Event) {
        const input = (event.target as HTMLInputElement).value;
        foundation.handleSearch(input, onSearch);
        activeIndex.value = -1;
    }

    const handleRemoveTag = (itemValue: SelectValue, event: MouseEvent) => {
        event.stopPropagation();
        foundation.removeMultipleValue(itemValue, isControlled.value, handleMultipleChange, onDeselect);
    };

    const handleTriggerClick = () => {
        if (disabled.value) return;
        const next = !untrack(() => isOpen.value);
        isOpen.value = next;
        onDropdownVisibleChange?.(next);
        if (next) {
            activeIndex.value = defaultActiveFirstOption ? firstEnabledIndex() : -1;
        }
        if (next && filter && searchPosition === 'trigger') {
            untrack(() => { triggerInputNode?.focus(); });
        }
    };

    const handleClear = (event: MouseEvent) => {
        event.stopPropagation();
        foundation.clear(multiple, isControlled.value, handleSingleChange as (v: SelectValue | SelectValue[] | undefined) => void);
        if (onClear) onClear();
    };

    function scrollActiveIntoView() {
        const list = untrack(() => listNode.value);
        if (!list) return;
        const el = list.querySelector(`#${optionDomId(untrack(() => activeIndex.value))}`);
        el?.scrollIntoView({ block: 'nearest' });
    }

    /** 键盘无障碍：DOM 焦点始终留在 trigger 上（aria-activedescendant 模式），
     * ArrowDown/ArrowUp 打开面板并在可见选项间移动虚拟高亮，Enter 选中当前
     * 高亮项，Escape 关闭面板——Select 用 Popover trigger="custom" 完全
     * 接管开关状态，Popover 内建的 closeOnEsc 只在非受控模式下生效
     * （`!isControlled` 短路判断），这里必须自己实现 Esc 处理。 */
    function handleTriggerKeyDown(event: KeyboardEvent) {
        if (disabled.value) return;
        const open = untrack(() => isOpen.value);
        switch (event.key) {
            case 'ArrowDown':
            case 'ArrowUp': {
                event.preventDefault();
                if (!open) {
                    isOpen.value = true;
                    onDropdownVisibleChange?.(true);
                    activeIndex.value = firstEnabledIndex();
                    scrollActiveIntoView();
                    return;
                }
                const current = untrack(() => activeIndex.value);
                activeIndex.value = nextEnabledIndex(current, event.key === 'ArrowDown' ? 1 : -1);
                scrollActiveIntoView();
                return;
            }
            case 'Enter': {
                if (!open) return;
                event.preventDefault();
                const current = untrack(() => activeIndex.value);
                const option = untrack(() => filteredOptions.value)[current];
                if (option) handleOptionClick(option);
                return;
            }
            case 'Escape': {
                if (!open) return;
                event.preventDefault();
                closePanel();
                return;
            }
            default:
                return;
        }
    }

    // 点击 Select 触发器/浮层以外的区域时收起下拉——Popover 本身只支持"再点一次触发器
    // 关闭"（trigger='click' 的 toggle 语义），选择器类组件还需要"点击选项后关闭"和
    // "点击页面任意其他地方关闭"，所以这里改用 Popover 的 trigger='custom' 完全自己
    // 接管开关状态。effect 返回清理函数在组件卸载时移除监听器（Ripple 的 effect()
    // 完整支持这个机制，对齐 DragMove/Modal/HotKeys 等组件的既有用法——早期版本
    // 这里遗漏过 cleanup，全面质量复查发现同一遗漏在 Cascader/TreeSelect/
    // AutoComplete/DatePicker/TimePicker/ColorPicker/Slider/TagInput/Transfer
    // 等 10 个组件里被复制传播，详见 specs 踩坑记录）。
    //
    // 必须同时检查 rootNode 和 listNode 两个节点——Popover 的浮层内容通过 Portal
    // 渲染到 document.body，脱离了 rootNode 所在的 DOM 子树。只判断 rootNode.
    // contains() 会把"点击浮层内的选项"误判为"点击外部"：mousedown 先于 click 触发，
    // 全局监听器抢先把 isOpen 设为 false（连带把 @if (displayVisible) 条件渲染的
    // 选项从 DOM 移除），导致选项自己的 onClick 从未真正执行，看起来像"点击选项没反应"
    // （真机复现：点击"西瓜视频"后浮层关闭但触发器文本没有更新为选中值）。
    effect(() => {
        const handleDocumentMouseDown = (event: MouseEvent) => {
            if (!untrack(() => isOpen.value)) return;
            if (!(event.target instanceof Node)) return;
            const root = untrack(() => rootNode.value);
            if (root?.contains(event.target)) return;
            const list = untrack(() => listNode.value);
            if (list?.contains(event.target)) return;
            closePanel();
        };
        document.addEventListener('mousedown', handleDocumentMouseDown);
        return () => document.removeEventListener('mousedown', handleDocumentMouseDown);
    });

    const allowClear = track<boolean>(() => {
        if (disabled.value || !showClear) return false;
        const dv = displayValue.value;
        return multiple ? Array.isArray(dv) && dv.length > 0 : dv !== undefined;
    });

    const selectedLabels = track<Array<{ value: SelectValue; label: any }>>(() => {
        const dv = displayValue.value;
        const values = multiple ? (Array.isArray(dv) ? dv : []) : (dv !== undefined ? [dv as SelectValue] : []);
        return values.map((v) => {
            const option = flatOptions.value.find((o) => o.value === v);
            return { value: v, label: option?.label ?? String(v) };
        });
    });

    // 多选 tag 折叠：对齐 Semi maxTagCount，超出后截断显示 + "+N" 提示，
    // 纯展示不影响实际选中值。expandRestTagsOnClick 时面板打开态展开全部
    // （对齐 Semi renderMultipleSelection：expandRestTagsOnClick && isOpen
    // 时不截断）。
    const visibleTagsResult = track<{ visible: Array<{ value: SelectValue; label: any }>; restCount: number }>(() =>
        SelectFoundation.resolveVisibleTags(selectedLabels.value, expandRestTagsOnClick && isOpen.value ? undefined : maxTagCount),
    );

    // 单选场景专用：不在模板里对 selectedLabels 求两次值（一次在 @if 条件、一次在
    // 分支体的 selectedLabels[0]）——derived 值的重新计算发生在每次访问时机，若
    // 两次访问之间 optionList/displayValue 恰好变化，会读到两个不同时刻的快照，
    // 曾经在并发跑多个 e2e 文件时命中过一次 Cannot read properties of undefined
    // (reading 'label')。这里改成单个派生值，`@if` 判断和渲染内容引用同一个变量，
    // 保证同一次求值结果只被计算一次、两处读到的是同一份数据。
    const singleSelectedLabel = track<any>(() => (selectedLabels.value.length > 0 ? selectedLabels.value[0]!.label : undefined));

    const classes = track<string>(() =>
        [
            'lotus-select',
            `lotus-select-size-${size.value}`,
            `lotus-select-status-${validateStatus.value}`,
            borderless ? 'lotus-select-borderless' : '',
            disabled.value ? 'lotus-select-disabled' : '',
            isOpen.value ? 'lotus-select-open' : '',
            multiple ? 'lotus-select-multiple' : '',
            className ?? '',
        ]
            .filter(Boolean)
            .join(' '),
    );

    // trigger 模式的搜索框只在面板打开时渲染并接管焦点——参照 Semi
    // `showInput`/`toggle2SearchInput`：本质等价于 `isOpen && filter`，
    // 不需要单独维护一个显式的 showInput 状态字段。
    const showTriggerInput = track<boolean>(() => !!filter && searchPosition === 'trigger' && isOpen.value);

    <>
        <div class={classes.value} style={style} ref={(node: HTMLElement) => { rootNode.value = node; }}>
            @if (children != null) {
                <div class="lotus-select-option-collector" aria-hidden="true" style={{ display: 'none' }}>
                    {children}
                </div>
            }
            <Popover
                trigger="custom"
                visible={isOpen}
                position={position}
                spacing={dropdownMargin ?? spacing}
                closeOnEsc={true}
                getPopupContainer={getPopupContainer}
                zIndex={zIndex}
                stopPropagation={stopPropagation}
                autoAdjustOverflow={autoAdjustOverflow}
                clickToHide={clickToHide}
                rePosKey={rePosKey}
                mouseEnterDelay={mouseEnterDelay}
                mouseLeaveDelay={mouseLeaveDelay}
                class={dropdownClassName}
                style={track(() => ({ ...(dropdownMatchSelectWidth && triggerWidth.value ? { width: `${triggerWidth.value}px` } : {}), ...(dropdownStyle ?? {}) }))}
                content={
                    <div class="lotus-select-panel" ref={(node: HTMLElement) => { listNode.value = node; }}>
                        @if (outerTopSlot) {
                            <div class="lotus-select-outer-slot">{outerTopSlot}</div>
                        }
                        @if (innerTopSlot) {
                            <div class="lotus-select-inner-slot">{innerTopSlot}</div>
                        }
                        @if (filter && searchPosition === 'dropdown') {
                            <div class="lotus-select-search-box">
                                <IconSearch />
                                <input
                                    class="lotus-select-search-input"
                                    type="text"
                                    value={state.value.searchInput}
                                    placeholder={searchPlaceholder}
                                    onInput={handleSearchInput}
                                    {...(inputProps ?? {})}
                                />
                            </div>
                        }
                        @if (loading.value) {
                            <div class="lotus-select-loading">
                                <IconLoading />
                            </div>
                        } @else {
                            <ul
                                class={['lotus-select-list', virtualize ? 'lotus-select-list-virtual' : ''].filter(Boolean).join(' ')}
                                role="listbox"
                                aria-labelledby={ariaLabelledby}
                                aria-multiselectable={multiple}
                                style={{ ...(virtualize ? { height: `${virtualize.height ?? 280}px` } : {}), ...(maxHeight !== undefined ? { maxHeight: typeof maxHeight === 'number' ? `${maxHeight}px` : maxHeight } : {}) }}
                                onScroll={(event: Event) => { if (virtualize) handleVirtualScroll(event); onListScroll?.(event); }}
                            >
                                @if (filteredOptions.value.length === 0) {
                                    <li class="lotus-select-empty">{emptyContent ?? locale.value.Select.emptyText}</li>
                                } @else if (virtualize && !hasGroups.value) {
                                    <div style={{ height: `${virtualRange.value?.totalHeight ?? 0}px` }}>
                                        <div style={{ transform: `translateY(${virtualRange.value?.offsetY ?? 0}px)` }}>
                                            @for (const entry of virtualVisibleOptions.value; index vi; key entry.option.value) {
                                                <div style={{ height: `${virtualize.itemSize}px` }}>
                                                    <SelectOptionItem
                                                        option={entry.option}
                                                        selected={track(() => multiple ? SelectFoundation.isMultipleChecked(displayValue.value, entry.option.value) : SelectFoundation.isSingleChecked(displayValue.value, entry.option.value))}
                                                        active={track(() => entry.index === activeIndex.value)}
                                                        id={optionDomId(entry.index)}
                                                        onSelect={handleOptionClick}
                                                    />
                                                </div>
                                            }
                                        </div>
                                    </div>
                                } @else if (hasGroups.value) {
                                    @for (const entry of effectiveOptionList.value; index gi) {
                                        @if (isSelectOptionGroup(entry)) {
                                            <>
                                                <li class="lotus-select-group-label">{entry.label}</li>
                                                @for (const option of entry.options; key option.value) {
                                                    <SelectOptionItem
                                                        option={option}
                                                        selected={track(() => multiple ? SelectFoundation.isMultipleChecked(displayValue.value, option.value) : SelectFoundation.isSingleChecked(displayValue.value, option.value))}
                                                        active={track(() => filteredOptions.value.indexOf(option) === activeIndex.value)}
                                                        id={track(() => optionDomId(filteredOptions.value.indexOf(option)))}
                                                        onSelect={handleOptionClick}
                                                    />
                                                }
                                            </>
                                        } @else {
                                            <SelectOptionItem
                                                option={entry}
                                                selected={track(() => multiple ? SelectFoundation.isMultipleChecked(displayValue.value, entry.value) : SelectFoundation.isSingleChecked(displayValue.value, entry.value))}
                                                active={track(() => filteredOptions.value.indexOf(entry) === activeIndex.value)}
                                                id={track(() => optionDomId(filteredOptions.value.indexOf(entry)))}
                                                onSelect={handleOptionClick}
                                            />
                                        }
                                    }
                                } @else {
                                    @for (const option of filteredOptions.value; index oi; key option.value) {
                                        <SelectOptionItem
                                            option={option}
                                            selected={track(() => multiple ? SelectFoundation.isMultipleChecked(displayValue.value, option.value) : SelectFoundation.isSingleChecked(displayValue.value, option.value))}
                                            active={track(() => oi === activeIndex.value)}
                                            id={track(() => optionDomId(oi))}
                                            onSelect={handleOptionClick}
                                        />
                                    }
                                }
                            </ul>
                        }
                        @if (innerBottomSlot) {
                            <div class="lotus-select-inner-slot">{innerBottomSlot}</div>
                        }
                        @if (outerBottomSlot) {
                            <div class="lotus-select-outer-slot">{outerBottomSlot}</div>
                        }
                    </div>
                }
            >
                <div
                    id={id}
                    role="combobox"
                    aria-expanded={isOpen.value}
                    aria-haspopup="listbox"
                    aria-label={ariaLabel}
                    aria-labelledby={insetLabelId ?? ariaLabelledby}
                    aria-describedby={resolveProp(ariaDescribedby)}
                    aria-errormessage={resolveProp(ariaErrormessage)}
                    aria-invalid={resolveProp(ariaInvalid)}
                    aria-required={ariaRequired}
                    aria-disabled={disabled.value}
                    aria-activedescendant={isOpen.value && activeIndex.value >= 0 ? optionDomId(activeIndex.value) : undefined}
                    tabIndex={disabled.value ? -1 : 0}
                    class={['lotus-select-trigger', ellipsisTrigger ? 'lotus-select-trigger-ellipsis' : ''].filter(Boolean).join(' ')}
                    ref={(node: HTMLElement) => { triggerNode = node; }}
                    onClick={handleTriggerClick}
                    onKeyDown={handleTriggerKeyDown}
                    onFocus={(event: FocusEvent) => onFocus?.(event)}
                    onBlur={(event: FocusEvent) => onBlur?.(event)}
                    onMouseEnter={(event: MouseEvent) => onMouseEnter?.(event)}
                    onMouseLeave={(event: MouseEvent) => onMouseLeave?.(event)}
                >
                    @if (insetLabel) {
                        <span id={insetLabelId} class="lotus-select-inset-label">{insetLabel}</span>
                    }
                    @if (prefix) {
                        <span class="lotus-select-prefix">{prefix}</span>
                    }
                    @if (multiple) {
                        <div class="lotus-select-tags">
                            @if (selectedLabels.value.length === 0 && !showTriggerInput.value) {
                                <span class="lotus-select-placeholder">{placeholder}</span>
                            } @else {
                                <>
                                    @for (const item of visibleTagsResult.value.visible; key item.value) {
                                        <span class="lotus-select-tag">
                                            <span class="lotus-select-tag-label">{item.label}</span>
                                            <span
                                                class="lotus-select-tag-remove"
                                                onClick={(event: MouseEvent) => handleRemoveTag(item.value, event)}
                                            >
                                                <IconClear />
                                            </span>
                                        </span>
                                    }
                                    @if (visibleTagsResult.value.restCount > 0) {
                                        <>
                                        @if (showRestTagsPopover) {
                                            <Popover
                                                trigger="hover"
                                                {...(restTagsPopoverProps ?? {})}
                                                content={
                                                    <div class="lotus-select-rest-popover">
                                                        @for (const item of selectedLabels.value.slice(visibleTagsResult.value.visible.length); key item.value) {
                                                            <span class="lotus-select-tag">{item.label}</span>
                                                        }
                                                    </div>
                                                }
                                            >
                                                <span class="lotus-select-tag lotus-select-tag-rest" onClick={(event: MouseEvent) => event.stopPropagation()}>+{visibleTagsResult.value.restCount}</span>
                                            </Popover>
                                        } @else {
                                            <span class="lotus-select-tag lotus-select-tag-rest">+{visibleTagsResult.value.restCount}</span>
                                        }
                                        </>
                                    }
                                </>
                            }
                            @if (showTriggerInput.value) {
                                <input
                                    class="lotus-select-trigger-input"
                                    type="text"
                                    value={state.value.searchInput}
                                    placeholder={selectedLabels.value.length === 0 ? placeholder : ''}
                                    onInput={handleSearchInput}
                                    onClick={(event: MouseEvent) => event.stopPropagation()}
                                    ref={(node: HTMLInputElement) => { triggerInputNode = node; }}
                                    {...(inputProps ?? {})}
                                />
                            }
                        </div>
                    } @else if (showTriggerInput.value) {
                        <input
                            class="lotus-select-trigger-input"
                            type="text"
                            value={state.value.searchInput}
                            placeholder={singleSelectedLabel.value !== undefined ? String(singleSelectedLabel.value) : placeholder}
                            onInput={handleSearchInput}
                            onClick={(event: MouseEvent) => event.stopPropagation()}
                            ref={(node: HTMLInputElement) => { triggerInputNode = node; }}
                            {...(inputProps ?? {})}
                        />
                    } @else {
                        @if (singleSelectedLabel.value !== undefined) {
                            <span class="lotus-select-value">{singleSelectedLabel.value}</span>
                        } @else {
                            <span class="lotus-select-placeholder">{placeholder}</span>
                        }
                    }
                    @if (allowClear.value) {
                        <span
                            class="lotus-select-clear"
                            aria-label={locale.value.Select.clear}
                            onClick={handleClear}
                        >
                            {clearIcon ?? <IconClear />}
                        </span>
                    }
                    @if (suffix) {
                        <span class="lotus-select-suffix">{suffix}</span>
                    }
                    @if (showArrow) {
                        <span class="lotus-select-arrow">
                            {arrowIcon ?? <IconChevronDown />}
                        </span>
                    }
                </div>
            </Popover>
        </div>

        <style>
            .lotus-select {
                display: inline-block;
                width: 100%;
            }

            .lotus-select-trigger {
                display: flex;
                align-items: center;
                width: 100%;
                box-sizing: border-box;
                gap: 6px;
                padding: 0 var(--lotus-spacing-tight);
                background: var(--lotus-color-bg-1);
                border: var(--lotus-border-width-control) solid var(--lotus-color-border);
                border-radius: var(--lotus-border-radius-small);
                cursor: pointer;
                transition: border-color 0.2s ease;
            }

            .lotus-select-open .lotus-select-trigger,
            .lotus-select-trigger:hover {
                border-color: var(--lotus-color-primary);
            }

            .lotus-select-borderless .lotus-select-trigger {
                border-color: transparent;
                background: transparent;
            }

            .lotus-select-disabled .lotus-select-trigger {
                background: var(--lotus-color-disabled-bg);
                cursor: not-allowed;
                border-color: var(--lotus-color-border);
            }

            .lotus-select-status-warning .lotus-select-trigger {
                border-color: var(--lotus-color-warning);
            }

            .lotus-select-status-error .lotus-select-trigger {
                border-color: var(--lotus-color-danger);
            }

            .lotus-select-size-large .lotus-select-trigger { height: var(--lotus-height-control-large); font-size: var(--lotus-font-body-size); }
            .lotus-select-size-default .lotus-select-trigger { height: var(--lotus-height-control-default); font-size: var(--lotus-font-body-size); }
            .lotus-select-size-small .lotus-select-trigger { height: var(--lotus-height-control-small); font-size: var(--lotus-font-label-size); }

            .lotus-select-multiple .lotus-select-trigger {
                height: auto;
                min-height: var(--lotus-height-control-default);
                padding: 4px var(--lotus-spacing-tight);
            }

            .lotus-select-value,
            .lotus-select-placeholder {
                flex: 1;
                min-width: 0;
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
                color: var(--lotus-color-text-0);
            }

            .lotus-select-placeholder {
                color: var(--lotus-color-text-3);
            }

            .lotus-select-disabled .lotus-select-value,
            .lotus-select-disabled .lotus-select-placeholder {
                color: var(--lotus-color-disabled-text);
            }

            .lotus-select-prefix,
            .lotus-select-suffix {
                display: inline-flex;
                align-items: center;
                color: var(--lotus-color-text-2);
                flex-shrink: 0;
            }

            .lotus-select-arrow {
                display: inline-flex;
                align-items: center;
                color: var(--lotus-color-text-2);
                flex-shrink: 0;
                font-size: 12px;
                transition: transform 0.2s ease;
            }

            .lotus-select-open .lotus-select-arrow {
                transform: rotate(180deg);
            }

            .lotus-select-clear {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                color: var(--lotus-color-text-2);
                cursor: pointer;
                flex-shrink: 0;
            }

            .lotus-select-clear:hover {
                color: var(--lotus-color-text-0);
            }

            .lotus-select-tags {
                display: flex;
                flex: 1;
                flex-wrap: wrap;
                gap: 4px;
                min-width: 0;
            }

            .lotus-select-tag {
                display: inline-flex;
                align-items: center;
                gap: 4px;
                padding: 2px 6px;
                background: var(--lotus-color-fill-0);
                border-radius: var(--lotus-border-radius-small);
                font-size: var(--lotus-font-label-size);
                color: var(--lotus-color-text-0);
            }

            .lotus-select-tag-remove {
                display: inline-flex;
                align-items: center;
                color: var(--lotus-color-text-2);
                cursor: pointer;
                font-size: 10px;
            }

            .lotus-select-tag-remove:hover {
                color: var(--lotus-color-text-0);
            }

            .lotus-select-panel {
                display: flex;
                flex-direction: column;
                min-width: 120px;
            }

            .lotus-select-search-box {
                display: flex;
                align-items: center;
                gap: 6px;
                padding: 6px 8px;
                border-bottom: 1px solid var(--lotus-color-border);
                color: var(--lotus-color-text-2);
            }

            .lotus-select-search-input {
                flex: 1;
                border: none;
                outline: none;
                background: transparent;
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-0);
            }

            .lotus-select-trigger-input {
                flex: 1;
                min-width: 40px;
                border: none;
                outline: none;
                background: transparent;
                font-size: var(--lotus-font-body-size);
                color: var(--lotus-color-text-0);
                padding: 0;
            }

            .lotus-select-list {
                list-style: none;
                margin: 0;
                padding: 4px;
                max-height: 270px;
                overflow-y: auto;
                min-width: 120px;
            }

            .lotus-select-list-virtual {
                max-height: none;
            }

            .lotus-select-empty {
                padding: 6px 8px;
                color: var(--lotus-color-text-3);
                font-size: var(--lotus-font-body-size);
            }

            .lotus-select-group-label {
                padding: 6px 8px 2px;
                color: var(--lotus-color-text-3);
                font-size: var(--lotus-font-label-size);
                font-weight: var(--lotus-font-weight-semibold);
                pointer-events: none;
            }

            .lotus-select-tag-rest {
                color: var(--lotus-color-text-2);
                cursor: default;
            }

            .lotus-select-rest-popover {
                display: flex;
                flex-direction: column;
                gap: 4px;
                padding: 4px;
            }

            .lotus-select-outer-slot,
            .lotus-select-inner-slot {
                padding: 6px 8px;
                border-bottom: 1px solid var(--lotus-color-border);
            }

            .lotus-select-inset-label {
                flex-shrink: 0;
                color: var(--lotus-color-text-2);
                font-size: var(--lotus-font-body-size);
            }

            .lotus-select-trigger-ellipsis .lotus-select-value,
            .lotus-select-trigger-ellipsis .lotus-select-tags {
                flex-wrap: nowrap;
                overflow: hidden;
            }

            .lotus-select-loading {
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 16px 8px;
                color: var(--lotus-color-text-2);
                animation: lotus-select-spin 1s linear infinite;
            }

            @keyframes lotus-select-spin {
                to { transform: rotate(360deg); }
            }

        </style>
    </>
}
