import { TreeSelectFilterFieldDemo } from '../../docs/src/demos/input/tree-select/filter-field.tsrx';
import { TreeSelectLabelSearchDemo } from '../../docs/src/demos/input/tree-select/label-search.tsrx';
import { TreeSelectTriggerSearchDemo } from '../../docs/src/demos/input/tree-select/trigger-search.tsrx';
import { TreeSelectFullLabelSearchDemo } from '../../docs/src/demos/input/tree-select/full-label-search.tsrx';
import { TreeSelectFullLabelIconDemo } from '../../docs/src/demos/input/tree-select/full-label-icon.tsrx';
import { TreeSelectDoubleClickDemo } from '../../docs/src/demos/input/tree-select/double-click.tsrx';
import { TreeSelectFullLabelStableDemo } from '../../docs/src/demos/input/tree-select/full-label-stable.tsrx';
import { TreeSelectFullLabelExpandDemo } from '../../docs/src/demos/input/tree-select/full-label-expand.tsrx';
import { TreeSelectFullLabelCheckDemo } from '../../docs/src/demos/input/tree-select/full-label-check.tsrx';
import { TreeFullLabelCheckDemo } from '../../docs/src/demos/navigation/tree/full-label-check.tsrx';
import { TreeFullLabelSearchDemo } from '../../docs/src/demos/navigation/tree/full-label-search.tsrx';
import { TreeDoubleClickDemo } from '../../docs/src/demos/navigation/tree/double-click.tsrx';
import { TreeFullLabelIconDemo } from '../../docs/src/demos/navigation/tree/full-label-icon.tsrx';
import { TreeFullLabelDragDemo } from '../../docs/src/demos/navigation/tree/full-label-drag.tsrx';
import { TreeFullLabelExpandDemo } from '../../docs/src/demos/navigation/tree/full-label-expand.tsrx';
import { TreeSelectionEventsDemo } from '../../docs/src/demos/navigation/tree/selection-events.tsrx';
import { TreeIconsDemo } from '../../docs/src/demos/navigation/tree/icons.tsrx';
import { AutoCompleteOptionConfigDemo } from '../../docs/src/demos/input/auto-complete/option-config.tsrx';
import { BreadcrumbItemConfigDemo } from '../../docs/src/demos/navigation/breadcrumb/item-config.tsrx';
import { StepItemInteractionDemo } from '../../docs/src/demos/navigation/steps/item-interaction.tsrx';
import { ImperativeModalDemo } from '../../docs/src/demos/show/modal/imperative.tsrx';
import { CalendarDayBoundaryDemo } from '../../docs/src/demos/show/calendar/day-boundary.tsrx';
import { FactoryToastDemo } from '../../docs/src/demos/feedback/toast/factory.tsrx';
import { OverPositionDemo } from '../../docs/src/demos/show/tooltip/over.tsrx';
import { FloatingFollowDemo } from '../../docs/src/demos/show/tooltip/follow.tsrx';
import { ContainerUserGuideDemo } from '../../docs/src/demos/show/user-guide/container.tsrx';
import { UserGuideLifecycleDemo } from '../../docs/src/demos/show/user-guide/lifecycle.tsrx';
import { FormBoundFieldsDemo } from '../../docs/src/demos/input/form/bound-fields.tsrx';
import { FormComplexFieldsDemo } from '../../docs/src/demos/input/form/complex-fields.tsrx';
import { FormHelpersDemo } from '../../docs/src/demos/input/form/helpers.tsrx';
import { UploadFileCardDemo } from '../../docs/src/demos/input/upload/file-card.tsrx';
import { TabsTabButtonDemo } from '../../docs/src/demos/navigation/tabs/tab-button.tsrx';
import { AiPlanDemo } from '../../docs/src/demos/show/ai-chat-dialogue/plan.tsrx';
import { AiStepDemo } from '../../docs/src/demos/show/ai-chat-dialogue/step.tsrx';
import { AiAnnotationDemo } from '../../docs/src/demos/show/ai-chat-dialogue/annotation.tsrx';
import { AiReasoningAnnotationDemo } from '../../docs/src/demos/show/ai-chat-dialogue/reasoning-annotation.tsrx';
import { FeedbackBasicDemo } from '../../docs/src/demos/feedback/feedback/basic.tsrx';
import { FeedbackTextDemo } from '../../docs/src/demos/feedback/feedback/text.tsrx';
import { FeedbackRadioDemo } from '../../docs/src/demos/feedback/feedback/radio.tsrx';
import { FeedbackCheckboxDemo } from '../../docs/src/demos/feedback/feedback/checkbox.tsrx';
import { FeedbackCustomDemo } from '../../docs/src/demos/feedback/feedback/custom.tsrx';
import { FeedbackModalDemo } from '../../docs/src/demos/feedback/feedback/modal.tsrx';
import { FeedbackThanksDemo } from '../../docs/src/demos/feedback/feedback/thanks.tsrx';
import { InputGroupDemo } from '../../docs/src/demos/input/input/input-group.tsrx';
import { SplitButtonGroupDemo } from '../../docs/src/demos/basic/button/split-group.tsrx';
import { FloatButtonGroupDemo } from '../../docs/src/demos/basic/float-button/group.tsrx';
import { track, effect, type Tracked } from 'ripple';
import { ConfigureComponentsDemo } from '../../docs/src/demos/show/ai-chat-input/configure-components.tsrx';
import { ReasoningComponentDemo } from '../../docs/src/demos/show/ai-chat-dialogue/reasoning-component.tsrx';
import { CodeItemComponentDemo } from '../../docs/src/demos/show/sidebar/code-item-component.tsrx';
import { Button, ButtonGroup, IconButton, FloatButton, Resizable, Progress, Spin, Banner, Steps, Pagination, Popconfirm, BackTop, Anchor, AnchorLink, Toast, Notification, Tree, Badge, Card, CardMeta, CardGroup, Empty, Descriptions, DescriptionsItem, Collapse, CollapsePanel, Collapsible, TagGroup, SplitTagGroup, List, ListItem, Timeline, TimelineItem, Image, ImagePreview, Carousel, Modal, SideSheet, Calendar, OverflowList, ScrollList, ScrollItem, Highlight, Cropper, UserGuide, Divider, Space, Row, Col, Switch, Tag, Tabs, TabPane, Avatar, AvatarGroup, Layout, Header, Content, Footer, Sider, Tooltip, Popover, Breadcrumb, Skeleton, SkeletonAvatar, SkeletonImage, SkeletonTitle, SkeletonButton, SkeletonParagraph, Nav, NavHeader, NavItem, NavSub, NavFooter, Dropdown, DropdownMenu, DropdownItem, DropdownTitle, DropdownDivider, TypographyTitle, TypographyText, TypographyParagraph, TypographyNumeral, Input, TextArea, Checkbox, CheckboxGroup, Radio, RadioGroup, InputNumber, Select, SelectOption, SelectOptGroup, Cascader, TreeSelect, AutoComplete, TimePicker, DatePicker, Slider, Rating, ColorPicker, type ColorValue, Transfer, Upload, type FileItem, type CustomRequestArgs, type UploadApi, TagInput, PinCode, Table, type ColumnDef, Form, Field, Slot, ArrayField, ConfigProvider, ConfigContext, type BreakpointScreens, zhCN, enUS, CodeHighlight, MarkdownRender, JsonViewer, Chat, type ChatMessage, type ChatApi, AudioPlayer, VideoPlayer, Lottie, type AnimationItem, DragMove, HotKeys, ResizeGroup, ResizeItem, ResizeHandler, Sidebar, SidebarMCPConfigure, type SidebarMCPOption, SidebarAnnotation, type SidebarAnnotationGroup, AiChatDialogue, type AiChatMessage as AiDialogueMessage, streamingResponseToMessage, type AiChatDialogueApi, AiChatInput, type AiChatInputApi, type AiInputMessageContent, Chart } from '@lotus/ripple';
import { IllustrationNoContent, IllustrationNoContentDark, IllustrationNotFound, IllustrationNoAccess } from '@lotus/illustrations';
import type { SelectOptionData, SelectOptionListEntry, FormApi, FieldRenderProps, ArrayFieldRenderProps, CropperApi, InputApi, TextAreaApi, CheckboxApi, InputNumberApi, RadioApi, PinCodeApi, RatingApi, TransferDataSource } from '@lotus/ripple';
import { IconClose, IconPlus, IconMinus, IconSearch, IconSetting, IconTickCircle, IconAiBellLevel3, IconLotusLogo, IconLoading } from '@lotus/icons';
import { IconTag as IconTagLab, IconTable, IconAvatar as IconAvatarLab } from '@lotus/icons-lab';
import type { TagColor, TabItem, AvatarGroupItem, NavItemInput, TreeNodeData, CascaderNodeData } from '@lotus/ripple';

const tagColors: TagColor[] = ['blue', 'red', 'green', 'orange', 'purple', 'cyan', 'grey', 'white'];

const cascaderRegionData: CascaderNodeData[] = [
    {
        value: 'zhejiang',
        label: '浙江',
        children: [
            {
                value: 'hangzhou',
                label: '杭州',
                children: [
                    { value: 'xihu', label: '西湖区' },
                    { value: 'binjiang', label: '滨江区' },
                ],
            },
            { value: 'ningbo', label: '宁波', children: [{ value: 'yinzhou', label: '鄞州区' }] },
        ],
    },
    {
        value: 'jiangsu',
        label: '江苏',
        children: [
            { value: 'nanjing', label: '南京', children: [{ value: 'xuanwu', label: '玄武区' }] },
            { value: 'suzhou', label: '苏州', children: [{ value: 'gusu', label: '姑苏区' }] },
        ],
    },
    { value: 'shanghai', label: '上海', disabled: true, children: [{ value: 'pudong', label: '浦东新区' }] },
];

const cascaderVirtualizeData: CascaderNodeData[] = [
    {
        value: 'province-1',
        label: '省份 1（10000 个子节点）',
        children: Array.from({ length: 10000 }, (_, i) => ({ value: `city-${i}`, label: `城市 ${i}` })),
    },
];

const cascaderLazyData: CascaderNodeData[] = [
    { value: 'fruit', label: '水果', isLeaf: false },
    { value: 'vegetable', label: '蔬菜', isLeaf: false },
];

const cascaderKeyMapsData = [
    { val: 'zhejiang', name: '浙江', items: [{ val: 'hangzhou', name: '杭州' }, { val: 'ningbo', name: '宁波' }] },
    { val: 'jiangsu', name: '江苏', items: [{ val: 'nanjing', name: '南京' }] },
];

const treeSelectLazyData: TreeNodeData[] = [
    { key: 'fruit', label: '水果', isLeaf: false },
    { key: 'vegetable', label: '蔬菜', isLeaf: false },
];

const treeSelectVirtualizeData: TreeNodeData[] = [
    {
        key: 'root',
        label: '根节点（10000 个子节点）',
        children: Array.from({ length: 10000 }, (_, i) => ({ key: `node-${i}`, label: `节点 ${i}` })),
    },
];

const autoCompleteAllCities = ['北京', '上海', '广州', '深圳', '杭州', '南京', '成都', '武汉', '西安', '苏州'];

// Cropper 演示用同源 SVG data URI：跨域图片会污染 canvas，getImageData/toDataURL 会被浏览器拒绝
// （SecurityError: The canvas has been tainted by cross-origin data），改用同源资源规避。
const CROPPER_DEMO_SRC =
    'data:image/svg+xml;base64,' +
    btoa(
        unescape(
            encodeURIComponent(
                '<svg xmlns="http://www.w3.org/2000/svg" width="800" height="600">' +
                    '<rect width="800" height="600" fill="#eef2ff"/>' +
                    '<circle cx="250" cy="300" r="180" fill="#60a5fa"/>' +
                    '<rect x="450" y="120" width="280" height="360" fill="#f472b6"/>' +
                    '<text x="400" y="580" font-size="28" text-anchor="middle" fill="#1e293b">lotus cropper demo</text>' +
                    '</svg>',
            ),
        ),
    );

const businessLineOptions: SelectOptionData[] = [
    { value: 'douyin', label: '抖音' },
    { value: 'ulikecam', label: '轻颜相机' },
    { value: 'jianying', label: '剪映', disabled: true },
    { value: 'xigua', label: '西瓜视频' },
];

const genderOptions: SelectOptionData[] = [
    { value: 'male', label: '男' },
    { value: 'female', label: '女' },
];

const largeSelectOptionList: SelectOptionData[] = Array.from({ length: 10000 }, (_, i) => ({
    value: `option-${i}`,
    label: `选项 ${i}`,
}));

const groupedSelectOptionList: SelectOptionListEntry[] = [
    { label: '短视频', options: [{ value: 'douyin', label: '抖音' }, { value: 'xigua', label: '西瓜视频' }] },
    { label: '影像工具', options: [{ value: 'ulikecam', label: '轻颜相机' }, { value: 'jianying', label: '剪映', disabled: true }] },
];

/** 固定尺寸的 SVG 图片，预览缩放断言不依赖网络与真实图片尺寸。 */
function svgImage(width: number, height: number, color: string, text: string): string {
    const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}"><rect width="100%" height="100%" fill="${color}"/><text x="50%" y="50%" fill="#fff" font-size="48" text-anchor="middle">${text}</text></svg>`;
    return `data:image/svg+xml,${encodeURIComponent(svg)}`;
}

function DemoMdLink({ href, children }: { href?: string; children?: any }) @{
    <a class="demo-md-custom-link" href={href} data-custom="1">{children}</a>
}

function DemoMdCode({ className, children }: { className?: string; children?: any }) @{
    <code class="demo-md-custom-code" data-lang={className ?? ''}>{children}</code>
}

function lineTabList(): TabItem[] {
    return [
        { itemKey: '1', tab: '标签一', render: () => <div>内容一</div> },
        { itemKey: '2', tab: '标签二', render: () => <div>内容二</div> },
        { itemKey: '3', tab: '禁用标签', disabled: true, render: () => <div>不可达</div> },
        { itemKey: '4', tab: '标签四', render: () => <div>内容四</div> },
    ];
}

function closableTabList(): TabItem[] {
    return [
        { itemKey: 'a', tab: '可关闭 A', closable: true, render: () => <div>面板 A</div> },
        { itemKey: 'b', tab: '可关闭 B', closable: true, render: () => <div>面板 B</div> },
    ];
}

function manyTabList(count: number): TabItem[] {
    return Array.from({ length: count }, (_v, i) => ({
        itemKey: `many-${i}`,
        tab: `标签 ${i + 1}`,
        render: () => <div>面板 {i + 1} 内容</div>,
    }));
}

const treeDemoData: TreeNodeData[] = [
    {
        key: 'dept-1',
        label: '研发部',
        children: [
            {
                key: 'dept-1-1',
                label: '前端组',
                children: [
                    { key: 'dept-1-1-1', label: '张三' },
                    { key: 'dept-1-1-2', label: '李四' },
                ],
            },
            {
                key: 'dept-1-2',
                label: '后端组',
                children: [
                    { key: 'dept-1-2-1', label: '王五' },
                    { key: 'dept-1-2-2', label: '赵六', disabled: true },
                ],
            },
        ],
    },
    {
        key: 'dept-2',
        label: '产品部',
        children: [
            { key: 'dept-2-1', label: '刘七' },
            { key: 'dept-2-2', label: '陈八' },
        ],
    },
];

const treeKeyMapsData = [
    { id: 'km-1', name: '研发部', items: [{ id: 'km-1-1', name: '前端组' }, { id: 'km-1-2', name: '后端组' }] },
    { id: 'km-2', name: '产品部', items: [{ id: 'km-2-1', name: '刘七' }] },
];

const treeDragData: TreeNodeData[] = [
    { key: 'drag-1', label: '拖拽节点 1' },
    { key: 'drag-2', label: '拖拽节点 2' },
    { key: 'drag-3', label: '拖拽节点 3' },
];

const treeVirtualData: TreeNodeData[] = Array.from({ length: 1000 }, (_v, i) => ({ key: `virtual-${i}`, label: `虚拟节点 ${i + 1}` }));

const treeLazyControlledData: TreeNodeData[] = [
    { key: 'lazy-ctrl-1', label: '受控懒加载节点 1' },
    { key: 'lazy-ctrl-2', label: '受控懒加载节点 2' },
];

const transferListData = [
    { key: 'a1', label: '苹果' },
    { key: 'a2', label: '香蕉' },
    { key: 'a3', label: '樱桃' },
    { key: 'a4', label: '榴莲' },
    { key: 'a5', label: '芒果', disabled: true },
];

const transferGroupData = [
    { title: '水果', children: [{ key: 'g1', label: '苹果' }, { key: 'g2', label: '香蕉' }] },
    { title: '蔬菜', children: [{ key: 'g3', label: '西红柿' }, { key: 'g4', label: '黄瓜', disabled: true }] },
];

const transferManyData = Array.from({ length: 60 }, (_v, i) => ({ key: `m${i}`, label: `选项 ${i + 1}` }));

const transferControlledData = [
    { key: 'c1', label: '选项 A' },
    { key: 'c2', label: '选项 B' },
    { key: 'c3', label: '选项 C' },
];

const chartCategoryData = [
    { category: '一月', value: 38 },
    { category: '二月', value: 52 },
    { category: '三月', value: 61 },
    { category: '四月', value: 45 },
    { category: '五月', value: 70 },
];

const chartFunnelData = [
    { category: '访问', value: 1000 },
    { category: '注册', value: 620 },
    { category: '下单', value: 280 },
    { category: '支付', value: 120 },
];

const chartRadarData = [
    { category: '速度', value: 80, series: 'A' },
    { category: '力量', value: 65, series: 'A' },
    { category: '防御', value: 70, series: 'A' },
    { category: '敏捷', value: 90, series: 'A' },
    { category: '速度', value: 60, series: 'B' },
    { category: '力量', value: 85, series: 'B' },
    { category: '防御', value: 55, series: 'B' },
    { category: '敏捷', value: 70, series: 'B' },
];

function loadTreeChildren(node: TreeNodeData): Promise<TreeNodeData[]> {
    return new Promise((resolve) => {
        setTimeout(() => {
            resolve([
                { key: `${node.key}-c1`, label: `${node.label} 子节点 1` },
                { key: `${node.key}-c2`, label: `${node.label} 子节点 2`, isLeaf: false },
            ]);
        }, 600);
    });
}

// 模拟上传：无真实后端时用定时器伪造进度事件，演示 customRequest 完全接管
// 网络 IO 的能力（不发起真实 XHR）。
function mockUploadRequest(args: CustomRequestArgs) {
    let percent = 0;
    const timer = setInterval(() => {
        percent += 20;
        if (percent >= 100) {
            clearInterval(timer);
            args.onProgress(100);
            args.onSuccess({ url: `https://example.com/${args.fileName}` });
            return;
        }
        args.onProgress(percent);
    }, 200);
}

// Field 的 Comp 收到统一的 { value, disabled, onChange, onBlur, 'aria-label' }，
// 由这几个桥接组件把它接到具体输入组件各自的 props 形状上（Input 是
// onChange(value, event)，InputNumber/Select 是 onChange(value)）。
// FieldRenderProps 的 value/disabled/validating 是 Tracked：直接透传给 lotus 控件，或在模板/track 中读 .value
function FormValidatingIcon({ validating }: { validating: Tracked<boolean> }) @{
    @if (validating.value) {
        <IconLoading />
    }
}

function FormUsernameInput({ id, value, disabled, validating, onChange, onBlur, 'aria-label': ariaLabel }: FieldRenderProps) {
    return (
        <Input
            id={id}
            value={track<string>(() => value.value ?? '')}
            disabled={disabled}
            suffix={<FormValidatingIcon validating={validating} />}
            onChange={(v) => onChange(v)}
            onBlur={onBlur}
            aria-label={ariaLabel}
            placeholder="请输入用户名"
        />
    );
}

function FormAgeInput({ id, value, disabled, onChange, onBlur, 'aria-label': ariaLabel }: FieldRenderProps) {
    return (
        <InputNumber
            id={id}
            value={value}
            disabled={disabled}
            onChange={(v) => onChange(v)}
            onBlur={onBlur}
            aria-label={ariaLabel}
            placeholder="请输入年龄"
        />
    );
}

function FormContactNameInput({ id, value, disabled, onChange, onBlur, 'aria-label': ariaLabel }: FieldRenderProps) {
    return (
        <Input
            id={id}
            value={track<string>(() => value.value ?? '')}
            disabled={disabled}
            onChange={(v) => onChange(v)}
            onBlur={onBlur}
            aria-label={ariaLabel}
            placeholder="联系人姓名"
        />
    );
}

function FormScrollAgeInput({ id, value, disabled, onChange, onBlur, 'aria-label': ariaLabel }: FieldRenderProps) {
    return (
        <InputNumber
            id={id}
            value={value}
            disabled={disabled}
            onChange={(v) => onChange(v)}
            onBlur={onBlur}
            aria-label={ariaLabel}
            placeholder="滚动定位年龄示例"
        />
    );
}

function ConfigProviderBreakpointWatcher() @{
    const configTracked = ConfigContext.get();
    const screens = track<BreakpointScreens | null>(null);

    effect(() => {
        const onBreakpoint = configTracked?.value.onBreakpoint;
        if (!onBreakpoint) return;
        return onBreakpoint((next) => { screens.value = next; });
    });

    <div style={{ padding: '16px', border: '1px solid var(--lotus-color-border)', borderRadius: 'var(--lotus-border-radius-medium)' }} aria-label="ConfigProvider responsive 示例">
        <TypographyText type="secondary">缩放浏览器窗口查看当前命中的断点：</TypographyText>
        <pre aria-label="ConfigProvider responsive 断点状态" style={{ margin: '8px 0 0' }}>{JSON.stringify(screens.value)}</pre>
    </div>
}

function FormContactsArrayFieldContent({ arrayFields, add, addWithInitValue }: ArrayFieldRenderProps) @{
    <Space vertical align="start" style={{ width: '100%', gap: '8px' }}>
        @for (const item of arrayFields.value; key item.key) {
            <Space>
                <Field field={item.field} noLabel Comp={FormContactNameInput} />
                <Button onClick={item.remove}>删除</Button>
            </Space>
        }
        <Space>
            <Button onClick={() => add()}>新增联系人</Button>
            <Button onClick={() => addWithInitValue('预填联系人')}>新增并预填</Button>
        </Space>
    </Space>
}

function FormBusinessLineSelect({ value, disabled, onChange, onBlur, 'aria-label': ariaLabel }: FieldRenderProps) {
    return (
        <Select
            optionList={businessLineOptions}
            value={value}
            disabled={disabled}
            onChange={(v) => onChange(v)}
            onBlur={onBlur}
            aria-label={ariaLabel}
            placeholder="请选择业务线"
        />
    );
}

// 表单联动 demo：Semi 官方模式是"监听 Field 的 onChange，用 formApi.setValue 改另一个
// 字段"（Semi 没有专门的联动 API），此处用 Form 级别的 onValueChange 回调实现（在
// App 组件内部，能访问 formApi 闭包），比在具体 Field 桥接组件里访问闭包更符合
// Field 桥接函数应保持"纯粹转发 FieldRenderProps"的既有设计。
function FormGenderSelect({ value, disabled, onChange, onBlur, 'aria-label': ariaLabel }: FieldRenderProps) {
    return (
        <Select
            optionList={genderOptions}
            value={value}
            disabled={disabled}
            onChange={(v) => onChange(v)}
            onBlur={onBlur}
            aria-label={ariaLabel}
            placeholder="请选择性别"
        />
    );
}

function FormNoteInput({ id, value, disabled, onChange, onBlur, 'aria-label': ariaLabel }: FieldRenderProps) {
    return (
        <Input
            id={id}
            value={track<string>(() => value.value ?? '')}
            disabled={disabled}
            onChange={(v) => onChange(v)}
            onBlur={onBlur}
            aria-label={ariaLabel}
            placeholder="选择性别后自动填充"
        />
    );
}

function FormAgreeCheckbox({ value, disabled, onChange, 'aria-label': ariaLabel }: FieldRenderProps) {
    return (
        <Checkbox
            checked={track(() => !!value.value)}
            disabled={disabled}
            onChange={(checked) => onChange(checked)}
            aria-label={ariaLabel}
        >
            我同意用户协议
        </Checkbox>
    );
}

export function App() @{
    const inputControlledValue = track<string>('受控初始值');
    const inputExternalControlledValue = track<string>('初始值');
    let inputImperativeApi: InputApi | null = null;
    let inputNumberImperativeApi: InputNumberApi | null = null;
    const inputNumberEventLog = track<string>('');
    let textAreaImperativeApi: TextAreaApi | null = null;
    let checkboxImperativeApi: CheckboxApi | null = null;
    const checkboxHoverLog = track<string>('');
    let radioImperativeApi: RadioApi | null = null;
    const textAreaControlledValue = track<string>('初始内容');
    const switchControlledChecked = track<boolean>(false);
    const progressPercent = track<number>(30);
    const buttonMouseEventLog = track<string>('');
    const motionProgressPercent = track<number>(30);
    const spinSpinning = track<boolean>(true);
    const stepsCurrent = track<number>(1);
    const stepsNavCurrent = track<number>(0);
    const paginationCurrentPage = track<number>(3);
    const paginationPageSize = track<number>(10);
    const checkboxControlledChecked = track<boolean>(false);
    const collapseControlledActiveKey = track<string[]>([]);
    const collapsibleOpen = track<boolean>(false);
    const collapsibleLazyOpen = track<boolean>(false);
    const tagCloseLog = track<string>('');
    const tagGroupCloseLog = track<string>('');
    const jsonViewerEditableValue = track<any>({ name: 'lotus', version: '1.0.0', active: true, count: 42 });
    const carouselControlledIndex = track<number>(0);
    const carouselMounted = track<boolean>(true);
    const modalBasicVisible = track<boolean>(false);
    const modalCustomFooterVisible = track<boolean>(false);
    const modalAsyncVisible = track<boolean>(false);
    const modalControlledVisible = track<boolean>(false);
    const modalFullScreenVisible = track<boolean>(false);
    const modalCenteredVisible = track<boolean>(false);
    const modalNoMaskCloseVisible = track<boolean>(false);
    const modalIconVisible = track<boolean>(false);
    const modalNoMotionVisible = track<boolean>(false);
    const modalKeepDomVisible = track<boolean>(false);
    const modalPopupContainerVisible = track<boolean>(false);
    const modalPopupContainerNode = track<HTMLDivElement | null>(null);
    const modalButtonPropsVisible = track<boolean>(false);
    const modalAfterCloseLog = track<string>('');
    const sideSheetRightVisible = track<boolean>(false);
    const sideSheetLeftVisible = track<boolean>(false);
    const sideSheetTopVisible = track<boolean>(false);
    const sideSheetBottomVisible = track<boolean>(false);
    const sideSheetKeepDomVisible = track<boolean>(false);
    const sideSheetNoMaskCloseVisible = track<boolean>(false);
    const sideSheetCloseIconVisible = track<boolean>(false);
    const sideSheetPopupContainerVisible = track<boolean>(false);
    const sideSheetPopupContainerNode = track<HTMLDivElement | null>(null);
    const sideSheetVerticalWidthVisible = track<boolean>(false);
    const sideSheetAfterVisibleChangeLog = track<string>('');
    const calendarWeekAnchor = track<Date>(new Date(2026, 0, 15));
    const calendarMonthAnchor = track<Date>(new Date(2026, 0, 15));
    const calendarClickLog = track<string>('');
    const calendarMoreClickLog = track<string>('');
    const calendarCloseLog = track<string>('');
    const scrollHourIndex = track<number>(3);
    const scrollMinuteIndex = track<number>(0);
    const scrollControlledIndex = track<number>(2);
    const checkboxGroupControlledValue = track<Array<string | number>>(['A']);
    const radioControlledChecked = track<boolean>(false);
    const radioGroupControlledValue = track<string | number>('A');
    const inputNumberControlledValue = track<number>(0);
    const selectControlledValue = track<string>('douyin');
    const selectEventLog = track<string>('');
    const selectMultipleMaxValue = track<Array<string | number>>([]);
    const selectLoading = track<boolean>(false);
    const selectChangeWithObjectLog = track<string>('');
    const cascaderControlledValue = track<Array<string | number>>(['zhejiang', 'hangzhou', 'xihu']);
    const cascaderMultipleValue = track<Array<Array<string | number>>>([]);
    const cascaderChangeLog = track<string>('');
    const cascaderMaxValue = track<Array<Array<string | number>>>([]);
    const cascaderExceedLog = track<string>('');
    const cascaderLazyTreeData = track<CascaderNodeData[]>(cascaderLazyData);
    const treeSelectControlledValue = track<string>('dept-1-1-1');
    const treeSelectChangeLog = track<string>('');
    const treeSelectLazyTreeData = track<TreeNodeData[]>(treeSelectLazyData);
    const treeSelectFocusBlurLog = track<string>('');
    const treeUnRelatedLog = track<string>('');
    const treeDisableStrictlyLog = track<string>('');
    const treeDirectoryLog = track<string>('');
    const treeDragLog = track<string>('');
    const treeChangeWithObjectLog = track<string>('');
    const treeLoadedKeysControlled = track<string[]>([]);
    const autoCompleteSearchResult = track<string[]>(autoCompleteAllCities);
    const autoCompleteChangeLog = track<string>('');
    const autoCompleteControlledValue = track<string>('北京');
    const autoCompleteLoading = track<boolean>(false);
    const autoCompleteLoadingResult = track<string[]>([]);
    const autoCompleteAdvancedLog = track<string>('');
    const timePickerChangeLog = track<string>('');
    const timePickerRangeChangeLog = track<string>('');
    const timePickerControlledValue = track<Date | null>(null);
    const timePickerFocusBlurLog = track<string>('');
    const timePickerTimeZoneLog = track<string>('');
    const timePickerDateFirstLog = track<string>('');
    const datePickerChangeLog = track<string>('');
    const datePickerRangeChangeLog = track<string>('');
    const datePickerControlledValue = track<Date | null>(new Date(2024, 2, 5));
    const datePickerConfirmLog = track<string>('');
    const datePickerAutoSwitchLog = track<string>('');
    const datePickerTimeZoneLog = track<string>('');
    const datePickerOffsetLog = track<string>('');
    const datePickerDateFirstLog = track<string>('');
    const datePickerFocusLog = track<string>('');
    const sliderChangeLog = track<string>('');
    const sliderRangeChangeLog = track<string>('');
    const sliderControlledValue = track<number>(30);
    const ratingChangeLog = track<string>('');
    const ratingHalfChangeLog = track<string>('');
    const ratingControlledValue = track<number>(3);
    const ratingFocusLog = track<string>('');
    const ratingClickLog = track<string>('');
    let ratingApiRef: RatingApi | null = null;
    const colorPickerChangeLog = track<string>('');
    const colorPickerNoAlphaValue = track<ColorValue>({
        hsva: { h: 200, s: 80, v: 90, a: 1 },
        rgba: { r: 46, g: 184, b: 230, a: 1 },
        hex: '#2eb8e6',
    });
    const transferValue = track<Array<string | number>>(['a1', 'a3']);
    const transferGroupValue = track<Array<string | number>>([]);
    const transferTreeValue = track<Array<string | number>>([]);
    const transferControlledValue = track<Array<string | number>>(['c1']);
    const uploadFileList = track<FileItem[]>([]);
    const uploadDragFileList = track<FileItem[]>([]);
    const uploadPictureFileList = track<FileItem[]>([]);
    const uploadChangeLog = track<string>('');
    const uploadAdvancedFileList = track<FileItem[]>([]);
    const uploadAdvancedLog = track<string>('');
    const uploadCustomFileList = track<FileItem[]>([
        { uid: 'custom-1', name: 'report.pdf', size: 20480, status: 'success', percent: 100 },
    ]);
    const uploadPicRenderFileList = track<FileItem[]>([]);
    const uploadCropFileList = track<FileItem[]>([]);
    const uploadCropLog = track<string>('');
    const tagInputValue = track<string[]>(['苹果', '香蕉']);
    const tagInputChangeLog = track<string>('');
    const tagInputFoldValue = track<string[]>(['tag1', 'tag2', 'tag3', 'tag4', 'tag5', 'tag6']);
    const tagInputDragValue = track<string[]>(['red', 'green', 'blue', 'yellow']);
    const tagInputControlledValue = track<string[]>(['a', 'b']);
    const tagInputMaxLengthExceedLog = track<string>('');
    const tagInputKeyDownLog = track<string>('');
    const tagInputFocusBlurLog = track<string>('');
    const pinCodeChangeLog = track<string>('');
    const pinCodeCompleteLog = track<string>('');
    const pinCodeControlledValue = track<string>('123');
    const pinCodeDynamicFormat = track<'number' | 'mixed'>('number');
    let pinCodeApiRef: PinCodeApi | null = null;
    const iconButtonDynamicDisabled = track<boolean>(true);
    const iconButtonDynamicClickLog = track<string>('');
    const floatButtonDynamicDisabled = track<boolean>(true);
    const floatButtonDynamicClickLog = track<string>('');

    interface TablePerson {
        key: string;
        name: string;
        age: number;
        city: string;
        dept: string;
        children?: TablePerson[];
    }
    const tableBasicColumns: ColumnDef<TablePerson>[] = [
        { title: '姓名', dataIndex: 'name', key: 'name' },
        { title: '年龄', dataIndex: 'age', key: 'age', sorter: (a, b) => a.age - b.age },
        {
            title: '城市',
            dataIndex: 'city',
            key: 'city',
            filters: [
                { text: '北京', value: '北京' },
                { text: '上海', value: '上海' },
                { text: '深圳', value: '深圳' },
            ],
            onFilter: (value, record) => record.city === value,
        },
    ];
    const tableBasicData: TablePerson[] = [
        { key: '1', name: '张三', age: 32, city: '北京', dept: '研发' },
        { key: '2', name: '李四', age: 28, city: '上海', dept: '产品' },
        { key: '3', name: '王五', age: 45, city: '深圳', dept: '研发' },
        { key: '4', name: '赵六', age: 24, city: '北京', dept: '设计' },
        { key: '5', name: '孙七', age: 36, city: '上海', dept: '运营' },
    ];

    const tableChangeLog = track<string>('');
    const tableSelectedKeys = track<Array<string | number>>([]);

    const tableVirtualizeData: TablePerson[] = Array.from({ length: 10000 }, (_, i) => ({
        key: String(i),
        name: `用户 ${i}`,
        age: 20 + (i % 40),
        city: ['北京', '上海', '深圳'][i % 3]!,
        dept: '研发',
    }));
    const tableVirtualizeSelectedKeys = track<Array<string | number>>([]);
    let tableVirtualListRef: { scrollTo: (offset: number) => void; scrollToItem: (index: number, align?: 'auto' | 'smart' | 'center' | 'end' | 'start') => void } | null = null;
    const tableVirtualizeOnScrollLog = track<string>('');

    const tablePageColumns: ColumnDef<TablePerson>[] = [
        { title: '姓名', dataIndex: 'name', key: 'name' },
        { title: '年龄', dataIndex: 'age', key: 'age', sorter: (a, b) => a.age - b.age },
        { title: '部门', dataIndex: 'dept', key: 'dept' },
    ];
    const tablePageData: TablePerson[] = Array.from({ length: 23 }, (_, i) => ({
        key: `p${i + 1}`,
        name: `员工${i + 1}`,
        age: 22 + (i % 20),
        city: i % 2 === 0 ? '北京' : '上海',
        dept: i % 3 === 0 ? '研发' : i % 3 === 1 ? '产品' : '设计',
    }));

    const tableTreeColumns: ColumnDef<TablePerson>[] = [
        { title: '姓名', dataIndex: 'name', key: 'name' },
        { title: '部门', dataIndex: 'dept', key: 'dept' },
    ];
    const tableTreeData: TablePerson[] = [
        {
            key: 't1',
            name: '研发中心',
            age: 0,
            city: '',
            dept: '研发',
            children: [
                { key: 't1-1', name: '前端组', age: 0, city: '', dept: '研发' },
                { key: 't1-2', name: '后端组', age: 0, city: '', dept: '研发' },
            ],
        },
        {
            key: 't2',
            name: '产品中心',
            age: 0,
            city: '',
            dept: '产品',
            children: [{ key: 't2-1', name: '产品组', age: 0, city: '', dept: '产品' }],
        },
    ];

    const tableExpandColumns: ColumnDef<TablePerson>[] = [
        { title: '姓名', dataIndex: 'name', key: 'name' },
        { title: '部门', dataIndex: 'dept', key: 'dept' },
    ];

    const tableFixedColumns: ColumnDef<TablePerson>[] = [
        { title: '姓名', dataIndex: 'name', key: 'name', fixed: 'left', width: 120 },
        { title: '年龄', dataIndex: 'age', key: 'age', width: 100 },
        { title: '城市', dataIndex: 'city', key: 'city', width: 120 },
        { title: '部门', dataIndex: 'dept', key: 'dept', width: 120 },
        { title: '操作', key: 'action', fixed: 'right', width: 100, render: () => <a href="javascript:void(0)">编辑</a> },
    ];

    const tableResizableColumns: ColumnDef<TablePerson>[] = [
        { title: '姓名', dataIndex: 'name', key: 'name', width: 150 },
        { title: '年龄', dataIndex: 'age', key: 'age', width: 120 },
        { title: '城市', dataIndex: 'city', key: 'city', width: 150 },
        { title: '部门', dataIndex: 'dept', key: 'dept', width: 150, resize: false },
    ];
    const tableResizeLog = track<string>('');

    const tableStickyColumns: ColumnDef<TablePerson>[] = [
        { title: '姓名', dataIndex: 'name', key: 'name' },
        { title: '年龄', dataIndex: 'age', key: 'age' },
        { title: '城市', dataIndex: 'city', key: 'city' },
        { title: '部门', dataIndex: 'dept', key: 'dept' },
    ];
    const tableStickyData: TablePerson[] = Array.from({ length: 15 }, (_, i) => ({
        key: `s${i + 1}`,
        name: `员工${i + 1}`,
        age: 22 + (i % 20),
        city: ['北京', '上海', '深圳'][i % 3]!,
        dept: i % 2 === 0 ? '研发' : '产品',
    }));

    interface TableSpanRow {
        key: string;
        dept: string;
        name: string;
        score: number;
    }
    const tableRowSpanColumns: ColumnDef<TableSpanRow>[] = [
        {
            title: '部门',
            dataIndex: 'dept',
            key: 'dept',
            render: (text: string, record: TableSpanRow, index: number) => {
                if (record.key === 'r1') return { children: text, props: { rowSpan: 2 } };
                if (record.key === 'r2') return { children: text, props: { rowSpan: 0 } };
                return text;
            },
        },
        { title: '姓名', dataIndex: 'name', key: 'name' },
        { title: '得分', dataIndex: 'score', key: 'score' },
    ];
    const tableRowSpanData: TableSpanRow[] = [
        { key: 'r1', dept: '研发', name: '张三', score: 88 },
        { key: 'r2', dept: '研发', name: '李四', score: 92 },
        { key: 'r3', dept: '产品', name: '王五', score: 76 },
    ];

    const tableGroupColumns: ColumnDef<TablePerson>[] = [
        { title: '姓名', dataIndex: 'name', key: 'name' },
        { title: '年龄', dataIndex: 'age', key: 'age' },
        { title: '城市', dataIndex: 'city', key: 'city' },
    ];
    const tableGroupData: TablePerson[] = [
        { key: 'g1', name: '张三', age: 32, city: '北京', dept: '研发' },
        { key: 'g2', name: '李四', age: 28, city: '上海', dept: '产品' },
        { key: 'g3', name: '王五', age: 45, city: '北京', dept: '研发' },
        { key: 'g4', name: '赵六', age: 24, city: '深圳', dept: '设计' },
        { key: 'g5', name: '孙七', age: 36, city: '上海', dept: '运营' },
    ];

    // groupBy + 分页组合：分页按打平后的整体顺序切（对齐 Semi 真实行为，不是
    // "每组独立占若干整页"），验证组标题只在该组至少有一条数据落在本页时才出现。
    const tableGroupPageData: TablePerson[] = Array.from({ length: 12 }, (_, i) => ({
        key: `gp${i + 1}`,
        name: `员工${i + 1}`,
        age: 22 + i,
        city: '北京',
        dept: i < 5 ? '研发' : i < 9 ? '产品' : '设计',
    }));

    let formApiRef: FormApi | undefined;
    const formSubmitResult = track<string>('');
    let linkageFormApiRef: FormApi | undefined;
    let arrayFieldFormApiRef: FormApi | undefined;
    const arrayFieldSubmitResult = track<string>('');
    let scrollFormApiRef: FormApi | undefined;

    function handleLinkageValueChange(_values: Record<string, unknown>, changed: Record<string, unknown>) {
        if ('sex' in changed) {
            linkageFormApiRef?.setValue('note', changed.sex === 'male' ? 'Hi male' : 'Hi female!');
        }
    }
    const localeIsEnglish = track<boolean>(false);
    const localeModalVisible = track<boolean>(false);
    const localeFormApiRef = track<FormApi | undefined>(undefined);
    const configProviderThemeMode = track<'light' | 'dark' | undefined>(undefined);
    const configProviderModalVisible = track<boolean>(false);
    const configProviderDirection = track<'ltr' | 'rtl'>('ltr');
    const rtlSidebarVisible = track<boolean>(false);
    const tooltipEscCount = track(0);
    const standalonePreviewVisible = track(false);
    const imagePreviewLog = track('');
    const dropdownMenuClicked = track('');
    const popoverAfterCloseCount = track(0);
    const tooltipAfterCloseCount = track(0);
    const rtlModalVisible = track<boolean>(false);
    const rtlSideSheetVisible = track<boolean>(false);
    const rtlSidebarMode = track<'main' | 'code'>('main');
    const configProviderPopupContainerNode = track<HTMLDivElement | null>(null);
    const configProviderTimeZoneLog = track<string>('');
    const cropperResultUrl = track<string>('');
    const cropperZoom = track<number>(1);
    const chatMessages = track<ChatMessage[]>([
        { id: 'demo-1', role: 'assistant', content: '你好，我可以帮你做什么？', status: 'complete' },
        { id: 'demo-2', role: 'user', content: '介绍一下 lotus 组件库', status: 'complete' },
        { id: 'demo-3', role: 'assistant', content: 'lotus 是一套对标 Semi 的组件库。', status: 'complete' },
    ]);
    const chatHints = track<string[]>(['如何开始使用']);
    const chatSendLog = track<string>('');
    let chatApi: ChatApi | undefined;
    let chatReplyTimers: ReturnType<typeof setTimeout>[] = [];
    // 模拟助手回复：先 loading，再分段 incomplete，最后 complete（含代码块）
    function simulateChatReply(isReset = false) {
        stopChatReply(false);
        const id = `reply-${Date.now()}`;
        const patchLast = (patch: Partial<ChatMessage>) => {
            const list = chatMessages.value;
            const last = list[list.length - 1];
            if (!last || (last.role !== 'assistant')) return;
            chatMessages.value = [...list.slice(0, -1), { ...last, ...patch }];
        };
        if (!isReset) chatMessages.value = [...chatMessages.value, { id, role: 'assistant', content: '', status: 'loading' }];
        chatReplyTimers.push(setTimeout(() => patchLast({ status: 'incomplete', content: '这是回复的完整内容：\n\n```js\nconsole' }), 400));
        chatReplyTimers.push(setTimeout(() => patchLast({ status: 'complete', content: '这是回复的完整内容：\n\n```js\nconsole.log(1);\n```' }), 900));
    }
    function stopChatReply(markComplete = true) {
        chatReplyTimers.forEach(clearTimeout);
        chatReplyTimers = [];
        if (!markComplete) return;
        const list = chatMessages.value;
        const last = list[list.length - 1];
        if (last && (last.status === 'loading' || last.status === 'incomplete')) {
            chatMessages.value = [...list.slice(0, -1), { ...last, status: 'complete' }];
        }
    }
    const cropperRotate = track<number>(0);
    const cropperApiResultUrl = track<string>('');
    let cropperApiRef: CropperApi | undefined;
    const userGuideVisible = track<boolean>(false);
    let lottieInstance: AnimationItem | null = null;
    let demoUploadApi: UploadApi | undefined;
    const lottieMounted = track<boolean>(true);
    const lottieParams = track<{ path: string; name: string }>({ path: '/demo-lottie.json', name: 'first' });
    const videoPlayerMounted = track<boolean>(true);
    const hotKeyTriggerCount = track<number>(0);
    const hotKeyClickLog = track<string>('');
    const chartEventLog = track<string>('');
    const chartExportLog = track<string>('');
    const chartLoading = track<boolean>(false);
    const sidebarVisible = track<boolean>(false);
    const sidebarMode = track<'main' | 'code' | 'file'>('main');
    const sidebarBackWardLog = track<string>('');
    const sidebarCodeDetail = { key: 'code-1', name: 'demo.json', isJson: true, content: JSON.stringify({ hello: 'world', count: 3 }, null, 2) };
    const sidebarFileDetail = { key: 'file-1', name: 'readme.txt', content: '<p>这是一段可编辑的富文本内容。</p>' };
    const aiDialogueMessages = track<AiDialogueMessage[]>([
        { id: 'ai-msg-1', role: 'user', content: '帮我查一下北京今天的天气' },
        {
            id: 'ai-msg-2',
            role: 'assistant',
            status: 'completed',
            content: [
                { type: 'reasoning', summary: ['用户想查询天气，需要调用天气工具获取北京的实时数据。'] },
                { type: 'tool_call', call_id: 'call-1', name: 'get_weather', arguments: '{"city":"北京"}', status: 'completed', output: '{"temp":24,"condition":"晴"}' },
                { type: 'output_text', text: '北京今天 **24°C**，晴朗，适合出行。' },
            ],
        },
    ] as AiDialogueMessage[]);
    let aiDialogueApi: AiChatDialogueApi | undefined;
    let aiStreamState: any = null;
    const aiStreamingLog = track<string>('');
    let aiInputApi: AiChatInputApi | undefined;
    const aiInputSentLog = track<string>('');
    const aiInputGenerating = track<boolean>(false);
    const aiInputReferences = track<Array<{ id: string; name?: string; content?: string }>>([
        { id: 'ref-1', name: 'design-doc.md', content: '设计文档引用片段' },
    ]);
    const userGuideCurrent = track<number>(0);
    const userGuideLog = track<string>('');
    const userGuideModalVisible = track<boolean>(false);
    let userGuideStepAEl: HTMLElement | undefined;
    let userGuideStepBEl: HTMLElement | undefined;
    let userGuideStepCEl: HTMLElement | undefined;

    <>
    <div style={{ padding: '32px' }}>
        <Space wrap>
            @for (const color of tagColors; key color) {
                <Tag color={color} type="light">{color}</Tag>
            }
        </Space>

        <Divider />

        <Space wrap>
            @for (const color of tagColors; key color) {
                <Tag color={color} type="solid">{color}</Tag>
            }
        </Space>

        <Divider />

        <Space wrap>
            @for (const color of tagColors; key color) {
                <Tag color={color} type="ghost">{color}</Tag>
            }
        </Space>

        <Divider />

        <Space>
            <Tag size="small" color="blue">small</Tag>
            <Tag size="default" color="blue">default</Tag>
            <Tag size="large" color="blue">large</Tag>
            <Tag
                tagKey="closable-demo"
                color="green"
                closable
                onClose={(_children, _e, tagKey) => { tagCloseLog.value = `关闭了 tagKey=${tagKey}`; }}
                aria-label="可关闭 Tag"
            >
                可关闭标签
            </Tag>
        </Space>
        <TypographyText type="tertiary" aria-label="Tag 关闭日志">{tagCloseLog.value}</TypographyText>

        <Divider>Tag：colorful / gradient（AI 多彩风格）</Divider>

        <Space wrap>
            <Tag type="solid" colorful>solid colorful</Tag>
            <Tag type="solid" colorful gradient>solid colorful gradient</Tag>
            <Tag type="light" colorful>light colorful</Tag>
            <Tag type="light" colorful gradient>light colorful gradient</Tag>
            <Tag type="ghost" colorful>ghost colorful</Tag>
            <Tag type="ghost" colorful gradient>ghost colorful gradient</Tag>
        </Space>

        <Divider>Tag：shape=circle（胶囊形） + avatarSrc（内嵌头像）</Divider>

        <Space wrap align="center">
            <Tag shape="circle" color="blue">circle shape</Tag>
            <Tag shape="square" color="blue">square shape（默认）</Tag>
            <Tag avatarSrc="https://lf3-static.bytednsdoc.com/obj/eden-cn/ptlz_zlp/ljhwZthlaukjlkulzlp/root-web-sites/dy.png" color="grey">带头像标签</Tag>
        </Space>

        <Divider>Tag：键盘操作（closable 时聚焦后按 Backspace/Delete 关闭，Enter 触发 onClick）</Divider>

        <Space>
            <Tag
                closable
                color="orange"
                onClick={() => { tagCloseLog.value = '点击了可交互 Tag'; }}
                onClose={() => { tagCloseLog.value = '键盘/点击关闭按钮关闭了 Tag'; }}
                aria-label="键盘可操作 Tag"
            >
                聚焦后试试 Backspace/Enter
            </Tag>
        </Space>

        <Divider>TagGroup：声明式 tagList 数组（Ripple 无 children 反射能力，改用数据数组承载配置，同 AvatarGroup 的设计取舍） + maxTagCount 折叠</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '12px' }}>
            <TagGroup
                tagList={[
                    { children: '标签一', color: 'blue' },
                    { children: '标签二', color: 'green' },
                    { children: '标签三', color: 'orange' },
                    { children: '标签四', color: 'purple' },
                    { children: '标签五', color: 'red' },
                ]}
                maxTagCount={2}
                aria-label="TagGroup maxTagCount"
            />

            <TagGroup
                tagList={[
                    { children: '标签一', color: 'blue' },
                    { children: '标签二', color: 'green' },
                    { children: '标签三', color: 'orange' },
                ]}
                maxTagCount={1}
                showPopover
                aria-label="TagGroup showPopover"
            />

            <TagGroup
                tagList={[
                    { tagKey: 'g1', children: '可关闭一', color: 'blue', closable: true },
                    { tagKey: 'g2', children: '可关闭二', color: 'green', closable: true },
                ]}
                onTagClose={(_children, _e, tagKey) => { tagGroupCloseLog.value = `TagGroup 关闭了 tagKey=${tagKey}`; }}
                aria-label="TagGroup onTagClose"
            />
            <TypographyText type="tertiary" aria-label="TagGroup 关闭日志">{tagGroupCloseLog.value}</TypographyText>
        </Space>

        <Divider>SplitTagGroup：JSX children 声明式写法（纯 CSS 首尾圆角，不需要 children 遍历/克隆）</Divider>

        <Space>
            <SplitTagGroup aria-label="SplitTagGroup 示例">
                <Tag color="blue">周一</Tag>
                <Tag color="blue">周二</Tag>
                <Tag color="blue">周三</Tag>
            </SplitTagGroup>
        </Space>

        <Divider />

        <Tabs tabList={lineTabList()} type="line" onChange={(key) => console.log('line tab changed', key)} />

        <Divider />

        <Tabs tabList={lineTabList()} type="card" />

        <Divider />

        <Tabs tabList={lineTabList()} type="button" size="small" />

        <Divider />

        <Tabs
            tabList={closableTabList()}
            type="line"
            onTabClose={(key) => console.log('tab closed', key)}
        />

        <Divider>Tabs：TabPane 声明式写法</Divider>

        <Tabs defaultActiveKey="2" aria-label="Tabs TabPane 声明式示例">
            <TabPane itemKey="1" tab="标签一">内容一</TabPane>
            <TabPane itemKey="2" tab="标签二">内容二</TabPane>
            <TabPane itemKey="3" tab="禁用标签" disabled>不可达</TabPane>
        </Tabs>

        <Divider>Tabs：contentStyle/tabBarStyle/tabBarClassName/tabBarExtraContent</Divider>

        <Tabs
            tabList={lineTabList()}
            contentStyle={{ padding: '12px', background: 'var(--lotus-color-fill-0)' }}
            tabBarStyle={{ background: 'var(--lotus-color-fill-0)' }}
            tabBarClassName="playground-tabs-bar-demo"
            tabBarExtraContent={<Button size="small">额外按钮</Button>}
            aria-label="Tabs 样式定制示例"
        />

        <Divider>Tabs：collapsible + arrowPosition=both（真实滚动，两侧箭头）</Divider>

        <div style={{ width: '360px' }}>
            <Tabs
                tabList={manyTabList(15)}
                collapsible
                arrowPosition="both"
                onVisibleTabsChange={(visible) => console.log('tabs visible changed', [...visible])}
                aria-label="Tabs collapsible 示例"
            />
        </div>

        <Divider>Tabs：more（强制收起末尾 N 个到下拉菜单）</Divider>

        <div style={{ width: '360px' }}>
            <Tabs
                tabList={manyTabList(10)}
                collapsible
                more={5}
                aria-label="Tabs more 示例"
            />
        </div>

        <Divider />

        <Space>
            <Switch defaultChecked aria-label="非受控 Switch" onChange={(c) => console.log('uncontrolled switch', c)} />
            <Switch disabled aria-label="禁用 Switch" />
            <Switch checked loading aria-label="加载中 Switch" />
            <Switch size="large" defaultChecked aria-label="large Switch" />
            <Switch size="small" defaultChecked aria-label="small Switch" />
        </Space>

        <Divider>Switch：受控（外部按钮驱动）</Divider>

        <Space>
            <Switch checked={switchControlledChecked} onChange={(c: boolean) => { switchControlledChecked.value = c; }} aria-label="Switch 受控示例" />
            <Button onClick={() => { switchControlledChecked.value = !switchControlledChecked.value; }}>切换 Switch</Button>
        </Space>

        <Divider>Switch：aria-labelledby / onMouseEnter / onMouseLeave（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start">
            <div>
                <span id="switch-labelledby-demo">开关标签</span>
                <Switch aria-labelledby="switch-labelledby-demo" style={{ marginLeft: '8px' }} />
            </div>
            <Switch
                aria-label="mouse enter/leave 示例"
                onMouseEnter={() => console.log('switch onMouseEnter fired')}
                onMouseLeave={() => console.log('switch onMouseLeave fired')}
            />
        </Space>

        <Divider>Switch：id/aria-describedby/aria-errormessage/aria-invalid（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space>
            <Switch id="switch-id-demo" aria-label="Switch id 示例" />
            <Switch aria-invalid aria-errormessage="switch-error-demo" aria-label="Switch aria-invalid 示例" />
        </Space>
        <span id="switch-error-demo" aria-live="polite" style={{ color: 'var(--lotus-color-danger)' }}>校验错误提示</span>

        <Divider />

        <Space>
            <Button onClick={() => console.log('lotus button clicked')}>默认按钮</Button>
            <Button disabled onClick={() => console.log('should not fire')}>禁用按钮</Button>
            <Button loading onClick={() => console.log('should not fire')}>加载中按钮</Button>
        </Space>

        <Divider>Button：type × theme 矩阵</Divider>

        <Space vertical align="start">
            <Space>
                <Button type="primary" theme="solid">primary solid</Button>
                <Button type="secondary" theme="solid">secondary solid</Button>
                <Button type="tertiary" theme="solid">tertiary solid</Button>
                <Button type="warning" theme="solid">warning solid</Button>
                <Button type="danger" theme="solid">danger solid</Button>
            </Space>
            <Space>
                <Button type="primary" theme="light">primary light</Button>
                <Button type="secondary" theme="light">secondary light</Button>
                <Button type="tertiary" theme="light">tertiary light</Button>
                <Button type="warning" theme="light">warning light</Button>
                <Button type="danger" theme="light">danger light</Button>
            </Space>
            <Space>
                <Button type="primary" theme="outline">primary outline</Button>
                <Button type="secondary" theme="outline">secondary outline</Button>
                <Button type="tertiary" theme="outline">tertiary outline</Button>
                <Button type="warning" theme="outline">warning outline</Button>
                <Button type="danger" theme="outline">danger outline</Button>
            </Space>
            <Space>
                <Button type="primary" theme="borderless">primary borderless</Button>
                <Button type="secondary" theme="borderless">secondary borderless</Button>
                <Button type="tertiary" theme="borderless">tertiary borderless</Button>
                <Button type="warning" theme="borderless">warning borderless</Button>
                <Button type="danger" theme="borderless">danger borderless</Button>
            </Space>
        </Space>

        <Divider>Button：size / disabled / block</Divider>

        <Space>
            <Button size="large" theme="solid">large</Button>
            <Button size="default" theme="solid">default</Button>
            <Button size="small" theme="solid">small</Button>
            <Button theme="solid" disabled>disabled solid</Button>
            <Button theme="outline" disabled>disabled outline</Button>
        </Space>
        <div style={{ marginTop: '12px' }}>
            <Button theme="solid" block onClick={() => console.log('block button clicked')}>block 按钮</Button>
        </div>

        <Divider>Button：colorful（AI 多彩风格）</Divider>

        <Space>
            <Button type="primary" theme="solid" colorful>primary solid colorful</Button>
            <Button type="tertiary" theme="solid" colorful>tertiary solid colorful</Button>
            <Button type="primary" theme="light" colorful>primary light colorful</Button>
            <Button type="primary" theme="borderless" colorful>primary borderless colorful</Button>
            <Button type="secondary" theme="solid" colorful>secondary colorful（应静默无效果）</Button>
        </Space>

        <Divider>Button：noHorizontalPadding / contentClassName / 鼠标事件透传</Divider>

        <Space>
            <Button icon={<IconTickCircle />} aria-label="无水平内边距按钮" noHorizontalPadding />
            <Button icon={<IconTickCircle />} aria-label="仅去左侧内边距" noHorizontalPadding="left">仅左</Button>
            <Button contentClassName="demo-button-content-marker" aria-label="内容自定义类名按钮">内容类名</Button>
            <Button
                aria-label="鼠标事件按钮"
                onMouseDown={() => { buttonMouseEventLog.value = 'mousedown'; }}
                onMouseEnter={() => { buttonMouseEventLog.value = 'mouseenter'; }}
                onMouseLeave={() => { buttonMouseEventLog.value = 'mouseleave'; }}
            >
                悬停/按下我
            </Button>
            <TypographyText type="secondary" aria-label="鼠标事件日志">{buttonMouseEventLog.value}</TypographyText>
        </Space>

        <Divider>ButtonGroup</Divider>

        <ButtonGroup aria-label="示例按钮组">
            <Button theme="outline">左</Button>
            <Button theme="outline">中</Button>
            <Button theme="outline">右</Button>
        </ButtonGroup>

        <Divider>IconButton</Divider>

        <Space>
            <IconButton icon={<IconSetting />} aria-label="设置" onClick={() => console.log('icon button clicked')} />
            <IconButton icon={<IconClose />} type="danger" theme="solid" aria-label="关闭" />
            <IconButton icon={<IconSearch />} theme="outline" aria-label="搜索" />
            <IconButton icon={<IconPlus />} size="large" aria-label="新增（large）" />
            <IconButton icon={<IconTickCircle />} size="small" aria-label="确认（small）" />
            <IconButton icon={<IconSetting />} disabled aria-label="禁用图标按钮" onClick={() => console.log('should not fire')} />
            <IconButton icon={<IconSetting />} loading aria-label="加载中图标按钮" onClick={() => console.log('should not fire')} />
        </Space>

        <Divider>IconButton：children + iconPosition（对齐 Semi，传了 children 后不再是恒定正方形）</Divider>

        <Space>
            <IconButton icon={<IconSetting />}>图标在左</IconButton>
            <IconButton icon={<IconSetting />} iconPosition="right">图标在右</IconButton>
            <IconButton icon={<IconSetting />} noHorizontalPadding="left">无左侧内边距</IconButton>
            <IconButton icon={<IconSetting />} contentClassName="icon-button-custom-content">自定义内容类名</IconButton>
        </Space>

        <Divider>IconButton：disabled 运行时动态切换（回归防护：非函数字面量 track() 固化快照会让 disabled 变化后点击回调永远被拦截，详见 specs 踩坑 #94）</Divider>

        <Space>
            <IconButton
                icon={<IconSetting />}
                disabled={iconButtonDynamicDisabled}
                aria-label="IconButton 动态禁用示例"
                onClick={() => { iconButtonDynamicClickLog.value = '点击生效'; }}
            />
            <Button onClick={() => { iconButtonDynamicDisabled.value = !iconButtonDynamicDisabled.value; }}>
                切换 IconButton 禁用态
            </Button>
            <TypographyText type="secondary" aria-label="IconButton 动态禁用日志">{iconButtonDynamicClickLog.value}</TypographyText>
        </Space>

        <Divider>FloatButton</Divider>

        {/* FloatButton 默认 position: fixed，演示区用 position: relative 覆盖以便并排展示 */}
        <div style={{ display: 'flex', gap: '16px', position: 'relative', height: '60px' }}>
            <FloatButton icon={<IconSetting />} aria-label="悬浮设置" style={{ position: 'relative', right: 'auto', bottom: 'auto' }} onClick={() => console.log('float button clicked')} />
            <FloatButton icon={<IconAiBellLevel3 />} colorful aria-label="AI 悬浮按钮" style={{ position: 'relative', right: 'auto', bottom: 'auto' }} onClick={() => console.log('float button ai clicked')} />
            <FloatButton icon={<IconSetting />} shape="square" aria-label="方形悬浮按钮" style={{ position: 'relative', right: 'auto', bottom: 'auto' }} />
            <FloatButton icon={<IconSetting />} size="small" aria-label="小号悬浮按钮" style={{ position: 'relative', right: 'auto', bottom: 'auto' }} />
            <FloatButton icon={<IconSetting />} disabled aria-label="禁用悬浮按钮" style={{ position: 'relative', right: 'auto', bottom: 'auto' }} onClick={() => console.log('should not fire')} />
            <FloatButton icon={<IconSetting />} badge={{ count: 5 }} aria-label="带角标的悬浮按钮" style={{ position: 'relative', right: 'auto', bottom: 'auto' }} />
        </div>

        <Divider>FloatButton：disabled 运行时动态切换（回归防护：与 IconButton 同一根因，详见 specs 踩坑 #94）</Divider>

        <div style={{ display: 'flex', gap: '16px', alignItems: 'center', position: 'relative', height: '60px' }}>
            <FloatButton
                icon={<IconSetting />}
                disabled={floatButtonDynamicDisabled}
                aria-label="FloatButton 动态禁用示例"
                style={{ position: 'relative', right: 'auto', bottom: 'auto' }}
                onClick={() => { floatButtonDynamicClickLog.value = '点击生效'; }}
            />
            <Button onClick={() => { floatButtonDynamicDisabled.value = !floatButtonDynamicDisabled.value; }}>
                切换 FloatButton 禁用态
            </Button>
            <TypographyText type="secondary" aria-label="FloatButton 动态禁用日志">{floatButtonDynamicClickLog.value}</TypographyText>
        </div>

        <Divider>Resizable</Divider>

        <Resizable
            defaultWidth={240}
            defaultHeight={120}
            minWidth={120}
            minHeight={80}
            maxWidth={480}
            maxHeight={320}
            aria-label="可调整大小容器"
            onChange={(size) => console.log('resizable changed', size.width, size.height)}
            onResizeEnd={(size) => console.log('resizable resize end', size.width, size.height)}
        >
            <div style={{ padding: '12px' }}>拖拽边缘或角落调整大小</div>
        </Resizable>

        <Divider>Resizable（boundElement + grid + 自定义 handle）</Divider>

        <div style={{ width: '300px', height: '200px', border: '1px solid var(--lotus-color-border)', position: 'relative' }}>
            <Resizable
                defaultWidth={150}
                defaultHeight={100}
                boundElement="parent"
                grid={[20, 20]}
                handleStyle={{ bottomRight: { background: 'var(--lotus-color-primary)' } }}
                aria-label="限制在父容器内、20px 网格吸附的可调整大小容器"
            >
                <div style={{ padding: '8px' }}>bound=parent，grid=20px</div>
            </Resizable>
        </div>

        <Divider>Resizable Group（JSX 写法）</Divider>

        <div style={{ width: '600px', height: '80px' }}>
            <ResizeGroup direction="horizontal" aria-label="分栏面板 JSX">
                <ResizeItem defaultSize="30%" min="10%" style={{ background: 'rgba(0,0,0,0.04)' }}>
                    <div style={{ padding: '8px' }}>面板一 30%</div>
                </ResizeItem>
                <ResizeHandler />
                <ResizeItem defaultSize={1} style={{ background: 'rgba(0,0,0,0.08)' }}>
                    <div style={{ padding: '8px' }}>面板二 flex</div>
                </ResizeItem>
                <ResizeHandler />
                <ResizeItem defaultSize={1} style={{ background: 'rgba(0,0,0,0.04)' }}>
                    <div style={{ padding: '8px' }}>面板三 flex</div>
                </ResizeItem>
            </ResizeGroup>
        </div>

        <Divider>Resizable Group（items 简化写法）</Divider>

        <div style={{ width: '600px', height: '80px' }}>
            <ResizeGroup
                direction="horizontal"
                items={[
                    { content: <div style={{ padding: '8px' }}>items 面板一</div>, defaultSize: '200px', style: { background: 'rgba(0,0,0,0.04)' } },
                    { content: <div style={{ padding: '8px' }}>items 面板二</div>, defaultSize: 1, style: { background: 'rgba(0,0,0,0.08)' } },
                ]}
            />
        </div>

        <Divider>Progress</Divider>

        <Space vertical align="start" style={{ width: '320px' }}>
            <Progress percent={30} showInfo aria-label="line 基础进度条" style={{ width: '100%' }} />
            <Progress percent={70} type="circle" showInfo aria-label="circle 基础进度条" />
            <Progress
                percent={progressPercent}
                showInfo
                stroke={[
                    { percent: 0, color: '#f93920' },
                    { percent: 50, color: '#fc8800' },
                    { percent: 100, color: '#3bb346' },
                ]}
                strokeGradient
                aria-label="多段渐变进度条（受控，按钮驱动）"
                style={{ width: '100%' }}
            />
            <Button onClick={() => { progressPercent.value = progressPercent.value >= 100 ? 0 : progressPercent.value + 20; }}>切换 Progress 百分比</Button>
            <Progress percent={30} showInfo format={(p) => `第 ${Math.round(p / 10)} 步，共 10 步`} aria-label="自定义 format 文案进度条（验证 aria-valuetext 跟随 format 而非原始百分比）" style={{ width: '100%' }} />
            <Progress percent={motionProgressPercent} showInfo motion={false} aria-label="禁用动画的进度条（验证 motion=false 时 CSS transition 被禁用）" style={{ width: '100%' }} />
            <Button onClick={() => { motionProgressPercent.value = motionProgressPercent.value >= 100 ? 0 : motionProgressPercent.value + 20; }}>切换禁用动画的 Progress 百分比</Button>
            <span id="progress-labelledby-demo">id/aria-labelledby 进度条</span>
            <Progress percent={40} id="progress-id-demo" aria-labelledby="progress-labelledby-demo" aria-valuetext="自定义覆盖文案" style={{ width: '100%' }} />
            <Progress indeterminate aria-label="line 不确定态进度条" style={{ width: '100%' }} />
            <Progress indeterminate type="circle" aria-label="circle 不确定态进度条" />
        </Space>

        <Divider>Spin</Divider>

        <Space vertical align="start">
            <Spin spinning aria-label="独立 Spin 指示器" />
            <Spin spinning delay={200} aria-label="延迟显示的 Spin（delay=200ms）" />
            <Spin spinning={spinSpinning} aria-label="包裹内容的 Spin">
                <div style={{ width: '200px', height: '100px', border: '1px solid var(--lotus-color-border)', padding: '12px' }}>
                    被包裹的内容区域
                </div>
            </Spin>
            <Button onClick={() => { spinSpinning.value = !spinSpinning.value; }}>切换 Spin 加载态</Button>
        </Space>

        <Divider>Banner</Divider>

        <Space vertical style={{ width: '100%' }}>
            <Banner type="info" title="信息提示" description="这是一条 info 类型的通栏提示" onClose={() => console.log('banner info closed')} />
            <Banner type="success" title="操作成功" bordered fullMode={false} />
            <Banner type="warning" title="警告" description="bordered + fullMode=false 卡片模式" bordered fullMode={false} />
            <Banner type="danger" title="错误" closeIcon={null} />
        </Space>

        <Divider>Steps</Divider>

        <Steps
            type="fill"
            current={stepsCurrent}
            items={[
                { title: '第一步', description: '填写基本信息' },
                { title: '第二步', description: '确认订单' },
                { title: '第三步', description: '完成支付' },
                { title: '第四步', description: '交易完成' },
            ]}
            onChange={(c) => { stepsCurrent.value = c; }}
            aria-label="fill 类型步骤条"
        />

        <Space style={{ marginTop: '12px' }}>
            <Button onClick={() => { stepsCurrent.value = Math.max(0, stepsCurrent.value - 1); }}>上一步</Button>
            <Button onClick={() => { stepsCurrent.value = Math.min(3, stepsCurrent.value + 1); }}>下一步</Button>
        </Space>

        <Steps
            type="basic"
            current={1}
            status="error"
            direction="vertical"
            style={{ marginTop: '24px', maxWidth: '300px' }}
            items={[
                { title: '步骤一', description: '已完成' },
                { title: '步骤二', description: '当前步骤出错' },
                { title: '步骤三', description: '待处理' },
            ]}
            aria-label="basic 类型垂直步骤条（error 状态）"
        />

        <Steps
            type="nav"
            current={stepsNavCurrent}
            style={{ marginTop: '24px' }}
            items={[
                { title: '概览' },
                { title: '详情' },
                { title: '设置' },
            ]}
            onChange={(c) => { stepsNavCurrent.value = c; }}
            aria-label="nav 类型导航式步骤条"
        />

        <Divider>Pagination</Divider>

        <Space vertical align="start" style={{ width: '100%' }}>
            <Pagination
                total={95}
                currentPage={paginationCurrentPage}
                pageSize={paginationPageSize}
                showSizeChanger
                showQuickJumper
                showTotal
                onPageChange={(p) => { paginationCurrentPage.value = p; console.log('pagination page changed', p); }}
                onPageSizeChange={(s) => { paginationPageSize.value = s; }}
                aria-label="基础分页器（受控）"
            />
            <Pagination total={500} defaultCurrentPage={10} size="small" aria-label="小尺寸分页器（省略号截断）" />
            <Pagination
                total={500}
                defaultCurrentPage={10}
                prevText="上一页"
                nextText="下一页"
                popoverPosition="bottom"
                aria-label="Pagination prevText/nextText/popoverPosition 示例"
            />
            <Pagination total={30} defaultCurrentPage={1} hideOnSinglePage aria-label="Pagination hideOnSinglePage 多页示例" />
            <Pagination total={5} defaultCurrentPage={1} hideOnSinglePage aria-label="Pagination hideOnSinglePage 单页隐藏示例" />
            <Pagination total={500} defaultCurrentPage={10} size="small" hoverShowPageSelect aria-label="Pagination hoverShowPageSelect 紧凑布局示例" />
        </Space>

        <Divider>Popconfirm</Divider>

        <Space>
            <Popconfirm
                title="确认删除？"
                description="删除后无法恢复"
                onConfirm={() => console.log('popconfirm confirmed')}
                onCancel={() => console.log('popconfirm cancelled')}
            >
                <Button type="danger" theme="outline">删除（同步回调）</Button>
            </Popconfirm>
            <Popconfirm
                title="提交前确认"
                onConfirm={() => new Promise<void>((resolve) => setTimeout(() => { console.log('async confirm resolved'); resolve(); }, 600))}
            >
                <Button type="primary" theme="outline">提交（异步回调，600ms）</Button>
            </Popconfirm>
            <Popconfirm
                title="onVisibleChange 回归测试"
                onConfirm={() => {}}
                onCancel={() => {}}
                onVisibleChange={(v) => console.log('popconfirm visible changed: ' + v)}
            >
                <Button theme="outline">带 onVisibleChange 日志</Button>
            </Popconfirm>
            <Popconfirm title="hover 触发的确认框" trigger="hover">
                <Button theme="outline" aria-label="Popconfirm hover 示例触发器">hover 触发</Button>
            </Popconfirm>
        </Space>

        <Divider>Anchor</Divider>

        <div style={{ display: 'flex', gap: '24px' }}>
            <Anchor
                links={[
                    { href: '#anchor-section-1', title: '第一节' },
                    { href: '#anchor-section-2', title: '第二节' },
                    { href: '#anchor-section-3', title: '第三节' },
                ]}
                getContainer={() => document.getElementById('anchor-scroll-container')!}
                onChange={(current) => console.log('anchor changed', current)}
                aria-label="锚点导航"
            />
            <div id="anchor-scroll-container" tabIndex={0} style={{ width: '400px', height: '200px', overflowY: 'auto', border: '1px solid var(--lotus-color-border)', padding: '12px' }}>
                <div id="anchor-section-1" style={{ height: '250px' }}>第一节内容</div>
                <div id="anchor-section-2" style={{ height: '250px' }}>第二节内容</div>
                <div id="anchor-section-3" style={{ height: '250px' }}>第三节内容</div>
            </div>
        </div>

        <Divider>Anchor：AnchorLink 声明式写法 + disabled + targetOffset + railTheme=muted + size=small + position=right</Divider>

        <div style={{ display: 'flex', gap: '24px', flexDirection: 'row-reverse' }}>
            <Anchor
                getContainer={() => document.getElementById('anchor-scroll-container-2')!}
                targetOffset={20}
                railTheme="muted"
                size="small"
                position="right"
                onChange={(current) => console.log('anchor declarative changed', current)}
                aria-label="锚点导航声明式"
            >
                <AnchorLink href="#anchor2-section-1" title="一号" />
                <AnchorLink href="#anchor2-section-2" title="二号（禁用）" disabled />
                <AnchorLink href="#anchor2-section-3" title="三号" />
            </Anchor>
            <div id="anchor-scroll-container-2" tabIndex={0} style={{ width: '400px', height: '200px', overflowY: 'auto', border: '1px solid var(--lotus-color-border)', padding: '12px' }}>
                <div id="anchor2-section-1" style={{ height: '250px' }}>一号内容</div>
                <div id="anchor2-section-2" style={{ height: '250px' }}>二号内容</div>
                <div id="anchor2-section-3" style={{ height: '250px' }}>三号内容</div>
            </div>
        </div>

        <Divider>Anchor：autoCollapse + showTooltip（长标题）+ 声明式嵌套推导层级</Divider>

        <div style={{ display: 'flex', gap: '24px' }}>
            <Anchor
                getContainer={() => document.getElementById('anchor-scroll-container-3')!}
                autoCollapse
                showTooltip
                aria-label="锚点导航折叠"
            >
                <AnchorLink href="#anchor3-section-1" title="这是一个非常长非常长非常长的标题用于验证省略与tooltip">
                    <AnchorLink href="#anchor3-section-1-1" title="子项 1-1" />
                    <AnchorLink href="#anchor3-section-1-2" title="子项 1-2" />
                </AnchorLink>
                <AnchorLink href="#anchor3-section-2" title="第二节" />
            </Anchor>
            <div id="anchor-scroll-container-3" tabIndex={0} style={{ width: '400px', height: '200px', overflowY: 'auto', border: '1px solid var(--lotus-color-border)', padding: '12px' }}>
                <div id="anchor3-section-1" style={{ height: '150px' }}>第一节内容</div>
                <div id="anchor3-section-1-1" style={{ height: '150px' }}>子项 1-1 内容</div>
                <div id="anchor3-section-1-2" style={{ height: '150px' }}>子项 1-2 内容</div>
                <div id="anchor3-section-2" style={{ height: '150px' }}>第二节内容</div>
            </div>
        </div>

        <FactoryToastDemo />
        <Divider>Toast</Divider>

        <Space>
            <Button onClick={() => Toast.info('这是一条 info 提示')}>Toast.info</Button>
            <Button onClick={() => Toast.success({ content: '操作成功', showClose: true })}>Toast.success（可关闭）</Button>
            <Button onClick={() => { Toast.warning('警告一'); Toast.error('错误二'); Toast.info('信息三'); }}>连续触发 3 条</Button>
            <Button onClick={() => Toast.destroyAll()}>destroyAll</Button>
        </Space>

        <Divider>Toast：theme/textMaxWidth/onClose/config（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space>
            <Button onClick={() => Toast.info({ content: 'theme=light 浅色填充样式', theme: 'light' })}>Toast（theme=light）</Button>
            <Button onClick={() => Toast.info({ content: '这是一条很长很长很长很长很长很长很长很长的提示文案，用于验证 textMaxWidth 生效', textMaxWidth: 200 })}>Toast（textMaxWidth=200）</Button>
            <Button onClick={() => Toast.info({ content: '关闭时触发 onClose', showClose: true, onClose: () => console.log('toast onClose fired') })}>Toast（onClose）</Button>
            <Button onClick={() => { Toast.config({ theme: 'light', top: 24, right: 32 }); Toast.info('config 全局配置后触发（应为 light 主题）'); }}>Toast.config（全局 theme=light）</Button>
        </Space>

        <Divider>Notification</Divider>

        <Space>
            <Button onClick={() => Notification.info({ title: '通知标题', content: '这是通知内容', position: 'topRight' })}>Notification.info（topRight）</Button>
            <Button onClick={() => Notification.success({ title: '成功', content: '操作已完成', position: 'bottomLeft' })}>Notification.success（bottomLeft）</Button>
            <Button onClick={() => { Notification.warning({ title: '警告一', position: 'topRight' }); Notification.error({ title: '错误二', position: 'topRight' }); }}>连续触发 2 条（topRight）</Button>
            <Button onClick={() => Notification.destroyAll()}>Notification.destroyAll</Button>
        </Space>

        <Divider>Notification：theme/onClick/onClose/onCloseClick（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space>
            <Button onClick={() => Notification.info({
                title: 'theme=light',
                content: '浅色填充样式',
                theme: 'light',
                position: 'topRight',
            })}>Notification（theme=light）</Button>
            <Button onClick={() => Notification.info({
                title: '点我触发 onClick',
                content: '点击卡片本身（非关闭按钮）',
                position: 'topRight',
                onClick: () => console.log('notification onClick fired'),
                onClose: () => console.log('notification onClose fired'),
                onCloseClick: (id) => console.log('notification onCloseClick fired: ' + id),
            })}>Notification（onClick/onClose/onCloseClick）</Button>
            <Button onClick={() => { Notification.config({ position: 'bottomRight', bottom: 24, right: 32 }); Notification.info({ title: 'config 全局配置后触发', content: '应弹出在 bottomRight' }); }}>Notification.config（全局 position=bottomRight）</Button>
        </Space>

        <Divider>Tree</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '24px' }}>
            <div>
                <TypographyText type="secondary">单选（默认展开 dept-1）</TypographyText>
                <Tree
                    treeData={treeDemoData}
                    defaultExpandedKeys={['dept-1']}
                    onSelect={(key, selected, node) => console.log('tree select', key, selected, node)}
                    aria-label="单选 Tree"
                />
            </div>

            <div>
                <TypographyText type="secondary">多选（三态级联，全部展开，含禁用节点）</TypographyText>
                <Tree
                    treeData={treeDemoData}
                    multiple
                    defaultExpandAll
                    onChange={(value) => console.log('tree multiple change', value)}
                    aria-label="多选 Tree（三态级联）"
                />
            </div>

            <div>
                <TypographyText type="secondary">搜索过滤（仅展示匹配结果）</TypographyText>
                <Tree
                    treeData={treeDemoData}
                    filterTreeNode
                    showFilteredOnly
                    searchPlaceholder="搜索姓名或部门"
                    onSearch={(input) => console.log('tree search', input)}
                    aria-label="搜索过滤 Tree"
                />
            </div>

            <div>
                <TypographyText type="secondary">懒加载（异步 loadData，600ms 延迟）</TypographyText>
                <Tree
                    treeData={[
                        { key: 'lazy-1', label: '懒加载节点 1' },
                        { key: 'lazy-2', label: '懒加载节点 2' },
                    ]}
                    loadData={loadTreeChildren}
                    onLoad={(loadedKeys, node) => console.log('tree load', loadedKeys, node)}
                    aria-label="懒加载 Tree"
                />
            </div>

            <div>
                <TypographyText type="secondary">checkRelation=unRelated（三态解除，选中状态互相独立）</TypographyText>
                <Tree
                    treeData={treeDemoData}
                    multiple
                    checkRelation="unRelated"
                    defaultExpandAll
                    onChange={(value) => { treeUnRelatedLog.value = `unRelated change: ${JSON.stringify(value)}`; }}
                    aria-label="Tree checkRelation unRelated"
                />
                <TypographyText type="secondary" aria-label="Tree unRelated 事件日志">{treeUnRelatedLog.value}</TypographyText>
            </div>

            <div>
                <TypographyText type="secondary">disableStrictly（级联隔离 disabled 后代）</TypographyText>
                <Tree
                    treeData={treeDemoData}
                    multiple
                    disableStrictly
                    defaultExpandAll
                    onChange={(value) => { treeDisableStrictlyLog.value = `disableStrictly change: ${JSON.stringify(value)}`; }}
                    aria-label="Tree disableStrictly"
                />
                <TypographyText type="secondary" aria-label="Tree disableStrictly 事件日志">{treeDisableStrictlyLog.value}</TypographyText>
            </div>

            <div>
                <TypographyText type="secondary">directory（文件夹风格图标）+ expandAction=click（整行点击同时展开选中）+ showLine</TypographyText>
                <Tree
                    treeData={treeDemoData}
                    directory
                    expandAction="click"
                    showLine
                    defaultExpandedKeys={['dept-1']}
                    onSelect={(key) => { treeDirectoryLog.value = `directory select: ${key}`; }}
                    aria-label="Tree directory"
                />
                <TypographyText type="secondary" aria-label="Tree directory 事件日志">{treeDirectoryLog.value}</TypographyText>
            </div>

            <div>
                <TypographyText type="secondary">renderFullLabel（完全自定义整行渲染）</TypographyText>
                <Tree
                    treeData={treeDemoData}
                    defaultExpandedKeys={['dept-1']}
                    renderFullLabel={(props) => (
                        <div class={props.className} style={{ ...props.style, display: 'flex', alignItems: 'center', gap: '4px', cursor: 'pointer' }} onClick={props.onClick}>
                            <span onClick={props.onExpand}>{props.expandStatus.expanded ? '▼' : '▶'}</span>
                            <span>★ {props.data.label}</span>
                        </div>
                    )}
                    aria-label="Tree renderFullLabel"
                />
            </div>

            <div>
                <TypographyText type="secondary">draggable（拖拽排序，onDrop 打印结果）</TypographyText>
                <Tree
                    treeData={treeDragData}
                    draggable
                    defaultExpandAll
                    onDrop={(info) => { treeDragLog.value = `drop: dragNode=${info.dragNode?.label}, target=${info.node.label}, dropToGap=${info.dropToGap}`; }}
                    aria-label="Tree draggable"
                />
                <TypographyText type="secondary" aria-label="Tree draggable 事件日志">{treeDragLog.value}</TypographyText>
            </div>

            <div>
                <TypographyText type="secondary">virtualize（虚拟滚动，1000 节点）</TypographyText>
                <Tree
                    treeData={treeVirtualData}
                    virtualize={{ height: 240, itemSize: 32 }}
                    aria-label="Tree virtualize"
                />
            </div>

            <div style={{ width: '280px' }}>
                <TypographyText type="secondary">searchRender=false（隐藏内置搜索框）+ treeNodeFilterProp（自定义搜索匹配字段）</TypographyText>
                <Tree
                    treeData={treeDemoData}
                    filterTreeNode
                    searchRender={false}
                    defaultExpandAll
                    aria-label="Tree searchRender false"
                />
            </div>

            <div style={{ width: '280px' }}>
                <TypographyText type="secondary">onChangeWithObject（onChange 回调传节点对象而非 key）</TypographyText>
                <Tree
                    treeData={treeDemoData}
                    defaultExpandedKeys={['dept-1']}
                    onChangeWithObject
                    onChange={(value) => { treeChangeWithObjectLog.value = `onChangeWithObject: ${JSON.stringify(value)}`; }}
                    aria-label="Tree onChangeWithObject"
                />
                <TypographyText type="secondary" aria-label="Tree onChangeWithObject 事件日志">{treeChangeWithObjectLog.value}</TypographyText>
            </div>

            <div style={{ width: '280px' }}>
                <TypographyText type="secondary">loadedKeys 受控（外部按钮标记节点为已加载，展开不再触发 loadData）</TypographyText>
                <Tree
                    treeData={treeLazyControlledData}
                    loadData={loadTreeChildren}
                    loadedKeys={treeLoadedKeysControlled}
                    onLoad={(loadedKeys) => { treeLoadedKeysControlled.value = loadedKeys; }}
                    aria-label="Tree loadedKeys 受控"
                />
                <Button size="small" onClick={() => { treeLoadedKeysControlled.value = ['lazy-ctrl-1']; }}>标记节点 1 为已加载</Button>
            </div>

            <div style={{ width: '280px' }}>
                <TypographyText type="secondary">keyMaps（自定义字段名映射，对齐 Semi，此前 lotus 完全没有实现）</TypographyText>
                <Tree
                    treeData={treeKeyMapsData}
                    keyMaps={{ key: 'id', label: 'name', children: 'items' }}
                    defaultExpandAll
                    aria-label="Tree keyMaps"
                />
            </div>
        </Space>

        <Divider>Badge</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '20px' }}>
            <Space style={{ gap: '24px' }}>
                <Badge count={5} aria-label="Badge 数字 5">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
                <Badge count={0} aria-label="Badge 数字 0（不会自动隐藏）">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
                <Badge count={128} overflowCount={99} aria-label="Badge 超出 overflowCount 显示 99+">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
                <Badge dot aria-label="Badge 红点模式">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
                <Badge count="VIP" type="warning" aria-label="Badge 自定义字符串内容">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
            </Space>

            <Space style={{ gap: '24px' }}>
                <Badge count={9} type="primary" aria-label="Badge type=primary">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
                <Badge count={9} type="danger" aria-label="Badge type=danger">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
                <Badge count={9} type="warning" aria-label="Badge type=warning">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
                <Badge count={9} type="success" aria-label="Badge type=success">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
            </Space>

            <Space style={{ gap: '24px' }}>
                <Badge count={9} type="danger" theme="solid" aria-label="Badge theme=solid">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
                <Badge count={9} type="danger" theme="light" aria-label="Badge theme=light">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
                <Badge count={9} type="danger" theme="inverted" aria-label="Badge theme=inverted">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
            </Space>

            <Space style={{ gap: '24px' }}>
                <Badge count={4} position="leftTop" aria-label="Badge position=leftTop">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
                <Badge count={4} position="rightBottom" aria-label="Badge position=rightBottom">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
                <Badge count={4} position="leftBottom" aria-label="Badge position=leftBottom">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
            </Space>

            <Space style={{ gap: '24px' }}>
                <Badge count={3} aria-label="独立展示 Badge（无 children）" />
                <Badge onClick={() => console.log('badge clicked')} count={7} aria-label="Badge onClick">
                    <div style={{ width: '32px', height: '32px', background: 'var(--lotus-color-fill-0)', borderRadius: '4px' }} />
                </Badge>
            </Space>
        </Space>

        <Divider>Card</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '20px' }}>
            <Row gutter={16} style={{ width: '100%' }}>
                <Col span={8}>
                    <Card title="基础卡片" aria-label="基础 Card" data-demo="card-basic" onClick={(e: MouseEvent) => { (e.currentTarget as HTMLElement).dataset.clicked = 'yes'; }}>
                        <TypographyText>卡片内容区域，展示任意文本或组件。</TypographyText>
                    </Card>
                </Col>
                <Col span={8}>
                    <Card
                        title="带额外内容"
                        headerExtraContent={<Button theme="borderless" size="small">更多</Button>}
                        aria-label="带 headerExtraContent 的 Card"
                    >
                        <TypographyText>headerExtraContent 出现在标题右侧。</TypographyText>
                    </Card>
                </Col>
                <Col span={8}>
                    <Card
                        title="无边框 + hover 阴影"
                        bordered={false}
                        shadows="hover"
                        aria-label="无边框 hover 阴影 Card"
                    >
                        <TypographyText>鼠标悬浮查看阴影效果。</TypographyText>
                    </Card>
                </Col>
            </Row>

            <Row gutter={16} style={{ width: '100%' }}>
                <Col span={8}>
                    <Card
                        cover={<div style={{ height: '120px', background: 'var(--lotus-color-fill-0)' }} />}
                        title="带封面"
                        aria-label="带 cover 的 Card"
                    >
                        <TypographyText>cover 渲染在标题下方、内容区上方。</TypographyText>
                    </Card>
                </Col>
                <Col span={8}>
                    <Card
                        title="带底部操作"
                        actions={[
                            <Button theme="borderless" size="small">编辑</Button>,
                            <Button theme="borderless" size="small" type="danger">删除</Button>,
                        ]}
                        aria-label="带 actions 的 Card"
                    >
                        <TypographyText>actions 是数组形式的底部操作区。</TypographyText>
                    </Card>
                </Col>
                <Col span={8}>
                    <Card
                        title="带 footer 分割线"
                        footer={<TypographyText type="tertiary">页脚内容</TypographyText>}
                        footerLine
                        aria-label="带 footer 的 Card"
                    >
                        <TypographyText>footerLine 控制页脚上方是否有分割线。</TypographyText>
                    </Card>
                </Col>
            </Row>

            <Row gutter={16} style={{ width: '100%' }}>
                <Col span={8}>
                    <Card loading aria-label="loading 中的 Card">
                        <TypographyText>这段内容在 loading 时不会显示。</TypographyText>
                    </Card>
                </Col>
                <Col span={8}>
                    <Card aria-label="带 Card.Meta 的 Card">
                        <CardMeta
                            avatar={<Avatar size="small">语</Avatar>}
                            title="语雀"
                            description="蚂蚁集团出品的专业云端知识库"
                        />
                    </Card>
                </Col>
            </Row>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">CardGroup（spacing=16）</TypographyText>
                <CardGroup aria-label="CardGroup 示例">
                    <Card style={{ width: '200px' }} title="卡片一"><TypographyText>内容一</TypographyText></Card>
                    <Card style={{ width: '200px' }} title="卡片二"><TypographyText>内容二</TypographyText></Card>
                    <Card style={{ width: '200px' }} title="卡片三"><TypographyText>内容三</TypographyText></Card>
                </CardGroup>
            </div>
        </Space>

        <Divider>Empty</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '32px' }}>
            <Empty title="暂无数据" description="换个筛选条件试试" aria-label="纯文字 Empty（无 image）" />

            <Empty
                image={<IllustrationNoContent style={{ width: '150px', height: '150px' }} />}
                title="暂无内容"
                description="当前没有可展示的数据"
                aria-label="带插图的 Empty"
            />

            <Empty
                image={<IllustrationNotFound style={{ width: '150px', height: '150px' }} />}
                title="页面未找到"
                description="请检查链接是否正确"
                aria-label="带操作按钮的 Empty"
            >
                <Button theme="solid">返回首页</Button>
            </Empty>

            <Empty
                image={<IllustrationNoAccess style={{ width: '80px', height: '80px' }} />}
                title="无访问权限"
                description="请联系管理员开通权限"
                layout="horizontal"
                aria-label="horizontal 布局的 Empty"
            />

            <Empty
                image={<IllustrationNoContent style={{ width: '150px', height: '150px' }} />}
                darkModeImage={<IllustrationNoContentDark style={{ width: '150px', height: '150px' }} />}
                title="darkModeImage 示例"
                description="切换 ConfigProvider mode 为 dark 时会自动换成深色插图"
                aria-label="darkModeImage Empty"
            />
        </Space>

        <Divider>Descriptions</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '24px' }}>
            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">vertical 布局（默认，逐条独立一行）</TypographyText>
                <Descriptions
                    data={[
                        { key: '姓名', value: '张三' },
                        { key: '部门', value: '前端组' },
                        { key: '入职时间', value: '2023-01-15' },
                    ]}
                    aria-label="vertical Descriptions"
                />
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">horizontal 布局（column=3，span 控制占列）</TypographyText>
                <Descriptions
                    layout="horizontal"
                    column={3}
                    data={[
                        { key: '姓名', value: '张三' },
                        { key: '部门', value: '前端组' },
                        { key: '职级', value: 'P6' },
                        { key: '简介', value: '负责组件库基础设施建设', span: 3 },
                        { key: '邮箱', value: 'zhangsan@example.com', span: 2 },
                        { key: '状态', value: '在职' },
                    ]}
                    aria-label="horizontal Descriptions"
                />
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">align=plain（key 后跟冒号，inline 展示）</TypographyText>
                <Descriptions
                    align="plain"
                    data={[
                        { key: '姓名', value: '张三' },
                        { key: '部门', value: '前端组' },
                        { key: '入职时间', value: '2023-01-15' },
                    ]}
                    aria-label="plain Descriptions"
                />
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">row（双行/网格展示，value 加粗）</TypographyText>
                <Descriptions
                    row
                    data={[
                        { key: '姓名', value: '张三' },
                        { key: '部门', value: '前端组' },
                        { key: '入职时间', value: '2023-01-15' },
                    ]}
                    aria-label="row Descriptions"
                />
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">hidden 隐藏条目 + value 懒渲染函数</TypographyText>
                <Descriptions
                    data={[
                        { key: '姓名', value: '张三' },
                        { key: '内部字段', value: '不应显示', hidden: true },
                        { key: '当前时间', value: () => '懒渲染函数返回值' },
                    ]}
                    aria-label="hidden 与懒渲染 Descriptions"
                />
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">children 声明式写法（DescriptionsItem，仅 vertical 布局支持）</TypographyText>
                <Descriptions aria-label="children声明式 Descriptions">
                    <DescriptionsItem itemKey="姓名">李四</DescriptionsItem>
                    <DescriptionsItem itemKey="部门">产品组</DescriptionsItem>
                    <DescriptionsItem itemKey="内部字段" hidden>不应显示</DescriptionsItem>
                    <DescriptionsItem itemKey="入职时间">2024-03-01</DescriptionsItem>
                </Descriptions>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">children 声明式写法 + align=plain</TypographyText>
                <Descriptions align="plain" aria-label="children声明式plain Descriptions">
                    <DescriptionsItem itemKey="姓名">王五</DescriptionsItem>
                    <DescriptionsItem itemKey="部门">设计组</DescriptionsItem>
                </Descriptions>
            </div>
        </Space>

        <Divider>Collapse</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '24px' }}>
            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">基础用法（可同时展开多个）</TypographyText>
                <Collapse defaultActiveKey={['1']} aria-label="基础 Collapse">
                    <CollapsePanel itemKey="1" header="第一节">
                        <TypographyText>第一节内容，展开收起有真实高度测量的过渡动画。</TypographyText>
                    </CollapsePanel>
                    <CollapsePanel itemKey="2" header="第二节">
                        <TypographyText>第二节内容。</TypographyText>
                    </CollapsePanel>
                    <CollapsePanel itemKey="3" header="禁用面板" disabled>
                        <TypographyText>点击 header 不会展开。</TypographyText>
                    </CollapsePanel>
                </Collapse>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">accordion（手风琴模式，展开一个自动收起其他）</TypographyText>
                <Collapse accordion defaultActiveKey="a" aria-label="accordion Collapse">
                    <CollapsePanel itemKey="a" header="面板 A">
                        <TypographyText>面板 A 内容。</TypographyText>
                    </CollapsePanel>
                    <CollapsePanel itemKey="b" header="面板 B">
                        <TypographyText>面板 B 内容。</TypographyText>
                    </CollapsePanel>
                    <CollapsePanel itemKey="c" header="面板 C">
                        <TypographyText>面板 C 内容。</TypographyText>
                    </CollapsePanel>
                </Collapse>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">expandIconPosition=left + extra 附加内容</TypographyText>
                <Collapse defaultActiveKey={['x']} expandIconPosition="left" aria-label="left 图标 Collapse">
                    <CollapsePanel itemKey="x" header="带 extra 的面板" extra={<TypographyText type="tertiary">额外信息</TypographyText>}>
                        <TypographyText>图标在左侧，header 右侧有 extra 内容。</TypographyText>
                    </CollapsePanel>
                </Collapse>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">受控用法（外部按钮驱动 activeKey）</TypographyText>
                <Space style={{ marginBottom: '8px' }}>
                    <Button onClick={() => { collapseControlledActiveKey.value = ['p1']; }}>展开面板一</Button>
                    <Button onClick={() => { collapseControlledActiveKey.value = []; }}>全部收起</Button>
                </Space>
                <Collapse activeKey={collapseControlledActiveKey} onChange={(keys) => { collapseControlledActiveKey.value = keys; }} aria-label="受控 Collapse">
                    <CollapsePanel itemKey="p1" header="面板一">
                        <TypographyText>由外部按钮驱动展开状态。</TypographyText>
                    </CollapsePanel>
                    <CollapsePanel itemKey="p2" header="面板二">
                        <TypographyText>面板二内容。</TypographyText>
                    </CollapsePanel>
                </Collapse>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">自定义展开/收起图标（expandIcon/collapseIcon）+ keepDOM（收起时保留 Panel 内容 DOM）</TypographyText>
                <Collapse defaultActiveKey={['q1']} expandIcon={<IconPlus />} collapseIcon={<IconMinus />} keepDOM aria-label="自定义图标 Collapse">
                    <CollapsePanel itemKey="q1" header="面板一">
                        <TypographyText>用 +/- 代替默认的 Chevron 图标，keepDOM=true 收起后内容仍在 DOM 中。</TypographyText>
                    </CollapsePanel>
                    <CollapsePanel itemKey="q2" header="面板二">
                        <TypographyText>面板二内容。</TypographyText>
                    </CollapsePanel>
                </Collapse>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">motion=false（无动画，展开/收起立即切换）</TypographyText>
                <Collapse defaultActiveKey={[]} motion={false} aria-label="无动画 Collapse">
                    <CollapsePanel itemKey="m1" header="面板一">
                        <TypographyText>motion=false，点击 header 立即展开/收起，没有过渡动画。</TypographyText>
                    </CollapsePanel>
                </Collapse>
            </div>
        </Space>

        <Divider>Collapsible</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '12px' }}>
            <TypographyText type="secondary">无头展开容器，触发器与 UI 完全自定义（非 Panel 语义）</TypographyText>
            <Button onClick={() => { collapsibleOpen.value = !collapsibleOpen.value; }} aria-label="Collapsible 触发按钮">
                {collapsibleOpen.value ? '收起' : '显示更多'}
            </Button>
            <Collapsible isOpen={collapsibleOpen} aria-label="基础 Collapsible">
                <div style={{ padding: '12px', background: 'var(--lotus-color-fill-0)' }}>
                    <TypographyText>这是任意内容，可以是段落、图片或其他组件，没有 header/itemKey 结构。</TypographyText>
                </div>
            </Collapsible>

            <TypographyText type="secondary">keepDOM（收起时保留 DOM，不销毁重建）</TypographyText>
            <Collapsible isOpen={collapsibleOpen} keepDOM aria-label="keepDOM Collapsible">
                <div style={{ padding: '12px', background: 'var(--lotus-color-fill-0)' }}>
                    <TypographyText>keepDOM=true，收起后这段内容仍在 DOM 中（只是不可见）。</TypographyText>
                </div>
            </Collapsible>

            <TypographyText type="secondary">collapseHeightAdaptive（内容真实高度小于声明的 collapseHeight 时，收起态不硬撑声明值）</TypographyText>
            <Collapsible isOpen={false} collapseHeight={200} collapseHeightAdaptive aria-label="collapseHeightAdaptive Collapsible">
                <div style={{ padding: '12px', background: 'var(--lotus-color-fill-0)' }}>
                    <TypographyText>这段内容比声明的 collapseHeight（200px）矮很多。</TypographyText>
                </div>
            </Collapsible>

            <TypographyText type="secondary">lazyRender（首次收起态不渲染内容，展开一次后即使收起也保留 DOM）</TypographyText>
            <Button onClick={() => { collapsibleLazyOpen.value = !collapsibleLazyOpen.value; }} aria-label="lazyRender Collapsible 触发按钮">
                {collapsibleLazyOpen.value ? '收起' : '展开'}
            </Button>
            <Collapsible isOpen={collapsibleLazyOpen} keepDOM lazyRender aria-label="lazyRender Collapsible">
                <div style={{ padding: '12px', background: 'var(--lotus-color-fill-0)' }}>
                    <TypographyText>lazyRender：首次挂载时不渲染，展开过一次后收起仍保留 DOM。</TypographyText>
                </div>
            </Collapsible>
        </Space>

        <Divider>List</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '24px' }}>
            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">基础用法（dataSource + renderItem）</TypographyText>
                <List
                    bordered
                    dataSource={['第一条内容', '第二条内容', '第三条内容']}
                    renderItem={(item) => <TypographyText>{item}</TypographyText>}
                    aria-label="基础 List"
                />
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">header/main/extra 模板用法</TypographyText>
                <List
                    header={<TypographyText>团队成员</TypographyText>}
                    footer={<TypographyText type="tertiary">共 2 人</TypographyText>}
                    dataSource={[
                        { name: '张三', role: '前端工程师' },
                        { name: '李四', role: '后端工程师' },
                    ]}
                    renderItem={(item) => (
                        <ListItem
                            header={<TypographyText>{item.name}</TypographyText>}
                            main={<TypographyText type="tertiary">{item.role}</TypographyText>}
                            extra={<Button size="small" theme="borderless">详情</Button>}
                        />
                    )}
                    aria-label="模板 List"
                />
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">layout=horizontal（横向排列）</TypographyText>
                <List
                    layout="horizontal"
                    dataSource={['A', 'B', 'C']}
                    renderItem={(item) => <TypographyText style={{ padding: '0 16px' }}>{item}</TypographyText>}
                    aria-label="horizontal List"
                />
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">grid 布局（响应式栅格）</TypographyText>
                <List
                    grid={{ gutter: 16, xs: 24, sm: 12, md: 8 }}
                    dataSource={['卡片一', '卡片二', '卡片三']}
                    renderItem={(item) => (
                        <Card title={item}><TypographyText>grid item 内容</TypographyText></Card>
                    )}
                    aria-label="grid List"
                />
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">grid.justify（主轴对齐，未占满整行时居中）</TypographyText>
                <List
                    grid={{ gutter: 16, span: 4, justify: 'center' }}
                    dataSource={['A', 'B', 'C']}
                    renderItem={(item) => <Card title={item}><TypographyText>{item}</TypographyText></Card>}
                    aria-label="grid justify List"
                />
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">loading（Spin 遮罩） / 空状态</TypographyText>
                <Space style={{ width: '100%', gap: '16px' }}>
                    <div style={{ flex: 1 }}>
                        <List loading bordered dataSource={['A', 'B']} renderItem={(item) => <TypographyText>{item}</TypographyText>} aria-label="loading List" />
                    </div>
                    <div style={{ flex: 1 }}>
                        <List bordered dataSource={[]} aria-label="empty List" />
                    </div>
                </Space>
            </div>
        </Space>

        <Divider>Timeline</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '24px' }}>
            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">基础用法（dataSource，type 语义色）</TypographyText>
                <Timeline
                    dataSource={[
                        { content: '创建服务现场', time: '2023-09-01 09:00', type: 'success' },
                        { content: '定位问题原因', time: '2023-09-01 10:30', type: 'ongoing' },
                        { content: '发布修复补丁', time: '2023-09-01 14:00', type: 'warning' },
                        { content: '服务恢复正常', time: '2023-09-01 15:20', type: 'default' },
                    ]}
                    aria-label="基础 Timeline"
                />
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">JSX children 用法（自定义 color / extra / dot）</TypographyText>
                <Timeline aria-label="JSX Timeline">
                    <TimelineItem index={0} time="2023-08-01" color="#722ed1" extra={<TypographyText type="tertiary">附加说明信息</TypographyText>}>
                        自定义颜色节点
                    </TimelineItem>
                    <TimelineItem index={1} time="2023-08-02" dot={<IconTickCircle style={{ color: 'var(--lotus-color-success)' }} />}>
                        自定义图标节点
                    </TimelineItem>
                    <TimelineItem index={2} time="2023-08-03" type="error">
                        错误节点
                    </TimelineItem>
                </Timeline>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">mode=alternate（左右交替）</TypographyText>
                <Timeline
                    mode="alternate"
                    dataSource={[
                        { content: '节点一（左）', time: '09:00' },
                        { content: '节点二（右）', time: '10:00' },
                        { content: '节点三（左）', time: '11:00' },
                    ]}
                    aria-label="alternate Timeline"
                />
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">mode=alternate + children 写法（不传 index）</TypographyText>
                <Timeline mode="alternate" aria-label="alternate children Timeline">
                    <TimelineItem time="09:00">子节点一</TimelineItem>
                    <TimelineItem time="10:00">子节点二</TimelineItem>
                    <TimelineItem time="11:00">子节点三</TimelineItem>
                </Timeline>
            </div>
        </Space>

        <Divider>Image</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '24px' }}>
            <div>
                <TypographyText type="secondary">基础用法（点击可预览大图）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Image
                        src="https://lf3-static.bytednsdoc.com/obj/eden-cn/ptlz_zlp/ljhwZthlaukjlkulzlp/root-web-sites/dy.png"
                        alt="示例图片"
                        width={120}
                        height={120}
                        aria-label="基础 Image"
                    />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">加载失败 fallback</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Image
                        src="data:image/png;base64,AA=="
                        width={120}
                        height={120}
                        preview={false}
                        aria-label="加载失败 Image"
                    />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">ImagePreview（多图批量预览，点击任意一张后可左右切换）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <ImagePreview>
                        <Space style={{ gap: '8px' }}>
                            <Image src="https://lf3-static.bytednsdoc.com/obj/eden-cn/ptlz_zlp/ljhwZthlaukjlkulzlp/root-web-sites/dy.png?i=1" width={80} height={80} aria-label="Group 图片一" />
                            <Image src="https://lf3-static.bytednsdoc.com/obj/eden-cn/ptlz_zlp/ljhwZthlaukjlkulzlp/root-web-sites/dy.png?i=2" width={80} height={80} aria-label="Group 图片二" />
                            <Image src="https://lf3-static.bytednsdoc.com/obj/eden-cn/ptlz_zlp/ljhwZthlaukjlkulzlp/root-web-sites/dy.png?i=3" width={80} height={80} aria-label="Group 图片三" />
                        </Space>
                    </ImagePreview>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">ImagePreview 独立使用：src 数组 + 受控显隐 + 标题/Tooltip/禁用下载/自动隐藏操作区</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button aria-label="打开独立 ImagePreview" onClick={() => { standalonePreviewVisible.value = true; }}>打开独立预览</Button>
                    <span data-testid="image-preview-log">{imagePreviewLog.value}</span>
                    <ImagePreview
                        src={[svgImage(800, 400, '#4e7cff', 'A'), svgImage(400, 800, '#36b37e', 'B'), svgImage(600, 600, '#ff8b00', 'C')]}
                        visible={standalonePreviewVisible}
                        infinite
                        showTooltip
                        disableDownload
                        viewerVisibleDelay={800}
                        previewTitle="独立预览"
                        renderHeader={(title: any) => <span class="image-preview-custom-header">{`自定义标题：${title ?? '无'}`}</span>}
                        onVisibleChange={(v: boolean) => { standalonePreviewVisible.value = v; }}
                        onChange={(i: number) => { imagePreviewLog.value = `change:${i}`; }}
                        onZoomIn={(z: number) => { imagePreviewLog.value = `zoomIn:${z}`; }}
                        onZoomOut={(z: number) => { imagePreviewLog.value = `zoomOut:${z}`; }}
                        onRatioChange={(t: string) => { imagePreviewLog.value = `ratio:${t}`; }}
                        onRotateLeft={(a: number) => { imagePreviewLog.value = `rotate:${a}`; }}
                    />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">Image preview 对象：自定义预览地址 + previewTitle + renderPreviewMenu</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Image
                        src={svgImage(120, 120, '#6a3cc6', 'T')}
                        width={80}
                        height={80}
                        aria-label="preview 对象 Image"
                        preview={{
                            src: svgImage(1600, 800, '#6a3cc6', 'Big'),
                            previewTitle: '大图标题',
                            renderPreviewMenu: (menu: any) => <div class="image-custom-menu">{`${menu.curPage}/${menu.totalNum} ${menu.zoom}%`}<button type="button" onClick={menu.onZoomIn}>自定义放大</button></div>,
                        }}
                    />
                </div>
            </div>
        </Space>

        <Divider>Carousel</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '24px' }}>
            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">基础用法（autoPlay，箭头+指示器）</TypographyText>
                <div style={{ marginTop: '8px', marginBottom: '8px' }}>
                    <Button onClick={() => { carouselMounted.value = !carouselMounted.value; }}>
                        {carouselMounted.value ? '卸载 Carousel（验证 autoPlay 定时器清理）' : '重新挂载 Carousel'}
                    </Button>
                </div>
                @if (carouselMounted.value) {
                    <div style={{ width: '400px', height: '200px' }}>
                        <Carousel
                            items={[
                                <div style={{ width: '100%', height: '100%', background: 'var(--lotus-color-primary-light-default)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}><TypographyText>第一页</TypographyText></div>,
                                <div style={{ width: '100%', height: '100%', background: 'var(--lotus-color-success-light-default)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}><TypographyText>第二页</TypographyText></div>,
                                <div style={{ width: '100%', height: '100%', background: 'var(--lotus-color-warning-light-default)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}><TypographyText>第三页</TypographyText></div>,
                            ]}
                            aria-label="基础 Carousel"
                        />
                    </div>
                }
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">animation=fade，theme=primary，indicatorType=line</TypographyText>
                <div style={{ width: '400px', height: '200px', marginTop: '8px' }}>
                    <Carousel
                        animation="fade"
                        theme="primary"
                        indicatorType="line"
                        autoPlay={false}
                        items={[
                            <div style={{ width: '100%', height: '100%', background: 'var(--lotus-color-primary-light-default)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}><TypographyText>Fade 1</TypographyText></div>,
                            <div style={{ width: '100%', height: '100%', background: 'var(--lotus-color-success-light-default)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}><TypographyText>Fade 2</TypographyText></div>,
                        ]}
                        aria-label="fade Carousel"
                    />
                </div>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">受控用法（外部按钮驱动 activeIndex）</TypographyText>
                <Space style={{ marginBottom: '8px' }}>
                    <Button onClick={() => { carouselControlledIndex.value = 0; }}>跳到第一页</Button>
                    <Button onClick={() => { carouselControlledIndex.value = 2; }}>跳到第三页</Button>
                </Space>
                <div style={{ width: '400px', height: '200px' }}>
                    <Carousel
                        activeIndex={carouselControlledIndex}
                        onChange={(index) => { carouselControlledIndex.value = index; }}
                        autoPlay={false}
                        items={[
                            <div style={{ width: '100%', height: '100%', background: 'var(--lotus-color-primary-light-default)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}><TypographyText>受控 1</TypographyText></div>,
                            <div style={{ width: '100%', height: '100%', background: 'var(--lotus-color-success-light-default)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}><TypographyText>受控 2</TypographyText></div>,
                            <div style={{ width: '100%', height: '100%', background: 'var(--lotus-color-warning-light-default)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}><TypographyText>受控 3</TypographyText></div>,
                        ]}
                        aria-label="受控 Carousel"
                    />
                </div>
            </div>
        </Space>

        <Divider>Modal</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '24px' }}>
            <div>
                <TypographyText type="secondary">基础用法</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { modalBasicVisible.value = true; }}>打开基础 Modal</Button>
                    <Modal
                        visible={modalBasicVisible}
                        title="基础 Modal"
                        width={448}
                        onOk={() => { modalBasicVisible.value = false; }}
                        onCancel={() => { modalBasicVisible.value = false; }}
                        afterClose={() => { modalAfterCloseLog.value = `afterClose 触发于 ${Date.now()}`; }}
                        aria-label="基础 Modal"
                    >
                        <TypographyText>这是 Modal 的内容区域。</TypographyText>
                    </Modal>
                    <div style={{ marginTop: '8px' }}>
                        <TypographyText type="tertiary">{modalAfterCloseLog.value}</TypographyText>
                    </div>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">自定义 footer</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { modalCustomFooterVisible.value = true; }}>打开自定义 footer Modal</Button>
                    <Modal
                        visible={modalCustomFooterVisible}
                        title="自定义 footer"
                        footer={
                            <Button theme="solid" type="danger" onClick={() => { modalCustomFooterVisible.value = false; }}>
                                我知道了
                            </Button>
                        }
                        onCancel={() => { modalCustomFooterVisible.value = false; }}
                        aria-label="自定义 footer Modal"
                    >
                        <TypographyText>只有一个自定义按钮的 footer。</TypographyText>
                    </Modal>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">Promise-aware loading（onOk 返回 Promise，1s 后自动关闭）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { modalAsyncVisible.value = true; }}>打开异步 Modal</Button>
                    <Modal
                        visible={modalAsyncVisible}
                        title="异步确认"
                        onOk={() => new Promise<void>((resolve) => {
                            setTimeout(() => {
                                modalAsyncVisible.value = false;
                                resolve();
                            }, 1000);
                        })}
                        onCancel={() => { modalAsyncVisible.value = false; }}
                        aria-label="异步 Modal"
                    >
                        <TypographyText>点击「确定」后按钮进入 loading 态，1 秒后自动关闭。</TypographyText>
                    </Modal>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">受控用法 + ESC 关闭 + centered</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { modalControlledVisible.value = true; }}>打开受控 Modal（居中，可按 ESC 关闭）</Button>
                    <Modal
                        visible={modalControlledVisible}
                        title="受控 + 居中"
                        centered
                        onOk={() => { modalControlledVisible.value = false; }}
                        onCancel={() => { modalControlledVisible.value = false; }}
                        aria-label="受控居中 Modal"
                    >
                        <TypographyText>centered 垂直居中，支持 ESC 关闭。</TypographyText>
                    </Modal>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">fullScreen 全屏模式</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { modalFullScreenVisible.value = true; }}>打开全屏 Modal</Button>
                    <Modal
                        visible={modalFullScreenVisible}
                        title="全屏 Modal"
                        fullScreen
                        onOk={() => { modalFullScreenVisible.value = false; }}
                        onCancel={() => { modalFullScreenVisible.value = false; }}
                        aria-label="全屏 Modal"
                    >
                        <TypographyText>fullScreen 模式下内容铺满视口。</TypographyText>
                    </Modal>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">size 预设对比（large + closable=false + maskClosable=false）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { modalNoMaskCloseVisible.value = true; }}>打开 large Modal（禁用遮罩点击关闭 &amp; 关闭按钮）</Button>
                    <Modal
                        visible={modalNoMaskCloseVisible}
                        title="large + 禁用遮罩关闭"
                        size="large"
                        closable={false}
                        maskClosable={false}
                        onOk={() => { modalNoMaskCloseVisible.value = false; }}
                        onCancel={() => { modalNoMaskCloseVisible.value = false; }}
                        aria-label="large 无遮罩关闭 Modal"
                    >
                        <TypographyText>点击遮罩不会关闭，也没有右上角关闭按钮，只能通过底部按钮关闭。</TypographyText>
                    </Modal>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">icon / closeIcon / footerFill（对齐 Semi，此前 lotus 完全没有实现）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { modalIconVisible.value = true; }}>打开 icon/closeIcon/footerFill Modal</Button>
                    <Modal
                        visible={modalIconVisible}
                        title="带图标 + 自定义关闭图标 + 底部按钮撑满"
                        icon={<span style={{ fontSize: '18px' }}>⚠️</span>}
                        closeIcon={<span>✕</span>}
                        footerFill
                        onOk={() => { modalIconVisible.value = false; }}
                        onCancel={() => { modalIconVisible.value = false; }}
                        aria-label="icon closeIcon footerFill Modal"
                    >
                        <TypographyText>标题左侧有自定义 icon，右上角关闭按钮用自定义 closeIcon，底部两个按钮撑满宽度。</TypographyText>
                    </Modal>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">motion=false（关闭过渡动画，对齐 Semi，此前 lotus 完全没有实现）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { modalNoMotionVisible.value = true; }}>打开 motion=false Modal</Button>
                    <Modal
                        visible={modalNoMotionVisible}
                        title="无过渡动画"
                        motion={false}
                        onOk={() => { modalNoMotionVisible.value = false; }}
                        onCancel={() => { modalNoMotionVisible.value = false; }}
                        aria-label="motion=false Modal"
                    >
                        <TypographyText>展开/收起没有 fade+scale 过渡，立即出现/消失。</TypographyText>
                    </Modal>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">keepDOM + lazyRender（对齐 Semi，此前 lotus 完全没有实现）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { modalKeepDomVisible.value = true; }}>打开 keepDOM Modal</Button>
                    <Modal
                        visible={modalKeepDomVisible}
                        title="keepDOM 关闭后内容不卸载"
                        keepDOM
                        onOk={() => { modalKeepDomVisible.value = false; }}
                        onCancel={() => { modalKeepDomVisible.value = false; }}
                        aria-label="keepDOM Modal"
                    >
                        <div aria-label="keepDOM Modal 内容标记">keepDOM 内容：关闭后这段内容仍在 DOM 中，只是隐藏。</div>
                    </Modal>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">getPopupContainer / maskFixed（对齐 Semi，此前 lotus 完全没有实现）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <div
                        ref={modalPopupContainerNode.value}
                        style={{ position: 'relative', width: '320px', height: '160px', border: '1px dashed var(--lotus-color-border)', overflow: 'hidden' }}
                    >
                        <Button onClick={() => { modalPopupContainerVisible.value = true; }}>打开挂载到虚线容器的 Modal</Button>
                        <Modal
                            visible={modalPopupContainerVisible}
                            title="挂载到自定义容器"
                            getPopupContainer={() => modalPopupContainerNode.value as HTMLElement}
                            onOk={() => { modalPopupContainerVisible.value = false; }}
                            onCancel={() => { modalPopupContainerVisible.value = false; }}
                            aria-label="getPopupContainer Modal"
                        >
                            <TypographyText>遮罩与内容都应挂载在虚线容器内部（position:absolute 相对定位）。</TypographyText>
                        </Modal>
                    </div>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">cancelButtonProps / okButtonProps（对齐 Semi，此前 lotus 完全没有实现）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { modalButtonPropsVisible.value = true; }}>打开自定义按钮 props 的 Modal</Button>
                    <Modal
                        visible={modalButtonPropsVisible}
                        title="自定义按钮 props"
                        cancelButtonProps={{ type: 'warning' }}
                        okButtonProps={{ type: 'danger' }}
                        onOk={() => { modalButtonPropsVisible.value = false; }}
                        onCancel={() => { modalButtonPropsVisible.value = false; }}
                        aria-label="cancelButtonProps okButtonProps Modal"
                    >
                        <TypographyText>取消按钮为 warning 类型，确认按钮为 danger 类型。</TypographyText>
                    </Modal>
                </div>
            </div>
        </Space>

        <Divider>SideSheet</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '24px' }}>
            <div>
                <TypographyText type="secondary">基础用法（placement=right，默认）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { sideSheetRightVisible.value = true; }}>打开右侧 SideSheet</Button>
                    <SideSheet
                        visible={sideSheetRightVisible}
                        title="右侧 SideSheet"
                        onCancel={() => { sideSheetRightVisible.value = false; }}
                        afterVisibleChange={(v) => { sideSheetAfterVisibleChangeLog.value = `afterVisibleChange(${v}) 触发于 ${Date.now()}`; }}
                        footer={
                            <Space>
                                <Button theme="light" type="tertiary" onClick={() => { sideSheetRightVisible.value = false; }}>取消</Button>
                                <Button theme="solid" type="primary" onClick={() => { sideSheetRightVisible.value = false; }}>确定</Button>
                            </Space>
                        }
                        aria-label="右侧 SideSheet"
                    >
                        <TypographyText>这是 SideSheet 的内容区域。</TypographyText>
                    </SideSheet>
                    <div style={{ marginTop: '8px' }}>
                        <TypographyText type="tertiary">{sideSheetAfterVisibleChangeLog.value}</TypographyText>
                    </div>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">placement=left</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { sideSheetLeftVisible.value = true; }}>打开左侧 SideSheet</Button>
                    <SideSheet
                        visible={sideSheetLeftVisible}
                        placement="left"
                        title="左侧 SideSheet"
                        onCancel={() => { sideSheetLeftVisible.value = false; }}
                        aria-label="左侧 SideSheet"
                    >
                        <TypographyText>从左侧滑入。</TypographyText>
                    </SideSheet>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">placement=top / bottom</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Space>
                        <Button onClick={() => { sideSheetTopVisible.value = true; }}>打开顶部 SideSheet</Button>
                        <Button onClick={() => { sideSheetBottomVisible.value = true; }}>打开底部 SideSheet</Button>
                    </Space>
                    <SideSheet
                        visible={sideSheetTopVisible}
                        placement="top"
                        title="顶部 SideSheet"
                        height={200}
                        onCancel={() => { sideSheetTopVisible.value = false; }}
                        aria-label="顶部 SideSheet"
                    >
                        <TypographyText>从顶部滑入，height=200。</TypographyText>
                    </SideSheet>
                    <SideSheet
                        visible={sideSheetBottomVisible}
                        placement="bottom"
                        title="底部 SideSheet"
                        height={200}
                        onCancel={() => { sideSheetBottomVisible.value = false; }}
                        aria-label="底部 SideSheet"
                    >
                        <TypographyText>从底部滑入，height=200。</TypographyText>
                    </SideSheet>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">keepDOM：关闭后内容不卸载，仅 CSS 隐藏</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { sideSheetKeepDomVisible.value = true; }}>打开 keepDOM SideSheet</Button>
                    <SideSheet
                        visible={sideSheetKeepDomVisible}
                        keepDOM
                        title="keepDOM SideSheet"
                        onCancel={() => { sideSheetKeepDomVisible.value = false; }}
                        aria-label="keepDOM SideSheet"
                    >
                        <TypographyText>关闭后这段内容仍在 DOM 中，只是被 display:none 隐藏。</TypographyText>
                    </SideSheet>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">size=large + closable=false + maskClosable=false</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { sideSheetNoMaskCloseVisible.value = true; }}>打开 large SideSheet（禁用遮罩点击关闭 &amp; 关闭按钮）</Button>
                    <SideSheet
                        visible={sideSheetNoMaskCloseVisible}
                        title="large + 禁用遮罩关闭"
                        size="large"
                        closable={false}
                        maskClosable={false}
                        footer={<Button theme="solid" type="primary" onClick={() => { sideSheetNoMaskCloseVisible.value = false; }}>关闭</Button>}
                        aria-label="large 无遮罩关闭 SideSheet"
                    >
                        <TypographyText>点击遮罩不会关闭，也没有右上角关闭按钮，只能通过底部按钮关闭。</TypographyText>
                    </SideSheet>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">closeIcon / motion=false（对齐 Semi，此前 lotus 完全没有实现）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { sideSheetCloseIconVisible.value = true; }}>打开 closeIcon/motion=false SideSheet</Button>
                    <SideSheet
                        visible={sideSheetCloseIconVisible}
                        title="自定义关闭图标 + 无过渡动画"
                        closeIcon={<span>✕</span>}
                        motion={false}
                        onCancel={() => { sideSheetCloseIconVisible.value = false; }}
                        aria-label="closeIcon motion SideSheet"
                    >
                        <TypographyText>右上角关闭按钮用自定义 closeIcon，展开/收起没有过渡动画。</TypographyText>
                    </SideSheet>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">getPopupContainer（对齐 Semi，此前 lotus 完全没有实现）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <div
                        ref={sideSheetPopupContainerNode.value}
                        style={{ position: 'relative', width: '320px', height: '200px', border: '1px dashed var(--lotus-color-border)', overflow: 'hidden' }}
                    >
                        <Button onClick={() => { sideSheetPopupContainerVisible.value = true; }}>打开挂载到虚线容器的 SideSheet</Button>
                        <SideSheet
                            visible={sideSheetPopupContainerVisible}
                            title="挂载到自定义容器"
                            getPopupContainer={() => sideSheetPopupContainerNode.value as HTMLElement}
                            onCancel={() => { sideSheetPopupContainerVisible.value = false; }}
                            aria-label="getPopupContainer SideSheet"
                        >
                            <TypographyText>遮罩与内容都挂载在虚线容器内部。</TypographyText>
                        </SideSheet>
                    </div>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">canVerticalSetWidth：top/bottom 放置下允许设置固定宽度（对齐 Semi，此前 lotus 完全没有实现）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button onClick={() => { sideSheetVerticalWidthVisible.value = true; }}>打开固定宽度的顶部 SideSheet</Button>
                    <SideSheet
                        visible={sideSheetVerticalWidthVisible}
                        title="top 放置 + canVerticalSetWidth + width"
                        placement="top"
                        canVerticalSetWidth
                        width={400}
                        onCancel={() => { sideSheetVerticalWidthVisible.value = false; }}
                        aria-label="canVerticalSetWidth SideSheet"
                    >
                        <TypographyText>默认 top/bottom 放置宽度铺满 100%，canVerticalSetWidth 开启后可用 width 指定固定宽度（居左，不会自动居中）。</TypographyText>
                    </SideSheet>
                </div>
            </div>
        </Space>

        <CalendarDayBoundaryDemo />
        <Divider>Calendar</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '24px' }}>
            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">week 模式：普通事件、同时段重叠事件、跨天事件、全天事件</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Calendar
                        mode="week"
                        displayValue={calendarWeekAnchor}
                        height={480}
                        markWeekend
                        onClick={(_e, value) => { calendarClickLog.value = `点击了 ${value.toLocaleString()}`; }}
                        events={[
                            { key: 'e1', start: new Date(2026, 0, 12, 9), end: new Date(2026, 0, 12, 10, 30) },
                            { key: 'e2', start: new Date(2026, 0, 12, 9), end: new Date(2026, 0, 12, 10, 30), children: <TypographyText style={{ color: 'inherit' }}>并排会议</TypographyText> },
                            { key: 'e3', start: new Date(2026, 0, 13, 22), end: new Date(2026, 0, 14, 1), children: <TypographyText style={{ color: 'inherit' }}>跨天夜间任务</TypographyText> },
                            { key: 'e4', allDay: true, start: new Date(2026, 0, 15), end: new Date(2026, 0, 16), children: <TypographyText style={{ color: 'inherit' }}>全天活动</TypographyText> },
                        ]}
                        renderEvent={(event) => <TypographyText style={{ color: 'inherit', fontSize: '12px' }}>{event.children ?? '默认事件'}</TypographyText>}
                        aria-label="week Calendar"
                    />
                    <div style={{ marginTop: '8px' }}>
                        <TypographyText type="tertiary">{calendarClickLog.value}</TypographyText>
                    </div>
                </div>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">month 模式：跨天横条事件按贪心分层布局，超出可见行数聚合为"+N 更多"（onMoreClick）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Calendar
                        mode="month"
                        displayValue={calendarMonthAnchor}
                        height={480}
                        markWeekend
                        onClick={(_e, value) => { calendarClickLog.value = `点击了 ${value.toLocaleString()}`; }}
                        onMoreClick={(_e, date, remaining) => { calendarMoreClickLog.value = `${date.getDate()} 日还有 ${remaining} 项未显示`; }}
                        onClose={() => { calendarCloseLog.value = '事件详情卡片已关闭'; }}
                        events={[
                            { key: 'm1', start: new Date(2026, 0, 5), end: new Date(2026, 0, 8), children: <TypographyText style={{ color: 'inherit', fontSize: '12px' }}>项目排期 A</TypographyText> },
                            { key: 'm2', start: new Date(2026, 0, 7), end: new Date(2026, 0, 10), children: <TypographyText style={{ color: 'inherit', fontSize: '12px' }}>项目排期 B（与 A 重叠，自动分行）</TypographyText> },
                            { key: 'm3', start: new Date(2026, 0, 20), end: new Date(2026, 0, 20), children: <TypographyText style={{ color: 'inherit', fontSize: '12px' }}>单日里程碑</TypographyText> },
                            { key: 'm4', start: new Date(2026, 0, 20), end: new Date(2026, 0, 20), children: <TypographyText style={{ color: 'inherit', fontSize: '12px' }}>第二个事件</TypographyText> },
                            { key: 'm5', start: new Date(2026, 0, 20), end: new Date(2026, 0, 20), children: <TypographyText style={{ color: 'inherit', fontSize: '12px' }}>第三个事件</TypographyText> },
                            { key: 'm6', start: new Date(2026, 0, 20), end: new Date(2026, 0, 20), children: <TypographyText style={{ color: 'inherit', fontSize: '12px' }}>第四个事件（超出应聚合为 +N）</TypographyText> },
                        ]}
                        aria-label="month Calendar"
                    />
                    <div style={{ marginTop: '8px' }}>
                        <TypographyText type="tertiary" aria-label="Calendar 更多点击日志">{calendarMoreClickLog.value}</TypographyText>
                        <TypographyText type="tertiary" aria-label="Calendar 关闭日志">{calendarCloseLog.value}</TypographyText>
                    </div>
                </div>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">day 模式（单日视图）+ showCurrTime 当前时间线 + header 自定义头部</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Calendar
                        mode="day"
                        displayValue={new Date()}
                        height={300}
                        scrollTop={480}
                        showCurrTime
                        header={<div style={{ padding: '8px 12px', fontWeight: 600 }}>今日日程</div>}
                        events={[
                            { key: 'd1', start: new Date(new Date().setHours(9, 0, 0, 0)), end: new Date(new Date().setHours(10, 30, 0, 0)), children: <TypographyText style={{ color: 'inherit' }}>晨会</TypographyText> },
                        ]}
                        aria-label="day Calendar"
                    />
                </div>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">range 模式（任意区间视图，3 天）+ renderDateDisplay 自定义表头 + allDayEventsRender 自定义全天事件区</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Calendar
                        mode="range"
                        range={[new Date(2026, 0, 12), new Date(2026, 0, 14)]}
                        height={300}
                        events={[
                            { key: 'r1', start: new Date(2026, 0, 13, 9), end: new Date(2026, 0, 13, 10), children: <TypographyText style={{ color: 'inherit' }}>区间内事件</TypographyText> },
                            { key: 'r2', allDay: true, start: new Date(2026, 0, 12), end: new Date(2026, 0, 12), children: <TypographyText style={{ color: 'inherit' }}>全天</TypographyText> },
                        ]}
                        renderDateDisplay={(date) => <TypographyText style={{ fontWeight: 600 }}>{`${date.getMonth() + 1}/${date.getDate()}`}</TypographyText>}
                        allDayEventsRender={(events) => <TypographyText type="secondary">{`共 ${events.length} 个全天事件（自定义渲染）`}</TypographyText>}
                        aria-label="range Calendar"
                    />
                </div>
            </div>
        </Space>

        <Divider>OverflowList</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '24px' }}>
            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">容器足够宽时全部显示</TypographyText>
                <div style={{ marginTop: '8px', width: '100%' }}>
                    <OverflowList
                        items={['苹果', '香蕉', '橙子']}
                        visibleItemRenderer={(item) => <Tag style={{ marginRight: '4px' }}>{item}</Tag>}
                        overflowRenderer={(overflow) => <Tag color="grey">{`+${overflow.length}`}</Tag>}
                        aria-label="宽容器 OverflowList"
                    />
                </div>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">窄容器：超出部分折叠为 "+N"（collapseFrom=end，默认）</TypographyText>
                <div style={{ marginTop: '8px', width: '260px', border: '1px dashed var(--lotus-color-border)', padding: '8px' }}>
                    <OverflowList
                        items={['标签一', '标签二', '标签三', '标签四', '标签五', '标签六']}
                        visibleItemRenderer={(item) => <Tag style={{ marginRight: '4px' }}>{item}</Tag>}
                        overflowRenderer={(overflow) => <Tag color="grey">{`+${overflow.length}`}</Tag>}
                        aria-label="窄容器 OverflowList"
                    />
                </div>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">collapseFrom=start：折叠头部、保留尾部</TypographyText>
                <div style={{ marginTop: '8px', width: '260px', border: '1px dashed var(--lotus-color-border)', padding: '8px' }}>
                    <OverflowList
                        items={['标签一', '标签二', '标签三', '标签四', '标签五', '标签六']}
                        collapseFrom="start"
                        visibleItemRenderer={(item) => <Tag style={{ marginRight: '4px' }}>{item}</Tag>}
                        overflowRenderer={(overflow) => <Tag color="grey">{`+${overflow.length}`}</Tag>}
                        aria-label="collapseFrom start OverflowList"
                    />
                </div>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">minVisibleItems=2：即使容器很窄也至少保留 2 项</TypographyText>
                <div style={{ marginTop: '8px', width: '120px', border: '1px dashed var(--lotus-color-border)', padding: '8px' }}>
                    <OverflowList
                        items={['标签一', '标签二', '标签三', '标签四']}
                        minVisibleItems={2}
                        visibleItemRenderer={(item) => <Tag style={{ marginRight: '4px' }}>{item}</Tag>}
                        overflowRenderer={(overflow) => <Tag color="grey">{`+${overflow.length}`}</Tag>}
                        aria-label="minVisibleItems OverflowList"
                    />
                </div>
            </div>

            <div style={{ width: '100%' }}>
                <TypographyText type="secondary">renderMode=scroll：横向滚动，两侧显示被滚出视野的数量</TypographyText>
                <div style={{ marginTop: '8px', width: '300px', border: '1px dashed var(--lotus-color-border)', padding: '8px' }}>
                    <OverflowList
                        renderMode="scroll"
                        items={['alarm', 'bookmark', 'camera', 'duration', 'edit', 'folder', 'gift', 'home'].map((key) => ({ key }))}
                        visibleItemRenderer={(item) => <Tag color="blue" style={{ marginRight: '8px' }}>{item.key}</Tag>}
                        overflowRenderer={(pair: any[][]) => pair.map((list, side) => <Tag class={side === 0 ? 'overflow-scroll-start' : 'overflow-scroll-end'} style={{ margin: '0 8px', flex: '0 0 auto' }}>{`+${list.length}`}</Tag>)}
                        aria-label="scroll 模式 OverflowList"
                    />
                </div>
            </div>
        </Space>

        <Divider>ScrollList</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '24px' }}>
            <div>
                <TypographyText type="secondary">wheel 模式（默认）+ cycled 循环滚动：时/分两列组合模拟时间选择器</TypographyText>
                <div style={{ marginTop: '8px', width: '200px' }}>
                    <ScrollList bodyHeight={180} header={<div style={{ display: 'flex', width: '100%' }}><div style={{ flex: 1, textAlign: 'center', padding: '4px 0' }}><TypographyText type="tertiary">时</TypographyText></div><div style={{ flex: 1, textAlign: 'center', padding: '4px 0' }}><TypographyText type="tertiary">分</TypographyText></div></div>}>
                        <ScrollItem
                            list={Array.from({ length: 24 }, (_, i) => ({ value: i, text: String(i).padStart(2, '0') }))}
                            cycled
                            selectedIndex={scrollHourIndex}
                            onSelect={(data) => { scrollHourIndex.value = data.index; }}
                            aria-label="小时选择"
                        />
                        <ScrollItem
                            list={Array.from({ length: 60 }, (_, i) => ({ value: i, text: String(i).padStart(2, '0') }))}
                            selectedIndex={scrollMinuteIndex}
                            onSelect={(data) => { scrollMinuteIndex.value = data.index; }}
                            aria-label="分钟选择"
                        />
                    </ScrollList>
                    <div style={{ marginTop: '8px' }}>
                        <TypographyText type="tertiary">{`已选：${String(scrollHourIndex.value).padStart(2, '0')}:${String(scrollMinuteIndex.value).padStart(2, '0')}`}</TypographyText>
                    </div>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">normal 模式：普通点击列表，无中心线吸附</TypographyText>
                <div style={{ marginTop: '8px', width: '120px' }}>
                    <ScrollList bodyHeight={150}>
                        <ScrollItem
                            list={['苹果', '香蕉', '橙子', '葡萄', '西瓜'].map((v) => ({ value: v, text: v }))}
                            mode="normal"
                            aria-label="水果选择"
                        />
                    </ScrollList>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">禁用项：跳过点击和吸附命中</TypographyText>
                <div style={{ marginTop: '8px', width: '120px' }}>
                    <ScrollList bodyHeight={150}>
                        <ScrollItem
                            list={[
                                { value: 0, text: '选项一' },
                                { value: 1, text: '选项二（禁用）', disabled: true },
                                { value: 2, text: '选项三' },
                                { value: 3, text: '选项四' },
                            ]}
                            aria-label="含禁用项选择"
                        />
                    </ScrollList>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">受控用法：外部按钮驱动 selectedIndex</TypographyText>
                <Space style={{ marginBottom: '8px' }}>
                    <Button onClick={() => { scrollControlledIndex.value = 0; }}>跳到第一项</Button>
                    <Button onClick={() => { scrollControlledIndex.value = 4; }}>跳到第五项</Button>
                </Space>
                <div style={{ width: '120px' }}>
                    <ScrollList bodyHeight={150}>
                        <ScrollItem
                            list={['A', 'B', 'C', 'D', 'E'].map((v) => ({ value: v, text: v }))}
                            selectedIndex={scrollControlledIndex}
                            onSelect={(data) => { scrollControlledIndex.value = data.index; }}
                            aria-label="受控选择"
                        />
                    </ScrollList>
                </div>
            </div>
        </Space>

        <Divider>Highlight</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '16px' }}>
            <div>
                <TypographyText type="secondary">基础用法：单个关键词高亮</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Highlight sourceString="The quick brown fox jumps over the lazy dog" searchWords={['fox']} aria-label="基础 Highlight" />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">多个关键词同时高亮</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Highlight sourceString="The quick brown fox jumps over the lazy dog" searchWords={['quick', 'lazy', 'dog']} aria-label="多关键词 Highlight" />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">重叠关键词自动合并（搜索 "abc" 和 "bcd"，命中 "abcd" 应合并为一段，不重复渲染）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Highlight sourceString="xxabcdxx" searchWords={['abc', 'bcd']} aria-label="重叠合并 Highlight" />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">caseSensitive：大小写敏感（搜索 "Fox" 只命中大写开头）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Highlight sourceString="Fox fox FOX" searchWords={['Fox']} caseSensitive aria-label="大小写敏感 Highlight" />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">autoEscape：关键词含正则特殊字符时按字面量匹配</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Highlight sourceString="Price: $9.99 (discounted)" searchWords={['$9.99']} aria-label="特殊字符转义 Highlight" />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">ComplexSearchWord：不同关键词各自指定高亮样式</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Highlight
                        sourceString="Error: connection failed. Warning: retry limit reached."
                        searchWords={[
                            { text: 'Error', style: { backgroundColor: 'var(--lotus-color-danger-light-default)', color: 'var(--lotus-color-danger)' } },
                            { text: 'Warning', style: { backgroundColor: 'var(--lotus-color-warning-light-default)', color: 'var(--lotus-color-warning)' } },
                        ]}
                        aria-label="ComplexSearchWord Highlight"
                    />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">component=span：非 mark 标签渲染高亮</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Highlight sourceString="Rendered with a span tag instead of mark" searchWords={['span']} component="span" aria-label="span component Highlight" />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">关键词不存在时原样显示，无高亮</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Highlight sourceString="Nothing matches here" searchWords={['xyz']} aria-label="无匹配 Highlight" />
                </div>
            </div>
        </Space>

        <Divider>Cropper</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '16px' }}>
            <div>
                <TypographyText type="secondary">基础用法：拖拽移动/缩放裁切框，滚轮缩放图片，拖拽图片平移</TypographyText>
                <div style={{ marginTop: '8px', width: '400px', height: '300px' }}>
                    <Cropper
                        src={CROPPER_DEMO_SRC}
                        style={{ width: '100%', height: '100%' }}
                        aria-label="基础 Cropper"
                        onCrop={(canvas: HTMLCanvasElement) => { cropperResultUrl.value = canvas.toDataURL(); }}
                    />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">导出预览（裁切框/缩放/旋转变化后 onCrop 实时回调）</TypographyText>
                <div style={{ marginTop: '8px', width: '200px', height: '150px', border: '1px solid var(--lotus-color-border)', display: 'flex', alignItems: 'center', justifyContent: 'center', overflow: 'hidden' }}>
                    @if (cropperResultUrl.value) {
                        <img src={cropperResultUrl.value} aria-label="Cropper 导出预览" style={{ maxWidth: '100%', maxHeight: '100%' }} />
                    }
                </div>
            </div>

            <div>
                <TypographyText type="secondary">aspectRatio 锁定宽高比 = 16/9，shape=round 圆形裁切框</TypographyText>
                <div style={{ marginTop: '8px', width: '400px', height: '300px' }}>
                    <Cropper
                        src={CROPPER_DEMO_SRC}
                        aspectRatio={16 / 9}
                        shape="round"
                        style={{ width: '100%', height: '100%' }}
                        aria-label="锁定比例 Cropper"
                    />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">实时预览 preview + cropperBoxCls/cropperBoxStyle</TypographyText>
                <div style={{ display: 'flex', gap: '12px' }}>
                    <div style={{ width: '300px', height: '200px' }}>
                        <Cropper
                            src={CROPPER_DEMO_SRC}
                            preview={() => document.querySelector('.demo-cropper-preview') as HTMLElement}
                            cropperBoxCls="demo-cropper-box-custom"
                            cropperBoxStyle={{ outline: '2px dashed rgb(255, 0, 0)' }}
                            imgProps={{ 'data-demo': 'cropper-main-img' }}
                            style={{ width: '100%', height: '100%' }}
                            aria-label="预览 Cropper"
                        />
                    </div>
                    <div class="demo-cropper-preview" style={{ width: '120px', height: '120px', background: 'var(--lotus-color-fill-1)' }} />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">受控 zoom + rotate（外部按钮驱动）</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Space style={{ marginBottom: '8px' }}>
                        <Button size="small" onClick={() => { cropperZoom.value = Math.min(3, Number((cropperZoom.value + 0.2).toFixed(2))); }}>放大</Button>
                        <Button size="small" onClick={() => { cropperZoom.value = Math.max(0.1, Number((cropperZoom.value - 0.2).toFixed(2))); }}>缩小</Button>
                        <Button size="small" onClick={() => { cropperRotate.value = (cropperRotate.value + 90) % 360; }}>旋转 90°</Button>
                        <TypographyText aria-label="Cropper zoom 值">zoom: {cropperZoom.value.toFixed(2)} / rotate: {cropperRotate.value}</TypographyText>
                    </Space>
                    <div style={{ width: '400px', height: '300px' }}>
                        <Cropper
                            src={CROPPER_DEMO_SRC}
                            zoom={cropperZoom}
                            rotate={cropperRotate}
                            onZoomChange={(z: number) => { cropperZoom.value = z; }}
                            style={{ width: '100%', height: '100%' }}
                            aria-label="受控 Cropper"
                        />
                    </div>
                </div>
            </div>

            <div>
                <TypographyText type="secondary">getCropperApi 命令式获取裁切结果</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Space style={{ marginBottom: '8px' }}>
                        <Button
                            size="small"
                            onClick={() => {
                                const canvas = cropperApiRef?.getCropperCanvas();
                                if (canvas) cropperApiResultUrl.value = canvas.toDataURL();
                            }}
                        >
                            获取裁切结果
                        </Button>
                    </Space>
                    <div style={{ width: '400px', height: '300px' }}>
                        <Cropper
                            src={CROPPER_DEMO_SRC}
                            getCropperApi={(api: CropperApi) => { cropperApiRef = api; }}
                            style={{ width: '100%', height: '100%' }}
                            aria-label="命令式 Cropper"
                        />
                    </div>
                    <div style={{ marginTop: '8px', width: '200px', height: '150px', border: '1px solid var(--lotus-color-border)', display: 'flex', alignItems: 'center', justifyContent: 'center', overflow: 'hidden' }}>
                        @if (cropperApiResultUrl.value) {
                            <img src={cropperApiResultUrl.value} aria-label="命令式 Cropper 导出预览" style={{ maxWidth: '100%', maxHeight: '100%' }} />
                        }
                    </div>
                </div>
            </div>
        </Space>

        <Divider>UserGuide</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '16px' }}>
            <div>
                <TypographyText type="secondary">popup 模式：依次高亮下方三个按钮，支持上一步/下一步/跳过，ESC 跳过，方向键切换</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Space style={{ marginBottom: '16px' }}>
                        <Button size="small" onClick={() => { userGuideVisible.value = true; }}>开始引导</Button>
                        <TypographyText aria-label="UserGuide 事件日志">{userGuideLog.value}</TypographyText>
                    </Space>
                    <Space style={{ gap: '24px' }}>
                        <span ref={(node: HTMLElement) => { userGuideStepAEl = node; }}><Button theme="light">步骤一目标</Button></span>
                        <span ref={(node: HTMLElement) => { userGuideStepBEl = node; }}><Button theme="light">步骤二目标</Button></span>
                        <span ref={(node: HTMLElement) => { userGuideStepCEl = node; }}><Button theme="light">步骤三目标</Button></span>
                    </Space>
                    <UserGuide
                        visible={userGuideVisible}
                        current={userGuideCurrent}
                        steps={[
                            { target: () => userGuideStepAEl ?? null, title: '第一步', description: '这是第一个目标元素的说明文案。', position: 'bottom' },
                            { target: () => userGuideStepBEl ?? null, title: '第二步', description: '这是第二个目标元素的说明文案，spotlightPadding 覆盖为 0。', position: 'bottom', spotlightPadding: 0 },
                            { target: () => userGuideStepCEl ?? null, title: '第三步', description: '最后一步，点击完成结束引导。', position: 'top', theme: 'primary' },
                        ]}
                        onChange={(current: number) => { userGuideCurrent.value = current; userGuideLog.value = `onChange: ${current}`; }}
                        onNext={(current: number) => { userGuideLog.value = `onNext -> ${current}`; }}
                        onPrev={(current: number) => { userGuideLog.value = `onPrev -> ${current}`; }}
                        onSkip={() => { userGuideLog.value = 'onSkip'; userGuideVisible.value = false; userGuideCurrent.value = 0; }}
                        onFinish={() => { userGuideLog.value = 'onFinish'; userGuideVisible.value = false; userGuideCurrent.value = 0; }}
                        aria-label="popup UserGuide"
                    />
                </div>
            </div>

            <div>
                <TypographyText type="secondary">modal 模式：居中弹窗轮播式介绍，无目标元素高亮</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Button size="small" onClick={() => { userGuideModalVisible.value = true; }}>打开 modal 引导</Button>
                    <UserGuide
                        mode="modal"
                        visible={userGuideModalVisible}
                        steps={[
                            { cover: <div style={{ height: '80px', background: 'var(--lotus-color-fill-0)' }} />, title: '欢迎使用 lotus', description: 'lotus 是对齐 Semi Design 能力的 Ripple 组件库。' },
                            { cover: <div style={{ height: '80px', background: 'var(--lotus-color-fill-0)' }} />, title: '功能强大', description: '涵盖基础、导航、数据录入、数据展示等多个分类的组件。' },
                            { cover: <div style={{ height: '80px', background: 'var(--lotus-color-fill-0)' }} />, title: '开始使用', description: '点击完成关闭本引导，开始探索吧。' },
                        ]}
                        onFinish={() => { userGuideModalVisible.value = false; }}
                        onSkip={() => { userGuideModalVisible.value = false; }}
                        aria-label="modal UserGuide"
                    />
                </div>
            </div>
        </Space>

        <Divider />

        <Divider>带文字的分割线</Divider>

        <Divider dashed align="left">左对齐虚线</Divider>

        <Row gutter={16}>
            <Col span={24} md={12} lg={8}>
                <div style={{ background: 'var(--lotus-color-fill-0)', padding: '16px' }}>Col A</div>
            </Col>
            <Col span={24} md={12} lg={8}>
                <div style={{ background: 'var(--lotus-color-fill-0)', padding: '16px' }}>Col B</div>
            </Col>
            <Col span={24} md={24} lg={8}>
                <div style={{ background: 'var(--lotus-color-fill-0)', padding: '16px' }}>Col C</div>
            </Col>
        </Row>

        <Divider>Grid：pull / push / span=0</Divider>

        <Row>
            <Col span={18} push={6}>
                <div style={{ background: 'var(--lotus-color-fill-0)', padding: '16px' }}>col-18 push-6</div>
            </Col>
            <Col span={6} pull={18}>
                <div style={{ background: 'var(--lotus-color-fill-0)', padding: '16px' }}>col-6 pull-18</div>
            </Col>
        </Row>

        <Row>
            <Col span={12}>
                <div style={{ background: 'var(--lotus-color-fill-0)', padding: '16px' }}>col-12（可见）</div>
            </Col>
            <Col span={0}>
                <div style={{ background: 'var(--lotus-color-fill-0)', padding: '16px' }}>col-0（应隐藏）</div>
            </Col>
            <Col span={12}>
                <div style={{ background: 'var(--lotus-color-fill-0)', padding: '16px' }}>col-12（可见）</div>
            </Col>
        </Row>

        <Divider>Avatar：尺寸</Divider>

        <Space align="center">
            <Avatar size="extra-extra-small" alt="User">U</Avatar>
            <Avatar size="extra-small" alt="User">U</Avatar>
            <Avatar size="small" alt="User">U</Avatar>
            <Avatar size="default" alt="User">U</Avatar>
            <Avatar size="medium" alt="User">U</Avatar>
            <Avatar size="large" alt="User">U</Avatar>
            <Avatar size="extra-large" alt="User">U</Avatar>
        </Space>

        <Divider>Avatar：颜色</Divider>

        <Space>
            <Avatar alt="Alice Swift">AS</Avatar>
            <Avatar color="red" alt="Bob Matteo">BM</Avatar>
            <Avatar color="light-blue" alt="Taylor Joy">TJ</Avatar>
            <Avatar color="white" alt="White">W</Avatar>
        </Space>

        <Divider>Avatar：形状 / 图片 / 自适应字符</Divider>

        <Space align="center">
            <Avatar shape="square" color="amber" alt="User">U</Avatar>
            <Avatar gap={4} color="green">Lotus</Avatar>
            <Avatar
                alt="avatar image"
                src="https://lf3-static.bytednsdoc.com/obj/eden-cn/ptlz_zlp/ljhwZthlaukjlkulzlp/root-web-sites/dy.png"
                imgAttr={{ loading: 'lazy', 'data-testid': 'avatar-img-attr' }}
            />
        </Space>

        <Divider>Avatar：额外边框 / 动效 / Slot</Divider>

        <Space align="center">
            <Avatar color="amber" border alt="border">T</Avatar>
            <Avatar color="amber" border={{ motion: true }} contentMotion alt="border-motion">T</Avatar>
            <Avatar
                color="amber"
                size="large"
                topSlot={{ text: '直播', gradientStart: 'rgb(255,23,100)', gradientEnd: 'rgb(237,52,148)' }}
                alt="top-slot"
            >
                T
            </Avatar>
            <Avatar
                color="amber"
                size="large"
                bottomSlot={{ shape: 'square', bgColor: '#FE2C55', text: '直播中' }}
                alt="bottom-slot"
            >
                T
            </Avatar>
        </Space>

        <Divider>AvatarGroup</Divider>

        <AvatarGroup
            maxCount={3}
            items={([
                { color: 'red', alt: 'Lisa LeBlanc', children: 'LL' },
                { alt: 'Caroline Xiao', children: 'CX' },
                { color: 'amber', alt: 'Rafal Matin', children: 'RM' },
                { color: 'green', alt: 'Zank Lance', children: 'ZL' },
                { color: 'blue', alt: 'Youself Zhang', children: 'YZ' },
            ]) as AvatarGroupItem[]}
        />

        <Divider>Layout：三行布局</Divider>

        <Layout style={{ border: '1px solid var(--lotus-color-border)' }}>
            <Header style={{ height: '64px', lineHeight: '64px', background: 'var(--lotus-color-fill-0)', textAlign: 'center' }}>Header</Header>
            <Content style={{ height: '120px', lineHeight: '120px', textAlign: 'center' }}>Content</Content>
            <Footer style={{ height: '64px', lineHeight: '64px', background: 'var(--lotus-color-fill-0)', textAlign: 'center' }}>Footer</Footer>
        </Layout>

        <Divider>Layout：侧边栏布局</Divider>

        <Layout style={{ border: '1px solid var(--lotus-color-border)' }} hasSider>
            <Sider style={{ width: '120px', background: 'var(--lotus-color-fill-2)' }}>Sider</Sider>
            <Layout>
                <Header style={{ height: '64px', lineHeight: '64px', background: 'var(--lotus-color-fill-0)', textAlign: 'center' }}>Header</Header>
                <Content style={{ height: '120px', lineHeight: '120px', textAlign: 'center' }}>Content</Content>
                <Footer style={{ height: '64px', lineHeight: '64px', background: 'var(--lotus-color-fill-0)', textAlign: 'center' }}>Footer</Footer>
            </Layout>
        </Layout>

        <Divider>Tooltip：位置 + 触发方式</Divider>

        <Space>
            <Tooltip content="hover 触发" position="top">
                <Button theme="solid">hover top</Button>
            </Tooltip>
            <Tooltip content="点击触发" trigger="click" position="bottom">
                <Button theme="solid" type="secondary">click bottom</Button>
            </Tooltip>
            <Tooltip content="左侧展示" position="left">
                <Button theme="solid" type="tertiary">left</Button>
            </Tooltip>
            <Tooltip content="右侧展示" position="right">
                <Button theme="solid" type="warning">right</Button>
            </Tooltip>
            <Tooltip content="condition=false 不响应" condition={false}>
                <Button theme="outline">condition off</Button>
            </Tooltip>
        </Space>

        <Divider>Tooltip：motion（fade+scale 过渡动画，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space>
            <Tooltip content="默认开启 motion" trigger="click">
                <Button aria-label="Tooltip motion 默认示例触发器">motion 默认</Button>
            </Tooltip>
            <Tooltip content="motion 关闭" trigger="click" motion={false}>
                <Button aria-label="Tooltip motion 关闭示例触发器">motion=false</Button>
            </Tooltip>
        </Space>

        <Divider>Tooltip：交互细节（对齐 Semi）</Divider>

        <Space wrap>
            <Tooltip content={<a href="#tooltip-hover-link">浮层内链接</a>}>
                <Button aria-label="Tooltip hover 浮层示例触发器">移入浮层保持打开</Button>
            </Tooltip>
            <Tooltip content="clickTriggerToHide 浮层" trigger="click" clickTriggerToHide>
                <Button aria-label="Tooltip clickTriggerToHide 示例触发器">clickTriggerToHide</Button>
            </Tooltip>
            <Tooltip content="clickToHide 浮层" trigger="click" clickToHide>
                <Button aria-label="Tooltip clickToHide 示例触发器">clickToHide</Button>
            </Tooltip>
            <Tooltip
                content={<Button size="small">浮层按钮</Button>}
                trigger="click"
                closeOnEsc
                returnFocusOnClose
                onEscKeyDown={() => { tooltipEscCount.value++; }}
                afterClose={() => { tooltipAfterCloseCount.value++; }}
            >
                <Button aria-label="Tooltip closeOnEsc 示例触发器">closeOnEsc</Button>
            </Tooltip>
            <span data-testid="tooltip-esc-count">{`esc:${tooltipEscCount.value} afterClose:${tooltipAfterCloseCount.value}`}</span>
            <Tooltip content="禁用按钮上的提示">
                <Button disabled aria-label="Tooltip wrapWhenSpecial 示例触发器">disabled 按钮</Button>
            </Tooltip>
            <Tooltip content="自定义 role 与 id" role="dialog" wrapperId="tooltip-custom-id" wrapperClassName="tooltip-custom-wrapper" trigger="click">
                <Button aria-label="Tooltip role 示例触发器">role=dialog</Button>
            </Tooltip>
            <Tooltip content="自定义箭头" trigger="click" showArrow={<span class="tooltip-custom-arrow">▼</span>}>
                <Button aria-label="Tooltip 自定义箭头示例触发器">自定义箭头</Button>
            </Tooltip>
        </Space>

        <Divider>Popover：任意 JSX 内容 + click 触发</Divider>

        <Space>
            <Popover
                trigger="click"
                content={
                    <div style={{ width: '200px' }}>
                        <p style={{ margin: '0 0 8px' }}>自定义卡片内容</p>
                        <Tag color="green">支持任意 JSX</Tag>
                    </div>
                }
            >
                <Button theme="solid">click 打开卡片</Button>
            </Popover>
            <Popover content="hover 触发 popover" showArrow>
                <Button theme="solid" type="secondary">hover + 箭头</Button>
            </Popover>
        </Space>

        <Divider>Popover：arrowPointAtCenter/stopPropagation/onClickOutSide/onEscKeyDown（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space>
            <Popover content="箭头指向元素中心（默认）" showArrow arrowPointAtCenter position="bottomLeft">
                <Button theme="solid">arrowPointAtCenter=true</Button>
            </Popover>
            <Popover content="箭头挪向边缘" showArrow arrowPointAtCenter={false} position="bottom">
                <Button theme="solid" type="secondary">arrowPointAtCenter=false</Button>
            </Popover>
            <Popover
                trigger="click"
                content={<div style={{ padding: '4px' }}>点击外部会触发 onClickOutSide</div>}
                onClickOutSide={() => console.log('popover onClickOutSide fired')}
                onEscKeyDown={() => console.log('popover onEscKeyDown fired')}
            >
                <Button theme="solid" type="tertiary">onClickOutSide/onEscKeyDown</Button>
            </Popover>
            <Popover
                trigger="click"
                stopPropagation
                clickToHide
                content={<div style={{ padding: '4px' }} onClick={() => console.log('popover content clicked')}>点我关闭（clickToHide）</div>}
            >
                <Button theme="solid" type="warning">clickToHide</Button>
            </Popover>
        </Space>

        <Divider>Popover：motion（fade+scale 过渡动画，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space>
            <Popover trigger="click" content="默认开启 motion" aria-label="Popover motion 默认示例">
                <Button aria-label="Popover motion 默认示例触发器">motion 默认</Button>
            </Popover>
            <Popover trigger="click" motion={false} content="motion 关闭" aria-label="Popover motion 关闭示例">
                <Button aria-label="Popover motion 关闭示例触发器">motion=false</Button>
            </Popover>
        </Space>

        <Divider>Popover：交互细节（对齐 Semi）</Divider>

        <Space>
            <Popover content={<a href="#popover-hover-link">Popover 浮层内链接</a>}>
                <Button aria-label="Popover hover 浮层示例触发器">移入浮层保持打开</Button>
            </Popover>
            <Popover trigger="click" clickTriggerToHide content="clickTriggerToHide 卡片">
                <Button aria-label="Popover clickTriggerToHide 示例触发器">clickTriggerToHide</Button>
            </Popover>
            <Popover
                trigger="click"
                showArrow
                contentClassName="popover-custom-content"
                arrowStyle={{ backgroundColor: 'rgb(255, 0, 0)', borderColor: 'rgb(0, 0, 255)' }}
                afterClose={() => { popoverAfterCloseCount.value++; }}
                content={<Button size="small">Popover 浮层按钮</Button>}
            >
                <Button aria-label="Popover afterClose 示例触发器">afterClose/arrowStyle</Button>
            </Popover>
            <span data-testid="popover-after-close-count">{`afterClose:${popoverAfterCloseCount.value}`}</span>
        </Space>

        <Divider>Breadcrumb：基础 + 图标 + 自定义分隔符</Divider>

        <Breadcrumb
            routes={['首页', '组件', '导航', '面包屑']}
            onClick={(route) => console.log('breadcrumb clicked', route.name)}
        />
        <div style={{ marginTop: '12px' }}>
            <Breadcrumb separator=">" routes={['首页', '组件', '当前页']} />
        </div>

        <Divider>Breadcrumb：折叠（7 级，maxItemCount=4）</Divider>

        <Breadcrumb routes={['首页', '当层级很多的时候', '又一层', '再一层', '上上一层', '上一层', '详情页']} />

        <Divider>Breadcrumb：moreType=popover</Divider>

        <Breadcrumb
            moreType="popover"
            routes={['首页', '当层级很多的时候', '又一层', '再一层', '上上一层', '上一层', '详情页']}
        />

        <Divider>Breadcrumb：showTooltip 截断</Divider>

        <div style={{ marginBottom: '8px' }}>默认行为（150px 截断+Tooltip）</div>
        <Breadcrumb routes={['首页', '当这个页面标题很长很长很长时需要省略', '详情页']} />
        <div style={{ marginTop: '12px', marginBottom: '8px' }}>不截断</div>
        <Breadcrumb showTooltip={{ width: 'auto' }} routes={['首页', '当这个页面标题很长很长很长时需要省略', '详情页']} />
        <div style={{ marginTop: '12px', marginBottom: '8px' }}>从中间截断</div>
        <Breadcrumb showTooltip={{ ellipsisPos: 'middle' }} routes={['首页', '当这个页面标题很长很长很长时需要省略', '详情页']} />

        <Divider>Breadcrumb：activeIndex（指定非最后一项为当前页）</Divider>

        <Breadcrumb activeIndex={1} routes={['首页', '组件（当前页）', '导航', '面包屑']} aria-label="Breadcrumb activeIndex 示例" />

        <Divider>Skeleton：基础元素</Divider>

        <Space>
            <SkeletonAvatar />
            <SkeletonImage style={{ width: '80px', height: '80px' }} />
            <SkeletonTitle style={{ width: '120px' }} />
            <SkeletonButton />
        </Space>
        <SkeletonParagraph rows={3} style={{ width: '240px', marginTop: '12px' }} aria-label="Skeleton 基础元素 Paragraph" />

        <Divider>Skeleton：loading 切换</Divider>

        <Skeleton loading={true} placeholder={<SkeletonAvatar />} aria-label="Skeleton loading 切换">
            <Avatar color="blue">U</Avatar>
        </Skeleton>

        <Divider>Skeleton：加载动画（active）</Divider>

        <Skeleton
            active
            loading={true}
            aria-label="Skeleton 加载动画（active）"
            placeholder={
                <div style={{ display: 'flex', alignItems: 'flex-start' }}>
                    <SkeletonAvatar style={{ marginRight: '12px' }} />
                    <div>
                        <SkeletonTitle style={{ width: '120px', marginBottom: '12px', marginTop: '12px' }} />
                        <SkeletonParagraph style={{ width: '240px' }} rows={3} />
                    </div>
                </div>
            }
        >
            <div>已加载完成</div>
        </Skeleton>

        <Divider>Nav：基础垂直导航 + 多级 SubNav</Divider>

        <div style={{ width: '240px', height: '360px', border: '1px solid var(--lotus-color-border)' }}>
            <Nav
                header={{ text: 'Lotus UI', logo: <span style={{ fontSize: '20px' }}>🌸</span> }}
                items={verticalNavItems}
                defaultSelectedKeys={['home']}
                footer={{ collapseButton: true }}
                onSelect={(data) => console.log('nav select', data)}
                onCollapseChange={(collapsed) => console.log('nav collapse', collapsed)}
            />
        </div>

        <Divider>Nav：折叠态（isCollapsed）</Divider>

        <div style={{ width: '60px', height: '360px', border: '1px solid var(--lotus-color-border)' }}>
            <Nav items={verticalNavItems} defaultSelectedKeys={['home']} isCollapsed={true} />
        </div>

        <Divider>Nav：折叠态 + getPopupContainer + subNavOpenDelay/subNavCloseDelay + expandIcon</Divider>

        <div id="nav-popup-container" style={{ width: '60px', height: '360px', border: '1px solid var(--lotus-color-border)', position: 'relative' }}>
            <Nav
                items={verticalNavItems}
                defaultSelectedKeys={['home']}
                isCollapsed={true}
                getPopupContainer={() => document.getElementById('nav-popup-container')}
                subNavOpenDelay={0}
                subNavCloseDelay={0}
                expandIcon={<span aria-label="自定义展开图标">▸</span>}
                aria-label="Nav 折叠态高级配置示例"
            />
        </div>

        <Divider>Nav：水平模式（mode=horizontal）</Divider>

        <div style={{ border: '1px solid var(--lotus-color-border)' }}>
            <Nav mode="horizontal" items={verticalNavItems} defaultSelectedKeys={['home']} />
        </div>

        <Divider>Nav：renderWrapper（模拟路由集成）</Divider>

        <div style={{ width: '240px', height: '200px', border: '1px solid var(--lotus-color-border)' }}>
            <Nav
                items={verticalNavItems}
                defaultSelectedKeys={['home']}
                renderWrapper={({ itemElement, isSubNav, item }) => (
                    <div data-router-wrapped={item.itemKey} data-is-subnav={isSubNav}>{itemElement}</div>
                )}
            />
        </div>

        <Divider>Dropdown：基础用法</Divider>

        <Dropdown
            trigger="click"
            position="bottomLeft"
            render={
                <DropdownMenu>
                    <DropdownTitle>分组一</DropdownTitle>
                    <DropdownItem icon={<span>📦</span>}>选项 1</DropdownItem>
                    <DropdownItem icon={<span>⚙️</span>}>选项 2</DropdownItem>
                    <DropdownItem disabled icon={<span>🚫</span>}>禁用项</DropdownItem>
                    <DropdownDivider />
                    <DropdownTitle>分组二</DropdownTitle>
                    <DropdownItem type="warning">警告项</DropdownItem>
                    <DropdownItem type="danger">危险项</DropdownItem>
                </DropdownMenu>
            }
        >
            <Button theme="outline" type="tertiary">点击展开菜单</Button>
        </Dropdown>

        <Divider>Dropdown：menu 数组配置 + showTick + contentClassName</Divider>

        <Dropdown
            trigger="click"
            showTick
            contentClassName="dropdown-menu-demo"
            menu={[
                { node: 'title', name: '排序方式' },
                { node: 'item', name: '按时间', active: true, onClick: () => { dropdownMenuClicked.value = '按时间'; } },
                { node: 'item', name: '按热度', onClick: () => { dropdownMenuClicked.value = '按热度'; } },
                { node: 'divider' },
                { node: 'item', name: '不可用', disabled: true },
            ]}
        >
            <Button aria-label="Dropdown menu 数组示例触发器">menu 数组</Button>
        </Dropdown>
        <span data-testid="dropdown-menu-clicked">{dropdownMenuClicked.value}</span>

        <Divider>Nav：JSX 写法（children 组合）</Divider>

        <div style={{ width: '260px', border: '1px solid var(--lotus-color-border)' }}>
            <Nav
                bodyStyle={{ height: '200px' }}
                defaultOpenKeys={['user', 'union-management']}
                onSelect={(data) => console.log('jsx nav select', data)}
            >
                <NavHeader logo={<span style={{ fontSize: '20px' }}>🌸</span>} text="Lotus 运营后台" />
                <NavItem itemKey="union" text="活动管理" />
                <NavSub itemKey="user" text="用户管理">
                    <NavItem itemKey="active" text="活跃用户" />
                    <NavItem itemKey="negative" text="非活跃用户" />
                </NavSub>
                <NavSub itemKey="union-management" text="任务管理">
                    <NavItem itemKey="notice" text="任务设置" />
                    <NavItem itemKey="query" text="任务查询" />
                </NavSub>
                <NavFooter collapseButton />
            </Nav>
        </div>

        <Divider>Nav：limitIndent=false 按层级缩进</Divider>

        <div style={{ width: '260px', border: '1px solid var(--lotus-color-border)' }}>
            <Nav
                limitIndent={false}
                defaultOpenKeys={['job', 'mission1']}
                items={[
                    { itemKey: 'user', text: '用户管理', icon: <span>👤</span> },
                    {
                        text: '任务平台',
                        icon: <span>📋</span>,
                        itemKey: 'job',
                        items: [
                            '任务管理',
                            {
                                text: '任务1',
                                icon: <span>📄</span>,
                                itemKey: 'mission1',
                                items: ['任务2', { text: '任务3拆解', itemKey: 'mission3', items: ['子任务1', '子任务2'] }],
                            },
                        ],
                    },
                ]}
            />
        </div>

        <Divider>Typography：Title 六级标题</Divider>

        <div>
            <TypographyTitle heading={1}>一级标题</TypographyTitle>
            <TypographyTitle heading={2}>二级标题</TypographyTitle>
            <TypographyTitle heading={3}>三级标题</TypographyTitle>
            <TypographyTitle heading={4}>四级标题</TypographyTitle>
            <TypographyTitle heading={5}>五级标题</TypographyTitle>
            <TypographyTitle heading={6}>六级标题</TypographyTitle>
        </div>

        <Divider>Typography：Text 类型 / 修饰</Divider>

        <Space wrap>
            <TypographyText>默认文本</TypographyText>
            <TypographyText type="secondary">次要文本</TypographyText>
            <TypographyText type="tertiary">三级文本</TypographyText>
            <TypographyText type="warning">警示文本</TypographyText>
            <TypographyText type="danger">危险文本</TypographyText>
            <TypographyText mark>标记文本</TypographyText>
            <TypographyText code>code 文本</TypographyText>
            <TypographyText delete>删除线文本</TypographyText>
            <TypographyText underline>下划线文本</TypographyText>
            <TypographyText strong>加粗文本</TypographyText>
            <TypographyText disabled>禁用文本</TypographyText>
            <TypographyText link={{ href: 'https://example.com', target: '_blank' }}>链接文本</TypographyText>
        </Space>

        <Divider>Typography：Text 可复制 / 省略</Divider>

        <Space vertical align="start">
            <TypographyText copyable children="点击右侧图标可复制这段文本" onClick={() => console.log('typography text clicked')} />
            <div style={{ width: '160px' }}>
                <TypographyText ellipsis={{ showTooltip: true }} children="这是一段很长很长很长很长很长很长的文本，用于测试末尾省略效果" />
            </div>
            <div style={{ width: '160px' }}>
                <TypographyText ellipsis={{ pos: 'middle' }} children="这是一段很长很长很长很长很长很长的文本，用于测试中间省略效果" />
            </div>
        </Space>

        <Divider>Typography：Paragraph</Divider>

        <div style={{ maxWidth: '480px' }}>
            <TypographyParagraph>
                这是一段默认间距的段落文本，用于展示 Paragraph 组件在正常场景下的排版效果，包含较长的中文内容以便观察折行表现。
            </TypographyParagraph>
            <TypographyParagraph spacing="extended">
                这是一段宽松行距的段落文本（spacing="extended"），行间距会更大，适合大段正文阅读场景。
            </TypographyParagraph>
            <TypographyParagraph
                ellipsis={{ rows: 2, expandable: true }}
                children="这是一段可展开收起的多行省略段落文本，默认只显示两行，点击展开按钮后可以看到完整内容，这段文本足够长以触发多行截断效果。"
            />
        </div>

        <Divider>Typography：Numeral 数值格式化</Divider>

        <Space vertical align="start">
            <TypographyNumeral rule="percentages" precision={2} aria-label="百分比格式化" children="0.4567" />
            <TypographyNumeral rule="bytes-decimal" precision={2} aria-label="字节格式化（十进制）" children="1500000" />
            <TypographyNumeral rule="exponential" truncate="floor" precision={2} aria-label="科学计数法格式化" children="Total revenue: $ 1992.15" />
        </Space>

        <Divider>Typography：component 自定义渲染元素</Divider>

        <Space vertical align="start">
            <TypographyText component="div" aria-label="Text 渲染为 div">Text 渲染为 div（默认应为 span）</TypographyText>
            <TypographyTitle heading={3} component="div" aria-label="Title 渲染为 div">Title heading=3 但渲染为 div（默认应为 h3）</TypographyTitle>
            <TypographyParagraph component="span" aria-label="Paragraph 渲染为 span">Paragraph 渲染为 span（默认应为 p）</TypographyParagraph>
        </Space>

        <Divider>Input：基本 / 尺寸 / 禁用</Divider>

        <Space vertical align="start">
            <Input defaultValue="默认值" placeholder="请输入" onChange={(v: string) => console.log('input changed', v)} />
            <Space>
                <Input size="large" placeholder="large" />
                <Input size="default" placeholder="default" />
                <Input size="small" placeholder="small" />
            </Space>
            <Input disabled defaultValue="禁用状态" aria-label="禁用 Input" />
            <Input borderless defaultValue="无边框模式" aria-label="无边框 Input" />
        </Space>

        <Divider>Input：前后缀 / 前后置标签 / 清除 / 密码</Divider>

        <Space vertical align="start">
            <Input prefix="￥" suffix="RMB" placeholder="金额" />
            <Input addonBefore="https://" addonAfter=".com" placeholder="example" />
            <Input showClear defaultValue="hover 或 focus 时可清除" aria-label="可清除 Input" />
            <Input mode="password" defaultValue="secret123" aria-label="密码 Input" />
        </Space>

        <Divider>Input：校验状态 / 受控组件</Divider>

        <Space vertical align="start">
            <Input validateStatus="warning" defaultValue="警示状态" aria-label="警示状态 Input" />
            <Input validateStatus="error" defaultValue="错误状态" aria-label="错误状态 Input" />
            <Input value={inputControlledValue} onChange={(v: string) => { inputControlledValue.value = v; }} placeholder="受控组件" />
        </Space>

        <Divider>Input：受控（外部按钮驱动，非本组件自身交互触发）</Divider>

        <Space>
            <Input value={inputExternalControlledValue} onChange={(v: string) => { inputExternalControlledValue.value = v; }} placeholder="外部按钮驱动" aria-label="Input 外部受控示例" />
            <Button onClick={() => { inputExternalControlledValue.value = inputExternalControlledValue.value + '!'; }}>追加感叹号</Button>
        </Space>

        <Divider>Input：aria-* / clearIcon / getValueLength / getInputApi（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start">
            <Input
                aria-label="带完整 ARIA 属性的输入框"
                aria-describedby="input-aria-hint"
                aria-labelledby="input-aria-label-el"
                aria-required
                aria-invalid="true"
                defaultValue="ARIA 属性透传"
            />
            <Input clearIcon={<IconTickCircle />} showClear defaultValue="自定义清除图标" aria-label="自定义清除图标输入框" />
            <Input
                maxLength={5}
                getValueLength={(v: string) => [...v].length}
                defaultValue=""
                placeholder="按 Unicode 码位计数，最多 5 个"
                aria-label="getValueLength 输入框"
            />
            <Space>
                <Input getInputApi={(api) => { inputImperativeApi = api; }} placeholder="命令式 focus/blur" aria-label="getInputApi 输入框" />
                <Button onClick={() => inputImperativeApi?.focus()}>聚焦</Button>
                <Button onClick={() => inputImperativeApi?.blur()}>失焦</Button>
            </Space>
            <Input readOnly defaultValue="只读内容不可编辑" aria-label="readOnly 输入框" />
        </Space>

        <Divider>TextArea：多行输入框</Divider>

        <Space vertical align="start">
            <div style={{ width: '360px' }}>
                <TextArea defaultValue="默认多行文本内容" rows={4} aria-label="默认 TextArea" onChange={(v: string) => console.log('textarea changed', v)} />
            </div>
            <div style={{ width: '360px' }}>
                <TextArea placeholder="自动扩展高度" autosize={{ minRows: 2, maxRows: 6 }} />
            </div>
            <div style={{ width: '360px' }}>
                <TextArea placeholder="带字数统计与清除按钮" maxCount={50} showClear defaultValue="可清除且带字数统计" />
            </div>
        </Space>

        <Divider>TextArea：受控（外部按钮驱动）</Divider>

        <Space vertical align="start">
            <div style={{ width: '360px' }}>
                <TextArea value={textAreaControlledValue} onChange={(v: string) => { textAreaControlledValue.value = v; }} rows={3} aria-label="TextArea 外部受控示例" />
            </div>
            <Button onClick={() => { textAreaControlledValue.value = textAreaControlledValue.value + '\n新增一行'; }}>追加一行</Button>
        </Space>

        <Divider>TextArea：aria-* / getValueLength / getTextAreaApi（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start">
            <div style={{ width: '360px' }}>
                <TextArea
                    aria-label="带完整 ARIA 属性的多行输入框"
                    aria-describedby="textarea-aria-hint"
                    aria-required
                    defaultValue="ARIA 属性透传"
                    rows={2}
                />
            </div>
            <Space>
                <TextArea getTextAreaApi={(api) => { textAreaImperativeApi = api; }} rows={2} placeholder="命令式 focus/blur" aria-label="getTextAreaApi 多行输入框" />
                <Button onClick={() => textAreaImperativeApi?.focus()}>聚焦</Button>
                <Button onClick={() => textAreaImperativeApi?.blur()}>失焦</Button>
            </Space>
            <TextArea readonly rows={2} defaultValue="只读多行内容不可编辑" aria-label="readonly 多行输入框" />
        </Space>

        <Divider>TextArea：validateStatus/autoFocus/showCounter（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '12px' }}>
            <div style={{ width: '360px' }}>
                <TextArea validateStatus="error" rows={2} defaultValue="校验错误态样式" aria-label="TextArea validateStatus 示例" />
            </div>
            <div style={{ width: '360px' }}>
                <TextArea showCounter rows={2} defaultValue="不传 maxCount 也单独显示字符计数" aria-label="TextArea showCounter 示例" />
            </div>
            <div style={{ width: '360px' }}>
                <TextArea autoFocus rows={2} placeholder="挂载后自动聚焦" aria-label="TextArea autoFocus 示例" />
            </div>
        </Space>

        <Divider>TextArea：showLineNumber 行号栏（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '360px' }}>
            <TextArea
                showLineNumber
                rows={6}
                defaultValue={'第一行\n第二行较长内容用于测试自动换行时行号是否跟随视觉行对齐用于测试自动换行\n第三行'}
                aria-label="TextArea showLineNumber 示例"
            />
        </div>

        <Divider>Icons：@lotus/icons 验证图标</Divider>

        <Space style={{ fontSize: '24px' }}>
            <IconClose />
            <IconPlus />
            <IconSearch />
            <IconSetting />
            <IconTickCircle />
        </Space>
        <Space style={{ marginTop: '12px', fontSize: '16px', color: 'var(--lotus-color-danger)' }}>
            <IconClose />
            <IconTickCircle style={{ color: 'var(--lotus-color-success)' }} />
        </Space>
        <Space style={{ marginTop: '12px', fontSize: '32px' }}>
            <IconAiBellLevel3 style={{ color: 'var(--lotus-color-primary)' }} />
            <IconTagLab />
            <IconTable />
            <IconLotusLogo style={{ color: 'var(--lotus-color-primary)' }} />
        </Space>
        {/* mask id 唯一化验证：同一页面渲染多个 IconAvatar 实例，确认每个 mask 互不干扰。 */}
        <Space style={{ marginTop: '12px', fontSize: '48px' }}>
            <IconAvatarLab />
            <IconAvatarLab />
            <IconAvatarLab />
        </Space>

        <Divider>Checkbox：基本 / 辅助文本 / 禁用 / indeterminate</Divider>

        <Space vertical align="start">
            <Checkbox onChange={(c: boolean) => console.log('checkbox changed', c)}>示例</Checkbox>
            <Checkbox extra="Lotus 是由社区共同设计开发并维护的组件库">带辅助文本</Checkbox>
            <Checkbox defaultChecked={false} disabled>禁用未选中</Checkbox>
            <Checkbox defaultChecked disabled>禁用已选中</Checkbox>
            <Checkbox indeterminate>indeterminate</Checkbox>
        </Space>

        <Divider>Checkbox：受控</Divider>

        <Space>
            <Checkbox
                checked={checkboxControlledChecked}
                onChange={(c: boolean) => { checkboxControlledChecked.value = c; }}
            >
                受控示例
            </Checkbox>
            <Button onClick={() => { checkboxControlledChecked.value = !checkboxControlledChecked.value; }}>切换</Button>
        </Space>

        <Divider>Checkbox：addonId/extraId/getCheckboxApi（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space>
            <Checkbox addonId="checkbox-addon-id-demo" extraId="checkbox-extra-id-demo" extra="自定义 addonId/extraId">
                自定义 id 示例
            </Checkbox>
            <Checkbox getCheckboxApi={(api) => { checkboxImperativeApi = api; }}>命令式 focus/blur</Checkbox>
            <Button onClick={() => checkboxImperativeApi?.focus()}>聚焦</Button>
            <Button onClick={() => checkboxImperativeApi?.blur()}>失焦</Button>
        </Space>

        <Divider>Checkbox：id/onMouseEnter/onMouseLeave/role+tabIndex/单独设置 type（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space>
            <Checkbox id="checkbox-id-demo" aria-label="Checkbox id 示例">带 id 的示例</Checkbox>
            <Checkbox
                onMouseEnter={() => { checkboxHoverLog.value = 'onMouseEnter'; }}
                onMouseLeave={() => { checkboxHoverLog.value = 'onMouseLeave'; }}
                aria-label="Checkbox hover 示例"
            >
                hover 我
            </Checkbox>
            <TypographyText type="secondary" aria-label="Checkbox hover 日志">{checkboxHoverLog.value}</TypographyText>
            <Checkbox role="button" tabIndex={0} aria-label="Checkbox role/tabIndex 示例">
                外层容器可回车触发
            </Checkbox>
            <Checkbox type="card" aria-label="Checkbox 单独 type=card 示例">
                单独设置 type=card
            </Checkbox>
        </Space>

        <Divider>CheckboxGroup：数组方式 / 垂直</Divider>

        <CheckboxGroup
            options={[
                { value: 'A', label: 'A' },
                { value: 'B', label: 'B' },
                { value: 'C', label: 'C', disabled: true },
            ]}
            defaultValue={['A', 'B']}
            aria-label="CheckboxGroup 数组方式示例"
        />

        <Divider>CheckboxGroup：JSX 方式 / 水平 / 受控</Divider>

        <CheckboxGroup
            direction="horizontal"
            value={checkboxGroupControlledValue}
            onChange={(v: Array<string | number>) => { checkboxGroupControlledValue.value = v; }}
            aria-label="CheckboxGroup JSX 方式示例"
            children={
                <>
                    <Checkbox value="A">A</Checkbox>
                    <Checkbox value="B">B</Checkbox>
                    <Checkbox value="C">C</Checkbox>
                </>
            }
        />

        <Divider>CheckboxGroup：type=card（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <CheckboxGroup type="card" defaultValue={['1', '3']} direction="vertical" aria-label="CheckboxGroup card 示例">
            <Checkbox value="1" disabled extra="Semi Design 是由抖音前端团队与 UED 团队共同设计开发并维护的设计系统" style={{ width: '280px' }}>
                单选框标题
            </Checkbox>
            <Checkbox value="2" disabled extra="Semi Design 是由抖音前端团队与 UED 团队共同设计开发并维护的设计系统" style={{ width: '280px' }}>
                单选框标题
            </Checkbox>
            <Checkbox value="3" extra="Semi Design 是由抖音前端团队与 UED 团队共同设计开发并维护的设计系统" style={{ width: '280px' }}>
                单选框标题
            </Checkbox>
            <Checkbox value="4" extra="Semi Design 是由抖音前端团队与 UED 团队共同设计开发并维护的设计系统" style={{ width: '280px' }}>
                单选框标题
            </Checkbox>
        </CheckboxGroup>

        <Divider>CheckboxGroup：type=pureCard（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <CheckboxGroup type="pureCard" defaultValue={['1', '3']} direction="vertical" aria-label="CheckboxGroup pureCard 示例">
            <Checkbox value="1" disabled extra="Semi Design 是由抖音前端团队与 UED 团队共同设计开发并维护的设计系统" style={{ width: '280px' }}>
                单选框标题
            </Checkbox>
            <Checkbox value="2" disabled extra="Semi Design 是由抖音前端团队与 UED 团队共同设计开发并维护的设计系统" style={{ width: '280px' }}>
                单选框标题
            </Checkbox>
            <Checkbox value="3" extra="Semi Design 是由抖音前端团队与 UED 团队共同设计开发并维护的设计系统" style={{ width: '280px' }}>
                单选框标题
            </Checkbox>
            <Checkbox value="4" extra="Semi Design 是由抖音前端团队与 UED 团队共同设计开发并维护的设计系统" style={{ width: '280px' }}>
                单选框标题
            </Checkbox>
        </CheckboxGroup>

        <Divider>Radio：基本 / 辅助文本 / 禁用</Divider>

        <Space vertical align="start">
            <Radio name="radio-basic" onChange={(c: boolean) => console.log('radio changed', c)}>Radio 示例</Radio>
            <Radio name="radio-extra" extra="Lotus 是由社区共同设计开发并维护的组件库">Radio 带辅助文本</Radio>
            <Radio name="radio-disabled-unchecked" defaultChecked={false} disabled>Radio 禁用未选中</Radio>
            <Radio name="radio-disabled-checked" defaultChecked disabled>Radio 禁用已选中</Radio>
        </Space>

        <Divider>Radio：受控（外部按钮驱动）</Divider>

        <Space>
            <Radio
                name="radio-controlled"
                checked={radioControlledChecked}
                onChange={(c: boolean) => { radioControlledChecked.value = c; }}
            >
                Radio 受控示例
            </Radio>
            <Button onClick={() => { radioControlledChecked.value = !radioControlledChecked.value; }}>切换 Radio</Button>
        </Space>

        <Divider>RadioGroup：数组方式 / 垂直</Divider>

        <RadioGroup
            direction="vertical"
            options={[
                { value: 'A', label: 'A' },
                { value: 'B', label: 'B' },
                { value: 'C', label: 'C', disabled: true },
            ]}
            defaultValue="A"
            name="radio-group-array"
            aria-label="RadioGroup 数组方式示例"
        />

        <Divider>RadioGroup：JSX 方式 / 水平 / 受控</Divider>

        <RadioGroup
            direction="horizontal"
            value={radioGroupControlledValue}
            onChange={(v: string | number) => { radioGroupControlledValue.value = v; }}
            name="radio-group-jsx"
            aria-label="RadioGroup JSX 方式示例"
            children={
                <>
                    <Radio value="A">A</Radio>
                    <Radio value="B">B</Radio>
                    <Radio value="C">C</Radio>
                </>
            }
        />

        <Divider>Radio：addonId/extraId/getRadioApi/autoFocus（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space>
            <Radio name="radio-addon-id-demo" addonId="radio-addon-id-demo" extraId="radio-extra-id-demo" extra="自定义 addonId/extraId">
                Radio 自定义 id 示例
            </Radio>
            <Radio name="radio-imperative-api-demo" getRadioApi={(api) => { radioImperativeApi = api; }}>Radio 命令式 focus/blur</Radio>
            <Button onClick={() => radioImperativeApi?.focus()}>聚焦</Button>
            <Button onClick={() => radioImperativeApi?.blur()}>失焦</Button>
            {/* autoFocus 在 playground 中显式设为 false：playground 是所有 demo 共享同一页面，
                autoFocus 会让浏览器自动把页面滚动到该元素位置，误触发 BackTop（visibilityHeight=200）
                的显示阈值，参照 PinCode 既有 demo 的同类规避方式。真实 autoFocus 效果见 docs 的
                imperative demo（每个组件独立页面，不受此限制）。 */}
            <Radio name="radio-autofocus-demo" autoFocus={false}>autoFocus 示例</Radio>
        </Space>

        <Divider>Radio：单独设置 type / displayMode（对齐 Semi，此前 lotus 只能通过 RadioGroup 设置 type，无 displayMode）</Divider>

        <Space vertical align="start">
            <Radio name="radio-standalone-button" type="button" aria-label="Radio 单独 type=button 示例">单独 type=button</Radio>
            <Radio name="radio-standalone-card" type="card" aria-label="Radio 单独 type=card 示例">单独 type=card</Radio>
            <div>
                <Radio name="radio-display-mode" displayMode="vertical" aria-label="Radio displayMode 示例 1">垂直排列 1</Radio>
                <Radio name="radio-display-mode" displayMode="vertical" aria-label="Radio displayMode 示例 2">垂直排列 2</Radio>
            </div>
        </Space>

        <Divider>RadioGroup：type=button（Semi 独有于 Radio，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start">
            <RadioGroup type="button" buttonSize="small" defaultValue="A" name="radio-group-button-small" aria-label="RadioGroup button small 示例">
                <Radio value="A">A</Radio>
                <Radio value="B">B</Radio>
                <Radio value="C" disabled>C</Radio>
            </RadioGroup>
            <RadioGroup type="button" buttonSize="middle" defaultValue="A" name="radio-group-button-middle" aria-label="RadioGroup button middle 示例">
                <Radio value="A">A</Radio>
                <Radio value="B">B</Radio>
                <Radio value="C" disabled>C</Radio>
            </RadioGroup>
            <RadioGroup type="button" buttonSize="large" defaultValue="A" name="radio-group-button-large" aria-label="RadioGroup button large 示例">
                <Radio value="A">A</Radio>
                <Radio value="B">B</Radio>
                <Radio value="C" disabled>C</Radio>
            </RadioGroup>
        </Space>

        <Divider>RadioGroup：type=card（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <RadioGroup type="card" defaultValue="1" direction="vertical" name="radio-group-card" aria-label="RadioGroup card 示例">
            <Radio value="1" extra="Semi Design 是由抖音前端团队与 UED 团队共同设计开发并维护的设计系统" style={{ width: '280px' }}>
                单选框标题
            </Radio>
            <Radio value="2" disabled extra="Semi Design 是由抖音前端团队与 UED 团队共同设计开发并维护的设计系统" style={{ width: '280px' }}>
                单选框标题
            </Radio>
        </RadioGroup>

        <Divider>RadioGroup：type=pureCard（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <RadioGroup type="pureCard" defaultValue="1" direction="vertical" name="radio-group-pure-card" aria-label="RadioGroup pureCard 示例">
            <Radio value="1" extra="Semi Design 是由抖音前端团队与 UED 团队共同设计开发并维护的设计系统" style={{ width: '280px' }}>
                单选框标题
            </Radio>
            <Radio value="2" disabled extra="Semi Design 是由抖音前端团队与 UED 团队共同设计开发并维护的设计系统" style={{ width: '280px' }}>
                单选框标题
            </Radio>
        </RadioGroup>

        <Divider>InputNumber：基本 / 步进 / 边界 / 禁用</Divider>

        <Space vertical align="start">
            <div style={{ width: '200px' }}>
                <InputNumber
                    defaultValue={0}
                    onChange={(v: number | undefined) => console.log('inputnumber changed', v)}
                    aria-label="InputNumber 基本示例"
                />
            </div>
            <div style={{ width: '200px' }}>
                <InputNumber min={1} max={10} defaultValue={1} aria-label="InputNumber 边界示例" />
            </div>
            <div style={{ width: '200px' }}>
                <InputNumber step={5} defaultValue={0} aria-label="InputNumber 步进示例" />
            </div>
            <div style={{ width: '200px' }}>
                <InputNumber defaultValue={5} disabled aria-label="InputNumber 禁用示例" />
            </div>
            <div style={{ width: '200px' }}>
                <InputNumber defaultValue={5} showClear hideButtons aria-label="InputNumber 无步进器可清除示例" />
            </div>
            <div style={{ width: '200px' }}>
                <InputNumber defaultValue={100} prefix="￥" suffix="元" aria-label="InputNumber 前后缀示例" />
            </div>
        </Space>

        <Divider>InputNumber：受控（外部按钮驱动）</Divider>

        <Space>
            <div style={{ width: '200px' }}>
                <InputNumber
                    value={inputNumberControlledValue}
                    onChange={(v: number | undefined) => { if (v !== undefined) inputNumberControlledValue.value = v; }}
                    aria-label="InputNumber 受控示例"
                />
            </div>
            <Button onClick={() => { inputNumberControlledValue.value = inputNumberControlledValue.value + 10; }}>加 10</Button>
        </Space>

        <Divider>InputNumber：formatter/parser / precision / shiftStep / innerButtons / 长按连续 / 科学计数法 / 货币 / 命令式（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start">
            <div style={{ width: '220px' }}>
                <InputNumber
                    defaultValue={1000}
                    formatter={(v) => `${v}`.replace(/\B(?=(\d{3})+(?!\d))/g, ',')}
                    parser={(s) => s.replace(/,/g, '')}
                    aria-label="InputNumber formatter 千分位示例"
                />
            </div>
            <div style={{ width: '200px' }}>
                <InputNumber defaultValue={1.2345} precision={2} step={0.1} aria-label="InputNumber precision 示例" />
            </div>
            <div style={{ width: '200px' }}>
                <InputNumber defaultValue={0} step={1} shiftStep={20} aria-label="InputNumber shiftStep 示例" />
            </div>
            <div style={{ width: '200px' }}>
                <InputNumber defaultValue={0} innerButtons aria-label="InputNumber innerButtons 示例" />
            </div>
            <div style={{ width: '200px' }}>
                <InputNumber defaultValue={0} pressTimeout={100} pressInterval={80} aria-label="InputNumber 长按连续触发示例" />
            </div>
            <div style={{ width: '220px' }}>
                <InputNumber defaultValue={123456789012345} scientificNotation aria-label="InputNumber 科学计数法示例" />
            </div>
            <div style={{ width: '200px' }}>
                <InputNumber defaultValue={1234.5} currency="CNY" localeCode="zh-CN" aria-label="InputNumber 货币示例" />
            </div>
            <div style={{ width: '220px' }}>
                <InputNumber
                    defaultValue={1234}
                    currency="USD"
                    localeCode="en-US"
                    minimumFractionDigits={0}
                    maximumFractionDigits={4}
                    aria-label="InputNumber minFractionDigits 示例"
                />
            </div>
            <div style={{ width: '200px' }}>
                <InputNumber
                    defaultValue={0}
                    onKeyDown={(e) => { inputNumberEventLog.value = `onKeyDown: ${e.key}`; }}
                    onUpClick={(value) => { inputNumberEventLog.value = `onUpClick: ${value}`; }}
                    onDownClick={(value) => { inputNumberEventLog.value = `onDownClick: ${value}`; }}
                    aria-label="InputNumber onKeyDown/onUpClick/onDownClick 示例"
                />
                <TypographyText type="secondary" aria-label="InputNumber 事件日志">{inputNumberEventLog.value}</TypographyText>
            </div>
            <Space>
                <div style={{ width: '200px' }}>
                    <InputNumber getInputNumberApi={(api) => { inputNumberImperativeApi = api; }} defaultValue={0} aria-label="InputNumber 命令式 focus/blur 示例" />
                </div>
                <Button onClick={() => inputNumberImperativeApi?.focus()}>聚焦</Button>
                <Button onClick={() => inputNumberImperativeApi?.blur()}>失焦</Button>
            </Space>
        </Space>

        <Divider>Select：基本 / 尺寸 / 禁用 / 校验状态</Divider>

        <Space vertical align="start">
            <div style={{ width: '200px' }}>
                <Select
                    optionList={businessLineOptions}
                    defaultValue="douyin"
                    placeholder="请选择业务线"
                    onChange={(v) => console.log('select changed', v)}
                    aria-label="Select 基本示例"
                />
            </div>
            <div style={{ width: '200px' }}>
                <Select optionList={businessLineOptions} size="small" defaultValue="douyin" aria-label="Select 小尺寸示例" />
            </div>
            <div style={{ width: '200px' }}>
                <Select optionList={businessLineOptions} size="large" defaultValue="douyin" aria-label="Select 大尺寸示例" />
            </div>
            <div style={{ width: '200px' }}>
                <Select optionList={businessLineOptions} disabled defaultValue="douyin" aria-label="Select 禁用示例" />
            </div>
            <div style={{ width: '200px' }}>
                <Select optionList={businessLineOptions} validateStatus="error" placeholder="请选择" aria-label="Select 错误状态示例" />
            </div>
            <div style={{ width: '200px' }}>
                <Select optionList={businessLineOptions} showClear defaultValue="douyin" aria-label="Select 可清除示例" />
            </div>
        </Space>

        <Divider>Select：virtualize + filter（1万条选项虚拟滚动 + 搜索，对齐 Transfer 已验证的 base/virtual-list.ts 实现模式）</Divider>

        <div style={{ width: '200px' }}>
            <Select
                optionList={largeSelectOptionList}
                virtualize={{ height: 240, itemSize: 32 }}
                filter
                searchPlaceholder="搜索选项"
                placeholder="1万条选项"
                aria-label="Select 虚拟滚动示例"
            />
        </div>

        <Divider>Select：filter（内置匹配，searchPosition=trigger 默认叠加在触发器）</Divider>

        <div style={{ width: '280px' }}>
            <Select
                optionList={businessLineOptions}
                filter
                placeholder="请选择业务线"
                aria-label="Select filter trigger 示例"
            />
        </div>

        <Divider>Select：filter（searchPosition=dropdown，搜索框固定在面板顶部）</Divider>

        <div style={{ width: '280px' }}>
            <Select
                optionList={businessLineOptions}
                filter
                searchPosition="dropdown"
                searchPlaceholder="搜索业务线"
                placeholder="请选择业务线"
                aria-label="Select filter dropdown 示例"
            />
        </div>

        <Divider>Select：多选</Divider>

        <div style={{ width: '280px' }}>
            <Select
                optionList={businessLineOptions}
                multiple
                defaultValue={['douyin', 'xigua']}
                placeholder="请选择业务线"
                onChange={(v) => console.log('select multiple changed', v)}
                aria-label="Select 多选示例"
            />
        </div>

        <Divider>Select：多选 + filter（trigger 模式下输入框与已选 tags 共存）</Divider>

        <div style={{ width: '320px' }}>
            <Select
                optionList={businessLineOptions}
                multiple
                filter
                placeholder="请选择业务线"
                aria-label="Select 多选 filter 示例"
            />
        </div>

        <Divider>Select：受控（外部按钮驱动）</Divider>

        <Space>
            <div style={{ width: '200px' }}>
                <Select
                    optionList={businessLineOptions}
                    value={selectControlledValue}
                    onChange={(v) => { if (typeof v === 'string') selectControlledValue.value = v; }}
                    aria-label="Select 受控示例"
                />
            </div>
            <Button onClick={() => { selectControlledValue.value = selectControlledValue.value === 'douyin' ? 'xigua' : 'douyin'; }}>切换 Select</Button>
        </Space>

        <Divider>Select：分组（optionList 数据驱动方式，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '200px' }}>
            <Select optionList={groupedSelectOptionList} placeholder="请选择" aria-label="Select 分组 optionList 示例" />
        </div>

        <Divider>Select：分组（SelectOption/SelectOptGroup 组合式声明，对齐 Semi Select.Option/Select.OptGroup，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '200px' }}>
            <Select placeholder="请选择" aria-label="Select 分组 JSX 示例">
                <SelectOptGroup label="短视频">
                    <SelectOption value="douyin" label="抖音" />
                    <SelectOption value="xigua" label="西瓜视频" />
                </SelectOptGroup>
                <SelectOptGroup label="影像工具">
                    <SelectOption value="ulikecam" label="轻颜相机" />
                    <SelectOption value="jianying" label="剪映" disabled />
                </SelectOptGroup>
            </Select>
        </div>

        <Divider>Select：max + maxTagCount（多选上限 + tag 折叠，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start">
            <div style={{ width: '280px' }}>
                <Select
                    optionList={largeSelectOptionList.slice(0, 6)}
                    multiple
                    max={3}
                    value={selectMultipleMaxValue}
                    onChange={(v) => { if (Array.isArray(v)) selectMultipleMaxValue.value = v as typeof selectMultipleMaxValue.value; }}
                    onSelect={(v) => { selectEventLog.value = `onSelect: ${v}`; }}
                    onDeselect={(v) => { selectEventLog.value = `onDeselect: ${v}`; }}
                    onExceed={() => { selectEventLog.value = 'onExceed: 已达上限 3 项'; }}
                    placeholder="最多选 3 项"
                    aria-label="Select max 示例"
                />
            </div>
            <div style={{ width: '280px' }}>
                <Select
                    optionList={largeSelectOptionList.slice(0, 6)}
                    multiple
                    maxTagCount={2}
                    defaultValue={['option-0', 'option-1', 'option-2', 'option-3']}
                    placeholder="请选择"
                    aria-label="Select maxTagCount 示例"
                />
            </div>
            <span>{selectEventLog.value}</span>
        </Space>

        <Divider>Select：loading / emptyContent（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space>
            <div style={{ width: '200px' }}>
                <Select optionList={businessLineOptions} loading={selectLoading} placeholder="请选择" aria-label="Select loading 示例" />
            </div>
            <Button onClick={() => { selectLoading.value = !selectLoading.value; }}>切换 loading</Button>
            <div style={{ width: '200px' }}>
                <Select optionList={[]} emptyContent="暂无可选业务线" aria-label="Select emptyContent 示例" />
            </div>
        </Space>

        <Divider>Select：抽样核对 Semi 缺口补齐（onChangeWithObject / showArrow / insetLabel / autoFocus / defaultOpen 等，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '16px' }}>
            <div style={{ width: '200px' }}>
                <Select
                    optionList={businessLineOptions}
                    onChangeWithObject
                    onChange={(v) => { selectChangeWithObjectLog.value = `onChangeWithObject: ${JSON.stringify(v)}`; }}
                    defaultValue={{ value: 'douyin', label: '抖音' }}
                    aria-label="Select onChangeWithObject 示例"
                />
                <TypographyText type="secondary" aria-label="Select onChangeWithObject 日志">{selectChangeWithObjectLog.value}</TypographyText>
            </div>
            <div style={{ width: '200px' }}>
                <Select optionList={businessLineOptions} showArrow={false} aria-label="Select showArrow false 示例" />
            </div>
            <div style={{ width: '200px' }}>
                <Select optionList={businessLineOptions} insetLabel="业务线：" aria-label="Select insetLabel 示例" />
            </div>
            <div style={{ width: '200px' }}>
                <Select optionList={businessLineOptions} defaultOpen aria-label="Select defaultOpen 示例" />
            </div>
            <div style={{ width: '150px' }}>
                <Select optionList={businessLineOptions} dropdownMatchSelectWidth={false} aria-label="Select dropdownMatchSelectWidth false 示例" />
            </div>
        </Space>

        <Divider>Cascader：单选（非叶子节点点击展开下一级）</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '16px' }}>
            <div style={{ width: '280px' }}>
                <Cascader
                    treeData={cascaderRegionData}
                    placeholder="请选择省市区"
                    onChange={(v) => { cascaderChangeLog.value = `单选 onChange: ${JSON.stringify(v)}`; }}
                    aria-label="Cascader 单选"
                />
            </div>
            <TypographyText type="secondary" aria-label="Cascader 单选事件日志">{cascaderChangeLog.value}</TypographyText>
        </Space>

        <Divider>Cascader：多选（三态级联 + tag 折叠展示）</Divider>

        <div style={{ width: '320px' }}>
            <Cascader
                treeData={cascaderRegionData}
                multiple
                showClear
                placeholder="请选择多个地区"
                onChange={(v) => { cascaderChangeLog.value = `多选 onChange: ${JSON.stringify(v)}`; }}
                aria-label="Cascader 多选"
            />
        </div>

        <Divider>Cascader：搜索（内置路径文本匹配，仅展示叶子节点结果）</Divider>

        <div style={{ width: '280px' }}>
            <Cascader
                treeData={cascaderRegionData}
                filterTreeNode
                searchPlaceholder="搜索地区"
                placeholder="请选择省市区"
                aria-label="Cascader 搜索"
            />
        </div>

        <Divider>Cascader：virtualize（单列 10000 个子节点虚拟滚动，对齐 Select 已验证的实现模式）</Divider>

        <div style={{ width: '280px' }}>
            <Cascader
                treeData={cascaderVirtualizeData}
                virtualize={{ height: 240, itemSize: 32 }}
                filterTreeNode
                searchPlaceholder="搜索城市"
                placeholder="请选择"
                aria-label="Cascader 虚拟滚动示例"
            />
        </div>

        <Divider>Cascader：受控（外部按钮驱动）</Divider>

        <Space>
            <div style={{ width: '280px' }}>
                <Cascader
                    treeData={cascaderRegionData}
                    value={cascaderControlledValue}
                    onChange={(v) => { if (Array.isArray(v) && typeof v[0] !== 'object') cascaderControlledValue.value = v as Array<string | number>; }}
                    aria-label="Cascader 受控示例"
                />
            </div>
            <Button
                onClick={() => {
                    cascaderControlledValue.value = cascaderControlledValue.value[0] === 'zhejiang'
                        ? ['jiangsu', 'suzhou', 'gusu']
                        : ['zhejiang', 'hangzhou', 'xihu'];
                }}
            >
                切换 Cascader
            </Button>
        </Space>

        <Divider>Cascader：受控拒绝更新（回归防护：onChange 拒绝更新时点击/清除不应污染 UI）</Divider>

        <div style={{ width: '280px' }}>
            <Cascader
                treeData={cascaderRegionData}
                value={['zhejiang', 'hangzhou', 'xihu']}
                onChange={() => {}}
                showClear
                aria-label="Cascader 受控拒绝更新示例"
            />
        </div>

        <Divider>Cascader：懒加载（loadData 异步追加子节点）</Divider>

        <div style={{ width: '280px' }}>
            <Cascader
                treeData={cascaderLazyTreeData}
                placeholder="请选择分类"
                loadData={(entity) => {
                    return new Promise((resolve) => {
                        setTimeout(() => {
                            cascaderLazyTreeData.value = cascaderLazyTreeData.value.map((node) => {
                                if (node.value !== entity.value) return node;
                                const children = entity.value === 'fruit'
                                    ? [{ value: 'apple', label: '苹果' }, { value: 'banana', label: '香蕉' }]
                                    : [{ value: 'carrot', label: '胡萝卜' }, { value: 'potato', label: '土豆' }];
                                return { ...node, children };
                            });
                            resolve();
                        }, 400);
                    });
                }}
                aria-label="Cascader 懒加载"
            />
        </div>

        <Divider>Cascader：clickToSelect / enableLeafClick（点击行本身即可勾选，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '16px' }}>
            <div style={{ width: '280px' }}>
                <Cascader treeData={cascaderRegionData} multiple clickToSelect placeholder="clickToSelect：点任意行即勾选" aria-label="Cascader clickToSelect 示例" />
            </div>
            <div style={{ width: '280px' }}>
                <Cascader treeData={cascaderRegionData} multiple enableLeafClick placeholder="enableLeafClick：仅叶子行可勾选" aria-label="Cascader enableLeafClick 示例" />
            </div>
        </Space>

        <Divider>Cascader：max + maxTagCount（多选上限 + tag 折叠，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '16px' }}>
            <div style={{ width: '280px' }}>
                <Cascader
                    treeData={cascaderRegionData}
                    multiple
                    clickToSelect
                    max={2}
                    value={cascaderMaxValue}
                    onChange={(v) => { if (Array.isArray(v) && (v.length === 0 || Array.isArray(v[0]))) cascaderMaxValue.value = v as Array<Array<string | number>>; }}
                    onExceed={() => { cascaderExceedLog.value = 'onExceed: 已达上限 2 项'; }}
                    placeholder="最多选 2 个叶子节点"
                    leafOnly
                    aria-label="Cascader max 示例"
                />
            </div>
            <div style={{ width: '320px' }}>
                <Cascader
                    treeData={cascaderRegionData}
                    multiple
                    clickToSelect
                    leafOnly
                    maxTagCount={2}
                    defaultValue={[['zhejiang', 'hangzhou', 'xihu'], ['zhejiang', 'hangzhou', 'binjiang'], ['zhejiang', 'ningbo', 'yinzhou'], ['jiangsu', 'nanjing', 'xuanwu']]}
                    aria-label="Cascader maxTagCount 示例"
                />
            </div>
            <span>{cascaderExceedLog.value}</span>
        </Space>

        <Divider>Cascader：disableStrictly（已勾选节点不可取消勾选，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '280px' }}>
            <Cascader
                treeData={cascaderRegionData}
                multiple
                clickToSelect
                disableStrictly
                defaultValue={[['zhejiang', 'hangzhou', 'xihu']]}
                aria-label="Cascader disableStrictly 示例"
            />
        </div>

        <Divider>Cascader：emptyContent（自定义搜索空状态，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '280px' }}>
            <Cascader treeData={cascaderRegionData} filterTreeNode emptyContent="没有找到匹配的地区" placeholder="搜索一个不存在的地区试试" aria-label="Cascader emptyContent 示例" />
        </div>

        <Divider>Cascader：displayProp / displayRender（自定义已选路径展示，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '16px' }}>
            <div style={{ width: '280px' }}>
                <Cascader treeData={cascaderRegionData} defaultValue={['zhejiang', 'hangzhou', 'xihu']} displayProp="value" aria-label="Cascader displayProp 示例" />
            </div>
            <div style={{ width: '280px' }}>
                <Cascader
                    treeData={cascaderRegionData}
                    defaultValue={['zhejiang', 'hangzhou', 'xihu']}
                    displayRender={(pathLabel) => `已选：${pathLabel}`}
                    aria-label="Cascader displayRender 示例"
                />
            </div>
        </Space>

        <Divider>Cascader：keyMaps（自定义字段名映射，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '280px' }}>
            <Cascader
                treeData={cascaderKeyMapsData}
                keyMaps={{ value: 'val', label: 'name', children: 'items' }}
                aria-label="Cascader keyMaps"
            />
        </div>

        <Divider>TreeSelect：单选</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '16px' }}>
            <div>
                <div style={{ width: '280px' }}>
                    <TreeSelect
                        treeData={treeDemoData}
                        placeholder="请选择员工"
                        onChange={(v) => { treeSelectChangeLog.value = `单选 onChange: ${JSON.stringify(v)}`; }}
                        aria-label="TreeSelect 单选"
                    />
                </div>
                <TypographyText type="secondary" aria-label="TreeSelect 事件日志">{treeSelectChangeLog.value}</TypographyText>
            </div>
        </Space>

        <Divider>TreeSelect：多选（三态级联 + tag 折叠展示）</Divider>

        <div style={{ width: '320px' }}>
            <TreeSelect
                treeData={treeDemoData}
                multiple
                showClear
                maxTagCount={2}
                placeholder="请选择部门/员工"
                aria-label="TreeSelect 多选"
            />
        </div>

        <Divider>TreeSelect：多选 checkRelation=unRelated（选中态互不联动）</Divider>

        <div style={{ width: '320px' }}>
            <TreeSelect
                treeData={treeDemoData}
                multiple
                checkRelation="unRelated"
                showClear
                placeholder="请选择（不联动父子）"
                aria-label="TreeSelect unRelated"
            />
        </div>

        <Divider>TreeSelect：virtualize（10000 个子节点虚拟滚动，对齐 Select/Cascader 已验证的实现模式）</Divider>

        <div style={{ width: '280px' }}>
            <TreeSelect
                treeData={treeSelectVirtualizeData}
                virtualize={{ height: 240, itemSize: 32 }}
                defaultExpandedKeys={['root']}
                filterTreeNode
                searchPlaceholder="搜索节点"
                placeholder="请选择"
                aria-label="TreeSelect 虚拟滚动示例"
            />
        </div>

        <Divider>TreeSelect：搜索</Divider>

        <div style={{ width: '280px' }}>
            <TreeSelect
                treeData={treeDemoData}
                filterTreeNode
                searchPlaceholder="搜索姓名/部门"
                placeholder="请选择员工"
                aria-label="TreeSelect 搜索"
            />
        </div>

        <Divider>TreeSelect：受控（外部按钮驱动）</Divider>

        <Space>
            <div style={{ width: '280px' }}>
                <TreeSelect
                    treeData={treeDemoData}
                    value={treeSelectControlledValue}
                    onChange={(v) => { if (typeof v === 'string') treeSelectControlledValue.value = v; }}
                    aria-label="TreeSelect 受控示例"
                />
            </div>
            <Button
                onClick={() => {
                    treeSelectControlledValue.value = treeSelectControlledValue.value === 'dept-1-1-1' ? 'dept-2-1' : 'dept-1-1-1';
                }}
            >
                切换 TreeSelect
            </Button>
        </Space>

        <Divider>TreeSelect：受控拒绝更新（回归防护：onChange 拒绝更新时点击/清除不应污染 UI）</Divider>

        <div style={{ width: '280px' }}>
            <TreeSelect
                treeData={treeDemoData}
                value="dept-1-1-1"
                onChange={() => {}}
                showClear
                aria-label="TreeSelect 受控拒绝更新示例"
            />
        </div>

        <Divider>TreeSelect：懒加载（loadData 异步追加子节点）</Divider>

        <div style={{ width: '280px' }}>
            <TreeSelect
                treeData={treeSelectLazyTreeData}
                placeholder="请选择分类"
                loadData={(node) => {
                    return new Promise((resolve) => {
                        setTimeout(() => {
                            const children = node.key === 'fruit'
                                ? [{ key: 'apple', label: '苹果' }, { key: 'banana', label: '香蕉' }]
                                : [{ key: 'carrot', label: '胡萝卜' }, { key: 'potato', label: '土豆' }];
                            resolve(children);
                        }, 400);
                    });
                }}
                aria-label="TreeSelect 懒加载"
            />
        </div>

        <Divider>TreeSelect：triggerRender + prefix/suffix/insetLabel + clearIcon</Divider>

        <div style={{ width: '280px', display: 'flex', flexDirection: 'column', gap: '12px' }}>
            <div aria-label="TreeSelect triggerRender 容器">
                <TreeSelect
                    treeData={treeDemoData}
                    placeholder="请选择员工"
                    triggerRender={({ value, placeholder, open }) => (
                        <Button aria-label="TreeSelect triggerRender 示例">{(value as string) || placeholder}（{open ? '展开' : '收起'}）</Button>
                    )}
                />
            </div>
            <TreeSelect
                treeData={treeDemoData}
                defaultValue="dept-1-1-1"
                showClear
                prefix="部门"
                clearIcon={<IconClose />}
                aria-label="TreeSelect prefix 与 clearIcon 示例"
            />
        </div>

        <Divider>TreeSelect：renderSelectedItem 自定义标签 + showRestTagsPopover</Divider>

        <div style={{ width: '280px' }}>
            <TreeSelect
                treeData={treeDemoData}
                multiple
                maxTagCount={1}
                showRestTagsPopover
                defaultValue={['dept-1-1-1', 'dept-1-2-1', 'dept-2-1']}
                renderSelectedItem={(node, { onClose }) => (
                    <Tag color="orange" onClose={onClose} closable>{`★ ${node.label}`}</Tag>
                )}
                aria-label="TreeSelect renderSelectedItem 示例"
            />
        </div>

        <Divider>TreeSelect：renderFullLabel 完全自定义整行渲染</Divider>

        <div style={{ width: '280px' }}>
            <TreeSelect
                treeData={treeDemoData}
                multiple
                renderFullLabel={(props) => (
                    <div class={props.className} style={{ display: 'flex', alignItems: 'center', gap: '6px', padding: '4px' }} onClick={props.onClick}>
                        <input type="checkbox" checked={props.checkStatus.checked} onClick={props.onCheck} aria-label={`自定义节点 ${props.data.label}`} />
                        <span>{`🌳 ${props.data.label}`}</span>
                    </div>
                )}
                aria-label="TreeSelect renderFullLabel 示例"
            />
        </div>

        <Divider>TreeSelect：disableStrictly（勾选父节点时排除 disabled 后代）</Divider>

        <div style={{ width: '280px' }}>
            <TreeSelect
                treeData={treeDemoData}
                multiple
                disableStrictly
                aria-label="TreeSelect disableStrictly 示例"
            />
        </div>

        <Divider>TreeSelect：expandAction + searchAutoFocus + showSearchClear + zIndex/stopPropagation</Divider>

        <div style={{ width: '280px' }}>
            <TreeSelect
                treeData={treeDemoData}
                multiple
                expandAction="click"
                filterTreeNode
                searchAutoFocus
                showSearchClear
                zIndex={2000}
                stopPropagation
                aria-label="TreeSelect expandAction 与事件示例"
            />
        </div>

        <Divider>TreeSelect：onFocus/onBlur</Divider>

        <div style={{ width: '280px' }}>
            <TreeSelect
                treeData={treeDemoData}
                onFocus={() => { treeSelectFocusBlurLog.value = '聚焦'; }}
                onBlur={() => { treeSelectFocusBlurLog.value = '失焦'; }}
                aria-label="TreeSelect onFocus-onBlur 示例"
            />
            <TypographyText type="secondary" aria-label="TreeSelect focus/blur 日志">{treeSelectFocusBlurLog.value}</TypographyText>
        </div>

        <Divider>TreeSelect：keyMaps（自定义字段名映射，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '280px' }}>
            <TreeSelect
                treeData={treeKeyMapsData}
                keyMaps={{ key: 'id', label: 'name', children: 'items' }}
                aria-label="TreeSelect keyMaps"
            />
        </div>

        <Divider>AutoComplete：基础用法（onSearch 里自行过滤候选项，组件本身不做匹配）</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '16px' }}>
            <div>
                <div style={{ width: '280px' }}>
                    <AutoComplete
                        data={autoCompleteSearchResult}
                        placeholder="输入城市名搜索"
                        showClear
                        onSearch={(v) => {
                            const input = String(v);
                            autoCompleteSearchResult.value = input
                                ? autoCompleteAllCities.filter((c) => c.includes(input))
                                : autoCompleteAllCities;
                        }}
                        onChange={(v) => { autoCompleteChangeLog.value = `onChange: ${JSON.stringify(v)}`; }}
                        aria-label="AutoComplete 基础"
                    />
                </div>
                <TypographyText type="secondary" aria-label="AutoComplete 事件日志">{autoCompleteChangeLog.value}</TypographyText>
            </div>
        </Space>

        <Divider>AutoComplete：defaultActiveFirstOption（打开面板默认高亮第一项，回车直接选中）</Divider>

        <div style={{ width: '280px' }}>
            <AutoComplete
                data={autoCompleteAllCities}
                defaultActiveFirstOption
                placeholder="按方向键/回车试试"
                aria-label="AutoComplete defaultActiveFirstOption"
            />
        </div>

        <Divider>AutoComplete：受控（外部按钮驱动）</Divider>

        <Space>
            <div style={{ width: '280px' }}>
                <AutoComplete
                    data={autoCompleteAllCities}
                    value={autoCompleteControlledValue}
                    onChange={(v) => { autoCompleteControlledValue.value = String(v); }}
                    aria-label="AutoComplete 受控示例"
                />
            </div>
            <Button
                onClick={() => {
                    autoCompleteControlledValue.value = autoCompleteControlledValue.value === '北京' ? '上海' : '北京';
                }}
            >
                切换 AutoComplete
            </Button>
        </Space>

        <Divider>AutoComplete：loading（远程搜索加载态）</Divider>

        <div style={{ width: '280px' }}>
            <AutoComplete
                data={autoCompleteLoadingResult}
                loading={autoCompleteLoading}
                placeholder="模拟远程搜索"
                onSearch={(v) => {
                    const input = String(v);
                    if (!input) { autoCompleteLoadingResult.value = []; autoCompleteLoading.value = false; return; }
                    autoCompleteLoading.value = true;
                    setTimeout(() => {
                        autoCompleteLoadingResult.value = autoCompleteAllCities.filter((c) => c.includes(input));
                        autoCompleteLoading.value = false;
                    }, 500);
                }}
                aria-label="AutoComplete loading"
            />
        </div>

        <Divider>AutoComplete：triggerRender + renderSelectedItem + onSelectWithObject + dropdownMatchSelectWidth</Divider>

        <div style={{ width: '160px' }}>
            <AutoComplete
                data={autoCompleteAllCities}
                dropdownMatchSelectWidth
                renderSelectedItem={(option) => `已选：${option.label}`}
                onSelectWithObject
                onSelect={(option) => { autoCompleteAdvancedLog.value = `onSelect: ${JSON.stringify(option)}`; }}
                placeholder="窄输入框，面板应等宽"
                aria-label="AutoComplete 高级示例"
            />
            <TypographyText type="secondary" aria-label="AutoComplete 高级事件日志">{autoCompleteAdvancedLog.value}</TypographyText>
        </div>

        <div style={{ width: '280px', marginTop: '8px' }}>
            <AutoComplete
                data={autoCompleteAllCities}
                triggerRender={({ inputValue, open }) => (
                    <Button aria-label="AutoComplete triggerRender 示例">
                        {(inputValue as string) || '点击选择城市'}（{open ? '展开' : '收起'}）
                    </Button>
                )}
                onSelect={(v) => { autoCompleteAdvancedLog.value = `triggerRender onSelect: ${JSON.stringify(v)}`; }}
            />
        </div>

        <Divider>TimePicker：基础用法（type=time，24 小时制）</Divider>

        <div style={{ width: '240px' }}>
            <TimePicker
                onChange={(v) => { timePickerChangeLog.value = `变化：${v ? (v as Date).toLocaleTimeString() : 'null'}`; }}
                aria-label="TimePicker 基础"
            />
            <TypographyText type="secondary" aria-label="TimePicker 事件日志">{timePickerChangeLog.value}</TypographyText>
        </div>

        <Divider>TimePicker：12 小时制 + 秒步进</Divider>

        <div style={{ width: '260px' }}>
            <TimePicker use12Hours secondStep={10} aria-label="TimePicker 12小时制" />
        </div>

        <Divider>TimePicker：timeRange（范围选择，左右双列）</Divider>

        <div style={{ width: '320px' }}>
            <TimePicker
                type="timeRange"
                onChange={(v) => {
                    const pair = v as [Date | null, Date | null];
                    timePickerRangeChangeLog.value = `变化：${pair[0]?.toLocaleTimeString() ?? 'null'} ~ ${pair[1]?.toLocaleTimeString() ?? 'null'}`;
                }}
                aria-label="TimePicker 范围"
            />
            <TypographyText type="secondary" aria-label="TimePicker 范围事件日志">{timePickerRangeChangeLog.value}</TypographyText>
        </div>

        <Divider>TimePicker：禁用小时/分钟 + 隐藏禁用项</Divider>

        <div style={{ width: '240px' }}>
            <TimePicker
                disabledHours={() => [0, 1, 2, 3, 4, 5, 22, 23]}
                disabledMinutes={(h) => (h === 9 ? [0, 15, 30, 45] : [])}
                hideDisabledOptions
                aria-label="TimePicker 禁用项"
            />
        </div>

        <Divider>TimePicker：受控（外部按钮驱动）</Divider>

        <div style={{ width: '240px' }}>
            <TimePicker
                value={timePickerControlledValue}
                onChange={(v) => { timePickerControlledValue.value = v as Date | null; }}
                aria-label="TimePicker 受控示例"
            />
            <Button
                onClick={() => {
                    const d = new Date();
                    d.setHours(14, 30, 0, 0);
                    timePickerControlledValue.value = timePickerControlledValue.value ? null : d;
                }}
            >
                切换 TimePicker
            </Button>
        </div>

        <Divider>TimePicker：triggerRender 自定义触发器 + inputReadOnly + clearIcon + insetLabel</Divider>

        <div style={{ width: '240px' }} aria-label="TimePicker triggerRender 容器">
            <TimePicker
                triggerRender={({ value, placeholder, open }) => (
                    <Button aria-label="TimePicker triggerRender 示例">
                        {value || placeholder}（{open ? '展开' : '收起'}）
                    </Button>
                )}
            />
        </div>

        <div style={{ width: '240px' }}>
            <TimePicker
                inputReadOnly={true}
                clearIcon={<IconClose />}
                insetLabel="时间"
                defaultValue={(() => { const d = new Date(); d.setHours(9, 0, 0, 0); return d; })()}
                aria-label="TimePicker inputReadOnly 示例"
            />
        </div>

        <Divider>TimePicker：onFocus/onBlur + getPopupContainer/zIndex/stopPropagation</Divider>

        <div style={{ width: '240px' }}>
            <TimePicker
                onFocus={() => { timePickerFocusBlurLog.value = '聚焦'; }}
                onBlur={() => { timePickerFocusBlurLog.value = '失焦'; }}
                zIndex={2000}
                stopPropagation
                aria-label="TimePicker 事件+浮层配置示例"
            />
            <TypographyText type="secondary" aria-label="TimePicker focus/blur 日志">{timePickerFocusBlurLog.value}</TypographyText>
        </div>

        <Divider>TimePicker：focusOnOpen（挂载后自动聚焦输入框，对齐 Semi）</Divider>

        <div style={{ width: '240px' }}>
            {/* preventScroll：playground 是所有 demo 共享同一长页面，focusOnOpen 挂载
                后立即聚焦会让浏览器自动滚动到本元素位置，误触发 BackTop（visibilityHeight=200）
                的显示阈值，同 Radio autoFocus demo 的规避方式。 */}
            <TimePicker focusOnOpen preventScroll aria-label="TimePicker focusOnOpen 示例" />
        </div>

        <Divider>TimePicker：timeZone（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div>
            {/* UTC 12:00 的时间戳，本机（UTC 视为基准环境）解读为 12:00；
                timeZone="+09:00" 时对外应显示为本机时区 22:00 对应关系的逆运算——
                即内部墙钟保存 12:00，onChange 输出时被换算为 UTC+9 视角下的时间戳，
                触发器展示仍是本机墙钟时间 12:00（不直接改变面板显示）。 */}
            <TimePicker
                defaultValue={new Date('2026-01-01T12:00:00.000Z')}
                timeZone="+09:00"
                onChange={(v) => { timePickerTimeZoneLog.value = `timeZone onChange：${v ? (v as Date).toISOString() : 'null'}`; }}
                aria-label="TimePicker timeZone 示例"
            />
            <TypographyText type="secondary" aria-label="TimePicker timeZone 事件日志">{timePickerTimeZoneLog.value}</TypographyText>
        </div>

        <Divider>TimePicker：panelHeader/panelFooter + popupClassName/popupStyle + inputStyle/insetLabelId + onChangeWithDateFirst + motion=false（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '240px' }}>
            <TimePicker
                panelHeader="选择时间"
                panelFooter="确认后自动收起"
                popupClassName="playground-time-picker-popup-demo"
                popupStyle={{ border: '1px dashed var(--lotus-color-primary)' }}
                inputStyle={{ fontStyle: 'italic' }}
                insetLabel="时间"
                insetLabelId="time-picker-inset-label-demo"
                motion={false}
                onChangeWithDateFirst
                onChange={(a, b) => { timePickerDateFirstLog.value = `onChangeWithDateFirst：a=${JSON.stringify(a)} b=${b instanceof Date ? b.toTimeString().slice(0, 8) : b}`; }}
                aria-label="TimePicker panelHeader 示例"
            />
            <TypographyText type="secondary" aria-label="TimePicker panelHeader 事件日志">{timePickerDateFirstLog.value}</TypographyText>
        </div>

        <Divider>DatePicker：基础用法（type=date）</Divider>

        <div style={{ width: '260px' }}>
            <DatePicker
                onChange={(v) => { datePickerChangeLog.value = `变化：${v ? (v as Date).toDateString() : 'null'}`; }}
                aria-label="DatePicker 基础"
            />
            <TypographyText type="secondary" aria-label="DatePicker 事件日志">{datePickerChangeLog.value}</TypographyText>
        </div>

        <Divider>DatePicker：dateRange（范围选择，双面板）</Divider>

        <div style={{ width: '520px' }}>
            <DatePicker
                type="dateRange"
                onChange={(v) => {
                    const pair = v as [Date | null, Date | null];
                    datePickerRangeChangeLog.value = `变化：${pair?.[0]?.toDateString() ?? 'null'} ~ ${pair?.[1]?.toDateString() ?? 'null'}`;
                }}
                aria-label="DatePicker 范围"
            />
            <TypographyText type="secondary" aria-label="DatePicker 范围事件日志">{datePickerRangeChangeLog.value}</TypographyText>
        </div>

        <Divider>DatePicker：禁用日期（周末不可选）</Divider>

        <div style={{ width: '260px' }}>
            <DatePicker
                disabledDate={(d) => d.getDay() === 0 || d.getDay() === 6}
                aria-label="DatePicker 禁用周末"
            />
        </div>

        <Divider>DatePicker：快捷选项 presets</Divider>

        <div style={{ width: '260px' }}>
            <DatePicker
                presets={[
                    { text: '今天', start: () => new Date() },
                    { text: '一周后', start: () => { const d = new Date(); d.setDate(d.getDate() + 7); return d; } },
                ]}
                aria-label="DatePicker presets"
            />
        </div>

        <Divider>DatePicker：dateTime（日期时间联动）</Divider>

        <div style={{ width: '260px' }}>
            <DatePicker type="dateTime" aria-label="DatePicker 日期时间" />
        </div>

        <Divider>DatePicker：month / year 类型（年月滚轮）</Divider>

        <div style={{ display: 'flex', gap: '16px' }}>
            <div style={{ width: '200px' }}>
                <DatePicker type="month" aria-label="DatePicker 月份" />
            </div>
            <div style={{ width: '200px' }}>
                <DatePicker type="year" aria-label="DatePicker 年份" />
            </div>
        </div>

        <Divider>DatePicker：受控（外部按钮驱动）</Divider>

        <div style={{ width: '260px' }}>
            <DatePicker
                value={datePickerControlledValue}
                onChange={(v) => { datePickerControlledValue.value = v as Date | null; }}
                aria-label="DatePicker 受控示例"
            />
            <Button
                onClick={() => {
                    datePickerControlledValue.value = datePickerControlledValue.value ? null : new Date(2024, 2, 5);
                }}
            >
                切换 DatePicker
            </Button>
        </div>

        <Divider>DatePicker：insetInput（面板内直接输入日期，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '16px' }}>
            <div style={{ width: '260px' }}>
                <DatePicker insetInput aria-label="DatePicker insetInput 基础示例" />
            </div>
            <div style={{ width: '320px' }}>
                <DatePicker type="dateRange" insetInput aria-label="DatePicker insetInput 范围示例" />
            </div>
            <div style={{ width: '320px' }}>
                <DatePicker type="dateTime" insetInput aria-label="DatePicker insetInput 日期时间示例" />
            </div>
        </Space>

        <Divider>DatePicker：topSlot / bottomSlot（面板外层固定区域，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '260px' }}>
            <DatePicker
                topSlot={<TypographyText type="secondary">常用日期</TypographyText>}
                bottomSlot={<TypographyText type="tertiary">提示：点击日期选中</TypographyText>}
                aria-label="DatePicker topSlot/bottomSlot 示例"
            />
        </div>

        <Divider>DatePicker：density=compact（紧凑面板样式，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '260px' }}>
            <DatePicker density="compact" aria-label="DatePicker density 示例" />
        </div>

        <Divider>DatePicker：renderDate / renderFullDate（自定义日历格渲染，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '260px' }}>
            <DatePicker
                renderFullDate={(dayNumber, fullDate) => (
                    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
                        <span>{dayNumber}</span>
                        {fullDate.endsWith('-01') ? <span style={{ fontSize: '10px', color: 'var(--lotus-color-primary)' }}>始</span> : null}
                    </div>
                )}
                aria-label="DatePicker renderFullDate 示例"
            />
        </div>

        <Divider>DatePicker：disabledTimePicker / hideDisabledOptions（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '260px' }}>
            <DatePicker type="dateTime" disabledTimePicker aria-label="DatePicker disabledTimePicker 示例" />
        </div>

        <Divider>DatePicker：needConfirm + onCancel / onConfirm（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start">
            <div style={{ width: '260px' }}>
                <DatePicker
                    type="dateTime"
                    needConfirm
                    onCancel={() => { datePickerConfirmLog.value = 'onCancel 触发'; }}
                    onConfirm={(v) => { datePickerConfirmLog.value = `onConfirm 触发：${v ? (v as Date).toDateString() : 'null'}`; }}
                    aria-label="DatePicker needConfirm 示例"
                />
            </div>
            <span>{datePickerConfirmLog.value}</span>
        </Space>

        <Divider>DatePicker：triggerRender（完全自定义触发器，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div>
            <DatePicker
                triggerRender={({ open }) => <Button>{open ? '收起日历' : '打开日历'}</Button>}
                aria-label="DatePicker triggerRender 示例"
            />
        </div>

        <Divider>DatePicker：clearIcon / prefix / insetLabel（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start">
            <div style={{ width: '260px' }}>
                <DatePicker
                    defaultValue={new Date(2024, 2, 5)}
                    insetLabel="日期"
                    insetLabelId="date-picker-inset-label-demo"
                    aria-label="DatePicker insetLabel 示例"
                />
            </div>
            <div style={{ width: '260px' }}>
                <DatePicker
                    defaultValue={new Date(2024, 2, 5)}
                    clearIcon={<IconButton icon={<span>×</span>} size="small" aria-label="自定义清除" />}
                    aria-label="DatePicker clearIcon 示例"
                />
            </div>
        </Space>

        <Divider>DatePicker：autoSwitchDate（翻月/翻年自动切换已选日期，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start">
            <div style={{ width: '260px' }}>
                <DatePicker
                    defaultValue={new Date(2024, 2, 5)}
                    defaultPickerValue={new Date(2024, 2, 5)}
                    onChange={(v) => { datePickerAutoSwitchLog.value = `autoSwitchDate 变化：${v ? (v as Date).toDateString() : 'null'}`; }}
                    aria-label="DatePicker autoSwitchDate 示例"
                />
            </div>
            <div style={{ width: '260px' }}>
                <DatePicker
                    defaultValue={new Date(2024, 2, 5)}
                    defaultPickerValue={new Date(2024, 2, 5)}
                    autoSwitchDate={false}
                    aria-label="DatePicker autoSwitchDate=false 示例"
                />
            </div>
            <span>{datePickerAutoSwitchLog.value}</span>
        </Space>

        <Divider>DatePicker：dropdownStyle / dropdownClassName / dropdownMargin（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '260px' }}>
            <DatePicker
                dropdownStyle={{ border: '2px solid var(--lotus-color-primary)' }}
                dropdownClassName="playground-date-picker-dropdown-demo"
                dropdownMargin={16}
                aria-label="DatePicker dropdown 定制示例"
            />
        </div>

        <Divider>DatePicker：autoFocus / preventScroll（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        {/* autoFocus 在 playground 中显式设为 false：playground 是所有 demo 共享同一页面，
            与 TimePicker focusOnOpen demo 同时开启会互相争抢挂载时的焦点（同 Radio autoFocus
            demo 的既有规避方式）。真实 autoFocus 效果见 e2e/input/date-picker.spec.ts 的独立断言。 */}
        <div style={{ width: '260px' }}>
            <DatePicker autoFocus={false} preventScroll aria-label="DatePicker autoFocus 示例" />
        </div>

        <Divider>DatePicker：motion=false（关闭浮层过渡动画，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '260px' }}>
            <DatePicker motion={false} aria-label="DatePicker motion=false 示例" />
        </div>

        <Divider>DatePicker：timeZone（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '260px' }}>
            <DatePicker
                type="dateTime"
                defaultValue={new Date('2026-01-01T12:00:00.000Z')}
                timeZone="+09:00"
                onChange={(v) => { datePickerTimeZoneLog.value = `timeZone onChange：${v ? (v as Date).toISOString() : 'null'}`; }}
                aria-label="DatePicker timeZone 示例"
            />
            <TypographyText type="secondary" aria-label="DatePicker timeZone 事件日志">{datePickerTimeZoneLog.value}</TypographyText>
        </div>

        <Divider>DatePicker：startDateOffset / endDateOffset（周选择场景，点一天自动选中所在周，对齐 Semi，此前 lotus 完全没有接线）</Divider>

        <div style={{ width: '280px' }}>
            <DatePicker
                type="dateRange"
                startDateOffset={(d) => { const r = new Date(d); r.setDate(r.getDate() - r.getDay()); return r; }}
                endDateOffset={(d) => { const r = new Date(d); r.setDate(r.getDate() + (6 - r.getDay())); return r; }}
                onChange={(v) => { datePickerOffsetLog.value = `onChange：${Array.isArray(v) ? v.map((d) => d ? (d as Date).toDateString() : 'null').join(' ~ ') : ''}`; }}
                aria-label="DatePicker startDateOffset 示例"
            />
            <TypographyText type="secondary" aria-label="DatePicker startDateOffset 事件日志">{datePickerOffsetLog.value}</TypographyText>
        </div>

        <Divider>DatePicker：onChangeWithDateFirst / inputReadOnly / spacing / onFocus / onBlur / onClickOutSide（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start" style={{ width: '100%', gap: '16px' }}>
            <div style={{ width: '260px' }}>
                <DatePicker
                    onChangeWithDateFirst
                    onChange={(a, b) => { datePickerDateFirstLog.value = `onChangeWithDateFirst：a=${JSON.stringify(a)} b=${b instanceof Date ? b.toDateString() : b}`; }}
                    aria-label="DatePicker onChangeWithDateFirst 示例"
                />
                <TypographyText type="secondary" aria-label="DatePicker onChangeWithDateFirst 事件日志">{datePickerDateFirstLog.value}</TypographyText>
            </div>
            <div style={{ width: '260px' }}>
                <DatePicker inputReadOnly defaultValue={new Date('2026-01-01')} aria-label="DatePicker inputReadOnly 示例" />
            </div>
            <div style={{ width: '260px' }}>
                <DatePicker
                    onFocus={(_e, rangeType) => { datePickerFocusLog.value = `onFocus rangeType=${rangeType}`; }}
                    onBlur={() => { datePickerFocusLog.value = 'onBlur'; }}
                    onClickOutSide={() => { datePickerFocusLog.value = 'onClickOutSide'; }}
                    aria-label="DatePicker onFocus onBlur 示例"
                />
                <TypographyText type="secondary" aria-label="DatePicker onFocus onBlur 日志">{datePickerFocusLog.value}</TypographyText>
            </div>
        </Space>

        <Divider>Slider：基础用法</Divider>

        <div style={{ width: '320px' }}>
            <Slider
                onChange={(v) => { sliderChangeLog.value = `变化：${v}`; }}
                aria-label="Slider 基础"
            />
            <TypographyText type="secondary" aria-label="Slider 事件日志">{sliderChangeLog.value}</TypographyText>
        </div>

        <Divider>Slider：range 双滑块</Divider>

        <div style={{ width: '320px' }}>
            <Slider
                range
                defaultValue={[20, 80]}
                onChange={(v) => { sliderRangeChangeLog.value = `变化：${JSON.stringify(v)}`; }}
                aria-label="Slider 范围"
            />
            <TypographyText type="secondary" aria-label="Slider 范围事件日志">{sliderRangeChangeLog.value}</TypographyText>
        </div>

        <Divider>Slider：marks 刻度标记 + step=10</Divider>

        <div style={{ width: '320px' }}>
            <Slider
                step={10}
                marks={{ 0: '0°C', 20: '20°C', 40: '40°C', 60: '60°C', 80: '80°C', 100: '100°C' }}
                aria-label="Slider 刻度"
            />
        </div>

        <Divider>Slider：禁用</Divider>

        <div style={{ width: '320px' }}>
            <Slider disabled defaultValue={40} aria-label="Slider 禁用" />
        </div>

        <Divider>Slider：vertical 垂直方向</Divider>

        <div style={{ height: '200px', display: 'flex', gap: '32px' }}>
            <Slider vertical defaultValue={30} aria-label="Slider 垂直" />
        </div>

        <Divider>Slider：受控（外部按钮驱动）</Divider>

        <div style={{ width: '320px' }}>
            <Slider
                value={sliderControlledValue}
                onChange={(v) => { sliderControlledValue.value = v as number; }}
                aria-label="Slider 受控示例"
            />
            <Button onClick={() => { sliderControlledValue.value = sliderControlledValue.value === 30 ? 70 : 30; }}>
                切换 Slider
            </Button>
        </div>

        <Divider>Slider：handleDot / railStyle / showBoundary / tooltipOnMark / getAriaValueText（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <Space vertical align="start">
            <div style={{ width: '320px' }}>
                <Slider defaultValue={30} handleDot={{ color: 'var(--lotus-color-danger)', size: '10px' }} aria-label="Slider 自定义手柄圆点" />
            </div>
            <div style={{ width: '320px' }}>
                <Slider defaultValue={30} railStyle={{ background: 'var(--lotus-color-fill-2)' }} aria-label="Slider 自定义轨道样式" />
            </div>
            <div style={{ width: '320px' }}>
                <Slider defaultValue={30} showBoundary aria-label="Slider 显示边界值" />
            </div>
            <div style={{ width: '320px' }}>
                <Slider defaultValue={40} marks={{ 0: '0', 50: '50', 100: '100' }} tooltipOnMark aria-label="Slider mark 带 Tooltip" />
            </div>
            <div style={{ width: '320px' }}>
                <Slider
                    defaultValue={30}
                    getAriaValueText={(v: number) => `当前值 ${v} 分`}
                    aria-label="Slider getAriaValueText 示例"
                />
            </div>
            <div style={{ width: '320px' }}>
                <Slider defaultValue={30} aria-valuetext="静态覆盖文案" aria-label="Slider aria-valuetext 示例" />
            </div>
        </Space>

        <Divider>Rating：基础用法</Divider>

        <div style={{ width: '260px' }}>
            <Rating
                onChange={(v) => { ratingChangeLog.value = `变化：${v}`; }}
                aria-label="Rating 基础"
            />
            <TypographyText type="secondary" aria-label="Rating 事件日志">{ratingChangeLog.value}</TypographyText>
        </div>

        <Divider>Rating：allowHalf 半星 + 自定义 count</Divider>

        <div style={{ width: '260px' }}>
            <Rating
                allowHalf
                count={10}
                defaultValue={3.5}
                onChange={(v) => { ratingHalfChangeLog.value = `变化：${v}`; }}
                aria-label="Rating 半星"
            />
            <TypographyText type="secondary" aria-label="Rating 半星事件日志">{ratingHalfChangeLog.value}</TypographyText>
        </div>

        <Divider>Rating：allowClear=false（点击已选值不清零）</Divider>

        <div style={{ width: '260px' }}>
            <Rating allowClear={false} defaultValue={3} aria-label="Rating 不可清零" />
        </div>

        <Divider>Rating：small 尺寸 + 禁用</Divider>

        <div style={{ display: 'flex', gap: '24px' }}>
            <Rating size="small" defaultValue={4} aria-label="Rating 小尺寸" />
            <Rating disabled defaultValue={2} aria-label="Rating 禁用" />
        </div>

        <Divider>Rating：受控（外部按钮驱动）</Divider>

        <div style={{ width: '260px' }}>
            <Rating
                value={ratingControlledValue}
                onChange={(v) => { ratingControlledValue.value = v; }}
                aria-label="Rating 受控示例"
            />
            <Button onClick={() => { ratingControlledValue.value = ratingControlledValue.value === 3 ? 5 : 3; }}>
                切换 Rating
            </Button>
        </div>

        <Divider>Rating：受控（onChange 拒绝更新，验证点击不会把 UI 带偏）</Divider>

        <div style={{ width: '260px' }}>
            <Rating value={3} onChange={() => {}} aria-label="Rating 受控拒绝更新示例" />
        </div>

        <Divider>Rating：tooltips 每颗星自定义提示文案（对齐 Semi tooltips）</Divider>

        <div>
            <Rating
                tooltips={['terrible', 'bad', 'normal', 'good', 'great']}
                aria-label="Rating 提示文案示例"
            />
        </div>

        <Divider>Rating：getRatingApi 命令式聚焦 + onFocus/onBlur（对齐 Semi ref.current.focus/blur）</Divider>

        <div>
            <Rating
                getRatingApi={(api) => { ratingApiRef = api; }}
                onFocus={() => { ratingFocusLog.value = 'focus'; }}
                onBlur={() => { ratingFocusLog.value = 'blur'; }}
                aria-label="Rating 命令式聚焦示例"
            />
            <Button onClick={() => ratingApiRef?.focus()}>聚焦 Rating</Button>
            <Button onClick={() => ratingApiRef?.blur()}>失焦 Rating</Button>
            <TypographyText type="secondary" aria-label="Rating 聚焦日志">{ratingFocusLog.value}</TypographyText>
        </div>

        <Divider>Rating：onClick / onKeyDown / tabIndex / id（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div>
            <Rating
                id="rating-key-maps-demo"
                tabIndex={-1}
                onClick={(_e, index) => { ratingClickLog.value = `onClick index=${index}`; }}
                onKeyDown={(e) => { ratingClickLog.value = `onKeyDown key=${e.key}`; }}
                aria-label="Rating onClick/onKeyDown 示例"
            />
            <TypographyText type="secondary" aria-label="Rating onClick 日志">{ratingClickLog.value}</TypographyText>
        </div>

        <Divider>ColorPicker：基础用法（直接展开面板）</Divider>

        <div>
            <ColorPicker
                onChange={(v) => { colorPickerChangeLog.value = `变化：${v.hex}`; }}
                aria-label="ColorPicker 基础"
            />
            <TypographyText type="secondary" aria-label="ColorPicker 事件日志">{colorPickerChangeLog.value}</TypographyText>
        </div>

        <Divider>ColorPicker：usePopover + 自定义触发器</Divider>

        <div>
            <ColorPicker usePopover aria-label="ColorPicker 弹层">
                <Button>点击选择颜色</Button>
            </ColorPicker>
        </div>

        <Divider>ColorPicker：alpha=false（无透明度条）</Divider>

        <div>
            <ColorPicker
                alpha={false}
                value={colorPickerNoAlphaValue}
                onChange={(v) => { colorPickerNoAlphaValue.value = v; }}
                aria-label="ColorPicker 无透明度"
            />
        </div>

        <Divider>ColorPicker：受控拒绝更新（回归防护：onChange 拒绝更新时拖拽/输入不应污染 UI）</Divider>

        <div>
            <ColorPicker
                value={{ hsva: { h: 200, s: 80, v: 90, a: 1 }, rgba: { r: 46, g: 175, b: 230, a: 1 }, hex: '#2eafe6' }}
                onChange={() => {}}
                aria-label="ColorPicker 受控拒绝更新示例"
            />
        </div>

        <Divider>ColorPicker：topSlot / bottomSlot（面板外层固定区域，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div>
            <ColorPicker
                topSlot={<TypographyText type="secondary">常用色</TypographyText>}
                bottomSlot={<TypographyText type="tertiary">提示：拖拽或输入数值调整颜色</TypographyText>}
                aria-label="ColorPicker topSlot/bottomSlot 示例"
            />
        </div>

        <Divider>ColorPicker：popoverProps（透传给内部 Popover 的配置，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div>
            <ColorPicker usePopover popoverProps={{ position: 'right' }} aria-label="ColorPicker popoverProps 示例">
                <Button>右侧弹出</Button>
            </ColorPicker>
        </div>

        <Divider>Transfer：基础用法（type=list，含搜索/全选/禁用项）</Divider>

        <div>
            <Transfer
                dataSource={transferListData}
                value={transferValue}
                onChange={(v) => { transferValue.value = v; }}
                aria-label="Transfer 基础"
            />
        </div>

        <Divider>Transfer：type=groupList 分组</Divider>

        <div>
            <Transfer
                type="groupList"
                dataSource={transferGroupData}
                value={transferGroupValue}
                onChange={(v) => { transferGroupValue.value = v; }}
                aria-label="Transfer 分组"
            />
        </div>

        <Divider>Transfer：type=treeList 树形</Divider>

        <div>
            <Transfer
                type="treeList"
                dataSource={treeDemoData as TransferDataSource}
                value={transferTreeValue}
                onChange={(v) => { transferTreeValue.value = v; }}
                aria-label="Transfer 树形"
            />
        </div>

        <Divider>Transfer：draggable 拖拽排序已选列表</Divider>

        <div>
            <Transfer
                dataSource={transferListData}
                draggable
                aria-label="Transfer 拖拽"
            />
        </div>

        <Divider>Transfer：virtualize 虚拟化已选列表（60 项数据）</Divider>

        <div>
            <Transfer
                dataSource={transferManyData}
                virtualize={{ height: 240, itemSize: 40 }}
                aria-label="Transfer 虚拟化"
            />
        </div>

        <Divider>Transfer：disabled 整体禁用</Divider>

        <div>
            <Transfer
                dataSource={transferListData}
                value={['a1']}
                disabled
                aria-label="Transfer 禁用"
            />
        </div>

        <Divider>Transfer：受控（外部按钮驱动）</Divider>

        <div>
            <Transfer
                dataSource={transferControlledData}
                value={transferControlledValue}
                onChange={(v) => { transferControlledValue.value = v; }}
                aria-label="Transfer 受控示例"
            />
            <Button onClick={() => { transferControlledValue.value = transferControlledValue.value.length > 0 ? [] : ['c1', 'c2']; }}>
                切换 Transfer 选中值
            </Button>
        </div>

        <Divider>Transfer：renderSourceItem/renderSelectedItem 自定义渲染（含 onChange/onRemove 回调，对齐 Semi，此前 lotus 完全没有验证过）</Divider>

        <div>
            <Transfer
                dataSource={transferListData}
                draggable
                renderSourceItem={(item) => (
                    <div onClick={item.onChange} style={{ display: 'flex', alignItems: 'center', gap: '6px', cursor: 'pointer' }}>
                        <Checkbox checked={item.checked} aria-label={`自定义源项 ${item.label}`} />
                        <span>★ {item.label}</span>
                    </div>
                )}
                renderSelectedItem={(item) => (
                    <div style={{ display: 'flex', alignItems: 'center', gap: '6px', width: '100%' }}>
                        <span
                            role="button"
                            aria-label={`拖拽手柄 ${item.label}`}
                            onMouseDown={item.dragHandleOnMouseDown}
                            style={{ cursor: 'grab' }}
                        >
                            ☰
                        </span>
                        <span style={{ flex: '1' }}>◆ {item.label}</span>
                        <Button size="small" theme="borderless" onClick={item.onRemove} aria-label={`移除 ${item.label}`}>移除</Button>
                    </div>
                )}
                aria-label="Transfer renderItem 自定义示例"
            />
        </div>

        <Divider>Transfer：inputProps/treeProps 配置透传（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div>
            <Transfer
                dataSource={transferListData}
                inputProps={{ maxLength: 10 }}
                aria-label="Transfer inputProps 示例"
            />
        </div>

        <div>
            <Transfer
                type="treeList"
                dataSource={treeDemoData as TransferDataSource}
                treeProps={{ defaultExpandAll: true }}
                aria-label="Transfer treeProps 示例"
            />
        </div>

        <Divider>Transfer：renderSourceHeader/renderSelectedHeader 自定义头部（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div>
            <Transfer
                dataSource={transferListData}
                renderSourceHeader={(info) => (
                    <div style={{ padding: '8px 12px', display: 'flex', justifyContent: 'space-between' }} aria-label="自定义源头部">
                        <span>共 {info.num} 项</span>
                        @if (info.showButton) {
                            <Button size="small" onClick={info.onAllClick}>{info.allChecked ? '取消全选' : '全选'}</Button>
                        }
                    </div>
                )}
                renderSelectedHeader={(info) => (
                    <div style={{ padding: '8px 12px', display: 'flex', justifyContent: 'space-between' }} aria-label="自定义已选头部">
                        <span>已选 {info.length} 项</span>
                        @if (info.length > 0) {
                            <Button size="small" onClick={info.onClear}>清空</Button>
                        }
                    </div>
                )}
                aria-label="Transfer renderHeader 自定义示例"
            />
        </div>

        <Divider>Transfer：renderSourcePanel/renderSelectedPanel 完全自定义面板（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div>
            <Transfer
                dataSource={transferListData}
                renderSourcePanel={(props) => (
                    <div style={{ width: '240px', border: '1px dashed var(--lotus-color-border)', padding: '12px' }} aria-label="自定义源面板">
                        <div>自定义面板：{props.visibleData.length} 项可选</div>
                        @for (const item of props.visibleData; index sci) {
                            <div onClick={() => props.onSelectOrRemove(item)} style={{ cursor: 'pointer' }}>
                                {props.selectedItems.has(item.key) ? '☑' : '☐'} {item.label}
                            </div>
                        }
                    </div>
                )}
                renderSelectedPanel={(props) => (
                    <div style={{ width: '240px', border: '1px dashed var(--lotus-color-border)', padding: '12px' }} aria-label="自定义已选面板">
                        <div>自定义面板：已选 {props.selectedData.length} 项</div>
                        @for (const item of props.selectedData; index spi) {
                            <div>
                                {item.label}
                                <Button size="small" theme="borderless" onClick={() => props.onRemove(item)}>×</Button>
                            </div>
                        }
                    </div>
                )}
                aria-label="Transfer renderPanel 自定义示例"
            />
        </div>

        <Divider>Upload：基础用法（listType=list，点击触发，customRequest 模拟上传）</Divider>

        <div>
            <Upload
                action="https://example.com/upload"
                customRequest={mockUploadRequest}
                fileList={uploadFileList}
                onChange={(list) => { uploadFileList.value = list; uploadChangeLog.value = `变化：${list.length} 个文件`; }}
                aria-label="Upload 基础"
            />
            <TypographyText type="secondary" aria-label="Upload 事件日志">{uploadChangeLog.value}</TypographyText>
        </div>

        <Divider>Upload：getUploadApi 命令式插入 + uploadTrigger=custom 手动上传</Divider>

        <div class="demo-upload-api">
            <Upload
                action="https://example.com/upload"
                customRequest={mockUploadRequest}
                uploadTrigger="custom"
                defaultFileList={[{ uid: 'seed', name: 'seed.txt', status: 'success', size: 1024, percent: 100 }]}
                getUploadApi={(api: UploadApi) => { demoUploadApi = api; }}
                aria-label="Upload 命令式 API"
            />
            <Space>
                <Button onClick={() => demoUploadApi?.insert([new File(['a'], 'inserted-first.txt', { type: 'text/plain' })], 0)}>插入到开头</Button>
                <Button onClick={() => demoUploadApi?.upload()}>开始上传</Button>
            </Space>
        </div>

        <Divider>Upload：draggable 拖拽上传区域</Divider>

        <div>
            <Upload
                action="https://example.com/upload"
                customRequest={mockUploadRequest}
                draggable
                fileList={uploadDragFileList}
                onChange={(list) => { uploadDragFileList.value = list; }}
                aria-label="Upload 拖拽"
            />
        </div>

        <Divider>Upload：listType=picture 图片墙 + multiple 多选</Divider>

        <div>
            <Upload
                action="https://example.com/upload"
                customRequest={mockUploadRequest}
                listType="picture"
                multiple
                accept="image/*"
                fileList={uploadPictureFileList}
                onChange={(list) => { uploadPictureFileList.value = list; }}
                aria-label="Upload 图片墙"
            />
        </div>

        <Divider>Upload：limit=2 + maxSize 限制</Divider>

        <div>
            <Upload
                action="https://example.com/upload"
                customRequest={mockUploadRequest}
                multiple
                limit={2}
                maxSize={5000}
                onExceed={() => { uploadChangeLog.value = '超出数量限制'; }}
                aria-label="Upload 限制"
            />
        </div>

        <Divider>Upload：受控拒绝更新（回归防护：onChange 拒绝更新时移除文件不应污染 UI）</Divider>

        <div>
            <Upload
                action="https://example.com/upload"
                customRequest={mockUploadRequest}
                fileList={[{ uid: 'reject-1', name: 'locked.png', size: 2048, status: 'success', percent: 100 }]}
                onChange={() => {}}
                aria-label="Upload 受控拒绝更新示例"
            />
        </div>

        <Divider>Upload：disabled 禁用</Divider>

        <div>
            <Upload
                action="https://example.com/upload"
                disabled
                defaultFileList={[{ uid: 'd1', name: 'readonly.png', size: 2048, status: 'success', percent: 100 }]}
                aria-label="Upload 禁用"
            />
        </div>

        <Divider>Upload：beforeRemove/beforeClear/showClear/validateStatus/prompt</Divider>

        <div>
            <Upload
                action="https://example.com/upload"
                customRequest={mockUploadRequest}
                multiple
                showClear
                maxSize={5000}
                validateStatus="error"
                validateMessage="至少上传一个文件"
                prompt="支持 jpg/png，单个文件不超过 5MB"
                promptPosition="bottom"
                fileList={uploadAdvancedFileList}
                onChange={(list) => { uploadAdvancedFileList.value = list; }}
                beforeRemove={(file) => { uploadAdvancedLog.value = `尝试移除：${file.name}`; return true; }}
                beforeClear={() => { uploadAdvancedLog.value = '尝试清空'; return true; }}
                onClear={() => { uploadAdvancedLog.value = '已清空'; }}
                onSizeError={(file) => { uploadAdvancedLog.value = `文件过大：${file.name}`; }}
                onPreviewClick={(file) => { uploadAdvancedLog.value = `预览：${file.name}`; }}
                aria-label="Upload beforeRemove 示例"
            />
            <TypographyText type="secondary" aria-label="Upload 高级事件日志">{uploadAdvancedLog.value}</TypographyText>
        </div>

        <Divider>Upload：renderFileItem 自定义文件项渲染</Divider>

        <div>
            <Upload
                action="https://example.com/upload"
                customRequest={mockUploadRequest}
                fileList={uploadCustomFileList}
                onChange={(list) => { uploadCustomFileList.value = list; }}
                renderFileItem={(props) => (
                    <div style={{ display: 'flex', alignItems: 'center', gap: '8px', padding: '8px', border: '1px dashed var(--lotus-color-primary)' }}>
                        <span>★ {props.name}（{props.status}）</span>
                        <Button size="small" theme="borderless" onClick={props.onRemove}>移除</Button>
                    </div>
                )}
                aria-label="Upload renderFileItem 示例"
            />
        </div>

        <Divider>Upload：children 自定义触发区 + fileListTitle + picture 类型下 renderThumbnail/renderPicPreviewIcon/renderPicClose/renderPicInfo（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '360px' }}>
            <Upload
                action="https://example.com/upload"
                customRequest={mockUploadRequest}
                listType="picture"
                fileList={uploadPicRenderFileList}
                onChange={(list) => { uploadPicRenderFileList.value = list; }}
                showPicInfo
                fileListTitle="自定义标题文案"
                renderThumbnail={() => <div style={{ width: '100%', height: '100%', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'var(--lotus-color-fill-1)' }}>🖼️</div>}
                renderPicPreviewIcon={() => <span>🔍</span>}
                renderPicClose={({ remove }) => <Button size="small" theme="borderless" onClick={remove}>✕</Button>}
                renderPicInfo={(props) => <span>{props.name}（自定义信息）</span>}
                aria-label="Upload picture 自定义渲染示例"
            >
                <Button aria-label="Upload children 自定义触发区示例">自定义上传按钮</Button>
            </Upload>
        </div>

        <Divider>Upload：crop 图片裁剪集成（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '360px' }}>
            <Upload
                action="https://example.com/upload"
                customRequest={mockUploadRequest}
                listType="picture"
                crop
                fileList={uploadCropFileList}
                onChange={(list) => { uploadCropFileList.value = list; uploadCropLog.value = `文件数：${list.length}`; }}
                onCropError={(error) => { uploadCropLog.value = `裁剪出错：${error.message}`; }}
                aria-label="Upload crop 示例"
            />
            <TypographyText type="secondary" aria-label="Upload crop 事件日志">{uploadCropLog.value}</TypographyText>
        </div>

        <Divider>TagInput：基础用法（Enter/逗号新增，Backspace 删除最后一个）</Divider>

        <div style={{ width: '360px' }}>
            <TagInput
                value={tagInputValue}
                onChange={(v) => { tagInputValue.value = v; tagInputChangeLog.value = `变化：${v.join(',')}`; }}
                placeholder="输入后按 Enter 或逗号添加"
                aria-label="TagInput 基础"
            />
            <TypographyText type="secondary" aria-label="TagInput 事件日志">{tagInputChangeLog.value}</TypographyText>
        </div>

        <Divider>TagInput：maxTagCount 折叠 + showRestTagsPopover</Divider>

        <div style={{ width: '260px' }}>
            <TagInput
                value={tagInputFoldValue}
                onChange={(v) => { tagInputFoldValue.value = v; }}
                maxTagCount={3}
                aria-label="TagInput 折叠"
            />
        </div>

        <Divider>TagInput：draggable 拖拽排序</Divider>

        <div style={{ width: '360px' }}>
            <TagInput
                value={tagInputDragValue}
                onChange={(v) => { tagInputDragValue.value = v; }}
                draggable
                aria-label="TagInput 拖拽"
            />
        </div>

        <Divider>TagInput：showClear + allowDuplicates=false + max=5</Divider>

        <div style={{ width: '360px' }}>
            <TagInput
                defaultValue={['x']}
                showClear
                allowDuplicates={false}
                max={5}
                aria-label="TagInput 限制"
            />
        </div>

        <Divider>TagInput：disabled 禁用</Divider>

        <div style={{ width: '360px' }}>
            <TagInput defaultValue={['只读1', '只读2']} disabled aria-label="TagInput 禁用" />
        </div>

        <Divider>TagInput：insetLabel/insetLabelId（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '360px' }}>
            <TagInput
                defaultValue={['标签一']}
                insetLabel="标签"
                insetLabelId="tag-input-inset-label-demo"
                aria-label="TagInput insetLabel 示例"
            />
        </div>

        <Divider>TagInput：受控（外部按钮驱动）</Divider>

        <div style={{ width: '360px' }}>
            <TagInput
                value={tagInputControlledValue}
                onChange={(v) => { tagInputControlledValue.value = v; }}
                aria-label="TagInput 受控示例"
            />
            <Button onClick={() => { tagInputControlledValue.value = tagInputControlledValue.value.length > 0 ? [] : ['a', 'b']; }}>
                切换 TagInput 选中值
            </Button>
        </div>

        <Divider>TagInput：受控拒绝更新（回归防护：onChange 拒绝更新时退格/删除标签不应污染 UI）</Divider>

        <div style={{ width: '360px' }}>
            <TagInput
                value={['locked-a', 'locked-b']}
                onChange={() => {}}
                aria-label="TagInput 受控拒绝更新示例"
            />
        </div>

        <Divider>TagInput：maxLength（单标签片段最大字符数，超限拒绝该次输入并触发 onInputExceed）</Divider>

        <div style={{ width: '360px' }}>
            <TagInput
                maxLength={4}
                onInputExceed={(v) => { tagInputMaxLengthExceedLog.value = `超限：${v}`; }}
                aria-label="TagInput maxLength 示例"
            />
            <TypographyText type="secondary" aria-label="TagInput maxLength 超限日志">{tagInputMaxLengthExceedLog.value}</TypographyText>
        </div>

        <Divider>TagInput：renderTagItem 自定义标签渲染</Divider>

        <div style={{ width: '360px' }}>
            <TagInput
                defaultValue={['custom-a', 'custom-b']}
                renderTagItem={(value, index, onClose) => (
                    <Tag color="orange" onClose={onClose} closable>{`★ ${value}`}</Tag>
                )}
                aria-label="TagInput renderTagItem 示例"
            />
        </div>

        <Divider>TagInput：showContentTooltip=false（长标签不省略不提示，对比默认 true 的省略行为）</Divider>

        <div style={{ width: '200px' }}>
            <TagInput
                defaultValue={['这是一个很长很长的标签内容']}
                showContentTooltip={false}
                aria-label="TagInput showContentTooltip 关闭示例"
            />
        </div>

        <Divider>TagInput：clearIcon 自定义清除图标 + onKeyDown/onFocus/onBlur 透传</Divider>

        <div style={{ width: '360px' }}>
            <TagInput
                defaultValue={['x', 'y']}
                showClear
                clearIcon={<IconClose />}
                onKeyDown={(e) => { tagInputKeyDownLog.value = `按键：${e.key}`; }}
                onFocus={() => { tagInputFocusBlurLog.value = '聚焦'; }}
                onBlur={() => { tagInputFocusBlurLog.value = '失焦'; }}
                aria-label="TagInput clearIcon 与事件透传示例"
            />
            <TypographyText type="secondary" aria-label="TagInput keydown 日志">{tagInputKeyDownLog.value}</TypographyText>
            <TypographyText type="secondary" aria-label="TagInput focus/blur 日志">{tagInputFocusBlurLog.value}</TypographyText>
        </div>

        <Divider>TagInput：split 自定义拆分函数（按空格拆分，覆盖默认 separator 逻辑）</Divider>

        <div style={{ width: '360px' }}>
            <TagInput
                split={(input) => input.split(' ').filter(Boolean)}
                aria-label="TagInput split 自定义拆分示例"
            />
        </div>

        <Divider>TagInput：restTagsPopoverProps + expandRestTagsOnClick=false（折叠气泡点击不展开，仅保留 hover 预览）</Divider>

        <div style={{ width: '200px' }}>
            <TagInput
                defaultValue={['tag1', 'tag2', 'tag3', 'tag4', 'tag5']}
                maxTagCount={2}
                expandRestTagsOnClick={false}
                restTagsPopoverProps={{ position: 'bottom' }}
                aria-label="TagInput expandRestTagsOnClick 关闭示例"
            />
        </div>

        <Divider>PinCode：基础用法（format=number，6 位）</Divider>

        <div>
            <PinCode
                onChange={(v) => { pinCodeChangeLog.value = `变化：${v}`; }}
                onComplete={(v) => { pinCodeCompleteLog.value = `完成：${v}`; }}
                autoFocus={false}
                aria-label="PinCode 基础"
            />
            <TypographyText type="secondary" aria-label="PinCode 事件日志">{pinCodeChangeLog.value}</TypographyText>
            <TypographyText type="secondary" aria-label="PinCode 完成日志">{pinCodeCompleteLog.value}</TypographyText>
        </div>

        <Divider>PinCode：format=mixed，count=4</Divider>

        <div>
            <PinCode count={4} format="mixed" autoFocus={false} aria-label="PinCode 混合格式" />
        </div>

        <Divider>PinCode：size=large + validateStatus=error</Divider>

        <div>
            <PinCode size="large" validateStatus="error" defaultValue="12" autoFocus={false} aria-label="PinCode 错误态" />
        </div>

        <Divider>PinCode：disabled 禁用</Divider>

        <div>
            <PinCode disabled defaultValue="123456" autoFocus={false} aria-label="PinCode 禁用" />
        </div>

        <Divider>PinCode：受控（外部按钮驱动）</Divider>

        <div>
            <PinCode
                value={pinCodeControlledValue}
                onChange={(v) => { pinCodeControlledValue.value = v; }}
                count={4}
                autoFocus={false}
                aria-label="PinCode 受控示例"
            />
            <Button onClick={() => { pinCodeControlledValue.value = pinCodeControlledValue.value === '' ? '9876' : ''; }}>
                切换 PinCode 值
            </Button>
        </div>

        <Divider>PinCode：format 运行时动态切换（回归防护：Foundation opts 固化会让 format 切换后字符校验永远沿用挂载时刻的旧格式，详见 specs 踩坑 #98/#102）</Divider>

        <div>
            <PinCode
                count={4}
                format={pinCodeDynamicFormat}
                autoFocus={false}
                aria-label="PinCode format 动态切换示例"
            />
            <Button onClick={() => { pinCodeDynamicFormat.value = pinCodeDynamicFormat.value === 'number' ? 'mixed' : 'number'; }}>
                切换 PinCode format（当前：{pinCodeDynamicFormat.value}）
            </Button>
        </div>

        <Divider>PinCode：getPinCodeApi 命令式聚焦/失焦指定格（对齐 Semi ref.current.focus(index)/blur(index)）</Divider>

        <div>
            <PinCode
                count={4}
                autoFocus={false}
                getPinCodeApi={(api) => { pinCodeApiRef = api; }}
                aria-label="PinCode 命令式聚焦示例"
            />
            <Button onClick={() => pinCodeApiRef?.focus(2)}>聚焦第 3 格</Button>
            <Button onClick={() => pinCodeApiRef?.blur(2)}>失焦第 3 格</Button>
        </div>

        <Divider>Table：基础用法（排序 + 筛选）</Divider>

        <div>
            <Table
                columns={tableBasicColumns}
                dataSource={tableBasicData}
                pagination={false}
                onChange={(info) => { tableChangeLog.value = `sort=${JSON.stringify(info.sortState)} filter=${JSON.stringify(info.filterState)}`; }}
                aria-label="Table 基础"
            />
            <TypographyText type="secondary" aria-label="Table 变化日志">{tableChangeLog.value}</TypographyText>
        </div>

        <Divider>Table：行选择（checkbox 多选 + 全选）</Divider>

        <div>
            <Table
                columns={tableBasicColumns}
                dataSource={tableBasicData}
                pagination={false}
                rowSelection={track(() => ({
                    selectedRowKeys: tableSelectedKeys.value,
                    onChange: (keys) => { tableSelectedKeys.value = keys; },
                }))}
                aria-label="Table 行选择"
            />
            <TypographyText type="secondary" aria-label="Table 选中日志">{`已选：${tableSelectedKeys.value.join(',')}`}</TypographyText>
        </div>

        <Divider>Table：内置分页</Divider>

        <div>
            <Table
                columns={tablePageColumns}
                dataSource={tablePageData}
                pagination={{ pageSize: 5 }}
                aria-label="Table 分页"
            />
        </div>

        <Divider>Table：树形数据（父子级联选择）</Divider>

        <div>
            <Table
                columns={tableTreeColumns}
                dataSource={tableTreeData}
                pagination={false}
                rowSelection={{}}
                defaultExpandedRowKeys={['t1']}
                aria-label="Table 树形数据"
            />
        </div>

        <Divider>Table：展开行（expandedRowRender）</Divider>

        <div>
            <Table
                columns={tableExpandColumns}
                dataSource={tableBasicData}
                pagination={false}
                expandedRowRender={(record) => <span>{`${record.name} 的详细信息：城市 ${record.city}，年龄 ${record.age}`}</span>}
                aria-label="Table 展开行"
            />
        </div>

        <Divider>Table：固定列（左右两侧 fixed）</Divider>

        <div style={{ width: '400px' }}>
            <Table
                columns={tableFixedColumns}
                dataSource={tableBasicData}
                pagination={false}
                scroll={{ x: 700 }}
                aria-label="Table 固定列"
            />
        </div>

        <Divider>Table：选择列/展开列固定（rowSelection.fixed + expandCellFixed，临时验证用）</Divider>

        <div style={{ width: '400px' }}>
            <Table
                columns={tableFixedColumns}
                dataSource={tableBasicData}
                pagination={false}
                scroll={{ x: 900 }}
                rowSelection={{ fixed: true, clickRow: true }}
                expandedRowRender={(record) => <span>{record.name}</span>}
                expandCellFixed="right"
                aria-label="Table 选择/展开列固定验证"
            />
        </div>

        <Divider>Table：virtualize（1万行数据 + scroll.y 固定高度虚拟滚动，对齐 Select/Cascader/TreeSelect 已验证的实现模式；叠加行选择验证勾选态不受虚拟化裁剪影响）</Divider>

        <div>
            <Table
                columns={tableBasicColumns}
                dataSource={tableVirtualizeData}
                pagination={false}
                scroll={{ y: 240 }}
                virtualize={{ itemSize: 44 }}
                rowSelection={track(() => ({
                    selectedRowKeys: tableVirtualizeSelectedKeys.value,
                    onChange: (keys) => { tableVirtualizeSelectedKeys.value = keys; },
                }))}
                getVirtualizedListRef={(ref) => { tableVirtualListRef = ref; }}
                aria-label="Table 虚拟滚动示例"
            />
            <TypographyText type="secondary" aria-label="Table 虚拟滚动选中日志">{`已选：${tableVirtualizeSelectedKeys.value.length} 条`}</TypographyText>
            <Button aria-label="Table 滚动到第5000行" onClick={() => tableVirtualListRef?.scrollToItem(5000, 'start')}>滚动到第 5000 行</Button>
        </div>

        <Divider>Table：virtualize.itemSize 函数形式（可变行高，临时验证用——偶数行 32px，奇数行 64px） + onScroll</Divider>

        <div>
            <Table
                columns={tableBasicColumns}
                dataSource={tableVirtualizeData}
                pagination={false}
                scroll={{ y: 240 }}
                virtualize={{
                    itemSize: (index) => (index % 2 === 0 ? 32 : 64),
                    onScroll: (args) => { tableVirtualizeOnScrollLog.value = JSON.stringify(args); },
                }}
                aria-label="Table 可变行高虚拟滚动示例"
            />
            <TypographyText type="secondary" aria-label="Table onScroll 日志">{tableVirtualizeOnScrollLog.value}</TypographyText>
        </div>

        <Divider>Table：loading / bordered / size</Divider>

        <div>
            <Space vertical style={{ width: '100%' }}>
                <Table columns={tableBasicColumns} dataSource={tableBasicData} pagination={false} loading aria-label="Table loading" />
                <Table columns={tableBasicColumns} dataSource={tableBasicData} pagination={false} bordered size="small" aria-label="Table bordered small" />
            </Space>
        </div>

        <Divider>Table：resizable（拖拽调整列宽，"部门"列 resize=false 关闭）</Divider>

        <div>
            <Table
                columns={tableResizableColumns}
                dataSource={tableBasicData}
                pagination={false}
                resizable={{
                    onResize: (col) => { tableResizeLog.value = `resize: ${col.title} -> ${col.width}px`; },
                    onResizeStop: (col) => { tableResizeLog.value = `resizeStop: ${col.title} -> ${col.width}px`; },
                }}
                aria-label="Table resizable"
            />
            <TypographyText type="secondary" aria-label="Table resize 日志">{tableResizeLog.value}</TypographyText>
        </div>

        <Divider>Table：sticky（页面级吸顶表头，top 偏移 60px）+ showHeader/indentSize</Divider>

        <div tabIndex={0} style={{ height: '200px', overflow: 'auto', border: '1px solid var(--lotus-color-border)' }}>
            <div style={{ height: '80px' }}>滚动这个容器，观察表头吸顶</div>
            <Table columns={tableStickyColumns} dataSource={tableStickyData} pagination={false} sticky={{ top: 0 }} aria-label="Table sticky" />
        </div>

        <Divider>Table：rowSpan 单元格合并 + rowSpanHover 联动高亮</Divider>

        <div>
            <Table columns={tableRowSpanColumns} dataSource={tableRowSpanData} pagination={false} rowSpanHover aria-label="Table rowSpan" />
        </div>

        <Divider>Table：onHeaderRow（表头行注入自定义属性）+ showHeader=false</Divider>

        <div>
            <Space vertical style={{ width: '100%' }}>
                <Table
                    columns={tableBasicColumns}
                    dataSource={tableBasicData}
                    pagination={false}
                    onHeaderRow={() => ({ 'data-testid': 'custom-header-row' })}
                    aria-label="Table onHeaderRow"
                />
                <Table columns={tableBasicColumns} dataSource={tableBasicData} pagination={false} showHeader={false} aria-label="Table showHeader false" />
            </Space>
        </div>

        <Divider>Table：keepDOM（收起子行/展开内容仍保留 DOM，视觉隐藏）</Divider>

        <div>
            <Table
                columns={tableExpandColumns}
                dataSource={tableTreeData}
                pagination={false}
                expandedRowRender={(record: TablePerson) => <div>部门详情：{record.dept}</div>}
                keepDOM
                aria-label="Table keepDOM"
            />
        </div>

        <Divider>Table：indentSize（树形数据 + 展开行，自定义缩进 40px）</Divider>

        <div>
            <Table
                columns={tableExpandColumns}
                dataSource={tableTreeData}
                pagination={false}
                expandedRowRender={(record: TablePerson) => <div>部门详情：{record.dept}</div>}
                defaultExpandedRowKeys={['t1']}
                indentSize={40}
                aria-label="Table indentSize"
            />
        </div>

        <Divider>Table：groupBy 数据分组（点击标题行展开/收起）</Divider>

        <div>
            <Table
                columns={tableGroupColumns}
                dataSource={tableGroupData}
                pagination={false}
                groupBy="dept"
                clickGroupedRowToExpand
                defaultExpandAllGroupRows
                onGroupedRow={() => ({ 'data-testid': 'group-row' })}
                renderGroupSection={(groupKey: string) => `分组：${groupKey}`}
                aria-label="Table groupBy"
            />
        </div>

        <Divider>Table：groupBy + 分页组合（pageSize=6，分页按打平后整体顺序切，组标题只在本组数据落在本页时出现）</Divider>

        <div>
            <Table
                columns={tableGroupColumns}
                dataSource={tableGroupPageData}
                pagination={{ pageSize: 6 }}
                groupBy="dept"
                defaultExpandAllGroupRows
                aria-label="Table groupBy 分页"
            />
        </div>

        <Divider>Table：空数据</Divider>

        <div>
            <Table columns={tableBasicColumns} dataSource={[]} pagination={false} aria-label="Table 空数据" />
        </div>

        <Divider>Form：基本表单 + 校验规则 + formApi</Divider>

        <div style={{ width: '360px' }}>
            <Form
                initValues={{ username: '', age: undefined, businessLine: undefined, agree: false }}
                getFormApi={(api) => { formApiRef = api; }}
                onSubmit={(values) => { formSubmitResult.value = `提交成功：${JSON.stringify(values)}`; }}
                onSubmitFail={(errors) => { formSubmitResult.value = `提交失败：${JSON.stringify(errors)}`; }}
            >
                <Field
                    field="username"
                    label="用户名"
                    rules={[
                        { required: true, message: '用户名不能为空' },
                        {
                            validator: (value) =>
                                new Promise<string | undefined>((resolve) => {
                                    setTimeout(() => resolve(value === 'admin' ? '用户名已被占用' : undefined), 600);
                                }),
                        },
                    ]}
                    Comp={FormUsernameInput}
                />
                <Field
                    field="age"
                    label="年龄"
                    rules={[{ required: true, message: '年龄不能为空' }, { min: 18, message: '未满 18 岁' }]}
                    Comp={FormAgeInput}
                />
                <Field
                    field="businessLine"
                    label="业务线"
                    rules={[{ required: true, message: '请选择业务线' }]}
                    Comp={FormBusinessLineSelect}
                />
                <Field
                    field="agree"
                    noLabel
                    rules={[{ validator: (value) => (value ? undefined : '请先同意用户协议') }]}
                    Comp={FormAgreeCheckbox}
                />
                <Space>
                    <Button htmlType="submit">提交</Button>
                    <Button htmlType="reset">重置</Button>
                    <Button onClick={() => formApiRef?.setValue('username', '预填用户名')}>外部设置用户名</Button>
                </Space>
            </Form>
            @if (formSubmitResult.value) {
                <div style={{ marginTop: '12px' }}>{formSubmitResult.value}</div>
            }
        </div>

        <Divider>Form：字段联动（Semi 无专门联动 API，监听 onValueChange + formApi.setValue 驱动关联字段）</Divider>

        <div style={{ width: '360px' }}>
            <Form
                initValues={{ sex: undefined, note: '' }}
                getFormApi={(api) => { linkageFormApiRef = api; }}
                onValueChange={handleLinkageValueChange}
            >
                <Field field="sex" label="性别" Comp={FormGenderSelect} />
                <Field field="note" label="备注" Comp={FormNoteInput} />
            </Form>
        </div>

        <Divider>Form：ArrayField（动态增删字段数组，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '400px' }}>
            <Form
                initValues={{ contacts: ['张三'] }}
                getFormApi={(api) => { arrayFieldFormApiRef = api; }}
                onSubmit={(values) => { arrayFieldSubmitResult.value = `提交成功：${JSON.stringify(values)}`; }}
            >
                <ArrayField field="contacts" Comp={FormContactsArrayFieldContent} />
                <Button htmlType="submit">提交联系人</Button>
            </Form>
            @if (arrayFieldSubmitResult.value) {
                <div style={{ marginTop: '12px' }}>{arrayFieldSubmitResult.value}</div>
            }
        </div>

        <Divider>Form：Slot（不绑定字段名的纯布局占位，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '360px' }}>
            <Form initValues={{}}>
                <Slot label="说明">
                    <TypographyText type="secondary">这是一段不属于任何字段的说明文字，但复用了 Field 的 label/控件两栏布局。</TypographyText>
                </Slot>
            </Form>
        </div>

        <Divider>Form：extraText / validateStatus 覆盖 / layout（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '360px' }}>
            <Form initValues={{ nickname: '' }} layout="horizontal">
                <Field
                    field="nickname"
                    label="昵称"
                    extraText="昵称将展示给其他用户"
                    validateStatus="warning"
                    Comp={FormUsernameInput}
                />
            </Form>
        </div>

        <Divider>Form：trigger=mount + scrollToField/scrollToError（对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <div style={{ width: '360px' }}>
            <Form
                initValues={{ scrollBusinessLine: undefined, scrollAge: undefined }}
                getFormApi={(api) => { scrollFormApiRef = api; }}
            >
                <Field
                    field="scrollBusinessLine"
                    label="业务线（trigger=mount 示例）"
                    trigger={['mount', 'blur']}
                    rules={[{ required: true, message: '挂载时已触发校验：业务线不能为空' }]}
                    Comp={FormBusinessLineSelect}
                />
                <div style={{ height: '200px' }} />
                <Field
                    field="scrollAge"
                    label="年龄（trigger=mount 示例）"
                    rules={[{ required: true, message: '年龄不能为空' }]}
                    Comp={FormScrollAgeInput}
                />
                <Space>
                    <Button onClick={() => scrollFormApiRef?.scrollToField('scrollAge')}>滚动到年龄字段</Button>
                    <Button onClick={() => scrollFormApiRef?.scrollToError()}>滚动到第一个错误字段</Button>
                </Space>
            </Form>
        </div>

        <Divider>ConfigProvider：切换 locale 后文案实时更新（不重新挂载）</Divider>

        <ConfigProvider locale={track(() => localeIsEnglish.value ? enUS : zhCN)}>
            <div style={{ width: '360px' }}>
                <Space style={{ marginBottom: '12px' }}>
                    <Button onClick={() => { localeIsEnglish.value = !localeIsEnglish.value; }}>
                        {localeIsEnglish.value ? 'Switch to 中文' : '切换到 English'}
                    </Button>
                </Space>
                <Form
                    initValues={{ localeUsername: '' }}
                    getFormApi={(api) => { localeFormApiRef.value = api; }}
                >
                    <Field
                        field="localeUsername"
                        label="Username / 用户名"
                        rules={[{ required: true }]}
                        Comp={FormUsernameInput}
                    />
                </Form>
                <div style={{ width: '200px', marginTop: '12px' }}>
                    <Input showClear defaultValue="lotus" aria-label="ConfigProvider Input 示例" />
                </div>
                <div style={{ width: '240px', marginTop: '12px' }}>
                    <DatePicker aria-label="ConfigProvider DatePicker 示例" />
                </div>
                <div style={{ width: '160px', marginTop: '12px' }}>
                    <TimePicker use12Hours aria-label="ConfigProvider TimePicker 示例" />
                </div>
                <div style={{ width: '320px', marginTop: '12px' }}>
                    <Calendar mode="week" height={200} aria-label="ConfigProvider Calendar 示例" />
                </div>
                <div style={{ marginTop: '12px' }}>
                    <Button onClick={() => { localeModalVisible.value = true; }}>ConfigProvider Modal 示例</Button>
                    <Modal title="locale Modal" visible={localeModalVisible} onCancel={() => { localeModalVisible.value = false; }} onOk={() => { localeModalVisible.value = false; }}>
                        <p>关闭按钮的 aria-label 跟随 locale</p>
                    </Modal>
                </div>
            </div>
        </ConfigProvider>

        <Divider>ConfigProvider：mode 切换暗色主题（写入 document.documentElement 的 data-theme，全局生效，对齐 Semi 暗色模式的全局语义——但 Semi 的 ConfigProvider 本身并不承载主题能力，这是 lotus 自己 Phase 5 spec 承诺的能力）</Divider>

        <ConfigProvider mode={configProviderThemeMode}>
            <div style={{ padding: '16px', border: '1px solid var(--lotus-color-border)', borderRadius: 'var(--lotus-border-radius-medium)' }}>
                <Space style={{ marginBottom: '12px' }}>
                    <Button onClick={() => { configProviderThemeMode.value = configProviderThemeMode.value === 'dark' ? 'light' : 'dark'; }}>
                        {configProviderThemeMode.value === 'dark' ? '切换到 light' : '切换到 dark'}
                    </Button>
                </Space>
                <Space>
                    <Button theme="solid" type="primary">Button</Button>
                    <Input style={{ width: '160px' }} defaultValue="Input" aria-label="ConfigProvider mode 示例 Input" />
                    <Select
                        style={{ width: '160px' }}
                        optionList={businessLineOptions}
                        placeholder="Select"
                        aria-label="ConfigProvider mode 示例 Select"
                    />
                    <Button onClick={() => { configProviderModalVisible.value = true; }}>打开 mode 示例 Modal</Button>
                </Space>
                <Modal
                    visible={configProviderModalVisible}
                    title="mode 示例 Modal"
                    onOk={() => { configProviderModalVisible.value = false; }}
                    onCancel={() => { configProviderModalVisible.value = false; }}
                    aria-label="ConfigProvider mode 示例 Modal"
                >
                    这个 Modal 也会跟随 mode 切换
                </Modal>
                <div style={{ marginTop: '12px' }}>
                    <Table
                        dataSource={[{ key: '1', name: '张三', age: 28 }]}
                        columns={[
                            { title: '姓名', key: 'name', dataIndex: 'name' },
                            { title: '年龄', key: 'age', dataIndex: 'age' },
                        ]}
                        aria-label="ConfigProvider mode 示例 Table"
                    />
                </div>
            </div>
        </ConfigProvider>

        <Divider>ConfigProvider：direction 切换 RTL（写入原生 dir 属性到 document.documentElement，Tag/Slider 等组件的 CSS 逻辑属性与 JS 拖拽方向随之镜像）</Divider>

        <ConfigProvider direction={configProviderDirection}>
            <div style={{ padding: '16px', border: '1px solid var(--lotus-color-border)', borderRadius: 'var(--lotus-border-radius-medium)' }}>
                <Space style={{ marginBottom: '12px' }}>
                    <Button onClick={() => { configProviderDirection.value = configProviderDirection.value === 'rtl' ? 'ltr' : 'rtl'; }}>
                        {configProviderDirection.value === 'rtl' ? '切换到 ltr' : '切换到 rtl'}
                    </Button>
                    <Button onClick={() => { rtlSidebarVisible.value = true; }}>打开 RTL 示例 Sidebar</Button>
                    <Button onClick={() => { rtlModalVisible.value = true; }}>打开 RTL 示例 Modal</Button>
                    <Button onClick={() => { rtlSideSheetVisible.value = true; }}>打开 RTL 示例 SideSheet</Button>
                </Space>
                <SideSheet
                    visible={rtlSideSheetVisible}
                    title="RTL 示例 SideSheet"
                    onCancel={() => { rtlSideSheetVisible.value = false; }}
                    aria-label="ConfigProvider direction 示例 SideSheet"
                >
                    标题文字应右对齐。
                </SideSheet>
                <Modal
                    visible={rtlModalVisible}
                    title="RTL 示例 Modal"
                    icon={<span style={{ fontSize: '18px' }}>⚠️</span>}
                    onOk={() => { rtlModalVisible.value = false; }}
                    onCancel={() => { rtlModalVisible.value = false; }}
                    aria-label="ConfigProvider direction 示例 Modal"
                >
                    关闭按钮应贴左上角，图标应贴右上角，底部确认/取消按钮应靠左排列。
                </Modal>
                <div style={{ marginBottom: '12px' }}>
                    <Tag closable aria-label="ConfigProvider direction 示例 Tag">RTL 示例标签</Tag>
                    <span style={{ marginInlineStart: '24px' }}>
                        <Badge count={5} aria-label="ConfigProvider direction 示例 Badge">
                            <Avatar size="small">L</Avatar>
                        </Badge>
                    </span>
                </div>
                <div style={{ width: '320px' }}>
                    <Slider defaultValue={30} aria-label="ConfigProvider direction 示例 Slider" />
                </div>
                <div style={{ marginTop: '12px' }}>
                    <Pagination total={95} defaultCurrentPage={1} aria-label="ConfigProvider direction 示例 Pagination" />
                </div>
                <div style={{ marginTop: '12px', width: '280px' }}>
                    <DatePicker aria-label="ConfigProvider direction 示例 DatePicker" />
                </div>
                <div style={{ marginTop: '12px' }}>
                    <Rating defaultValue={2} aria-label="ConfigProvider direction 示例 Rating" />
                </div>
                <div style={{ marginTop: '12px', width: '400px', height: '160px' }}>
                    <Carousel
                        items={[
                            <div style={{ width: '100%', height: '100%', background: 'var(--lotus-color-primary-light-default)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}><TypographyText>RTL 1</TypographyText></div>,
                            <div style={{ width: '100%', height: '100%', background: 'var(--lotus-color-success-light-default)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}><TypographyText>RTL 2</TypographyText></div>,
                        ]}
                        autoPlay={false}
                        aria-label="ConfigProvider direction 示例 Carousel"
                    />
                </div>
                <div style={{ marginTop: '12px', width: '400px' }}>
                    <AudioPlayer
                        audioUrl={[
                            { src: '/demo-track-1.mp3', title: 'RTL 曲目一' },
                            { src: '/demo-track-2.mp3', title: 'RTL 曲目二' },
                        ]}
                        aria-label="ConfigProvider direction 示例 AudioPlayer"
                    />
                </div>
                <Sidebar
                    visible={rtlSidebarVisible}
                    title="RTL 示例 Sidebar"
                    mode={rtlSidebarMode}
                    renderMainContent={() => (
                        <div style={{ padding: '12px' }}>
                            <Button onClick={() => { rtlSidebarMode.value = 'code'; }}>进入 RTL 详情视图</Button>
                            <div style={{ marginTop: '8px' }}>RTL 模式下应贴视口左侧，resize 手柄在其右边缘。</div>
                        </div>
                    )}
                    renderDetailContent={() => <div style={{ padding: '12px' }}>RTL 详情视图：返回箭头应指向右侧。</div>}
                    onBackWard={() => { rtlSidebarMode.value = 'main'; }}
                    onCancel={() => { rtlSidebarVisible.value = false; rtlSidebarMode.value = 'main'; }}
                    resizable
                    aria-label="ConfigProvider direction 示例 Sidebar"
                />
            </div>
        </ConfigProvider>

        <Divider>ConfigProvider：getPopupContainer（全局默认浮层挂载容器，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <ConfigProvider getPopupContainer={() => configProviderPopupContainerNode.value}>
            <div
                ref={configProviderPopupContainerNode.value}
                style={{ position: 'relative', padding: '16px', border: '1px dashed var(--lotus-color-border)', borderRadius: 'var(--lotus-border-radius-medium)', width: '320px' }}
            >
                <TypographyText type="secondary">下拉浮层应挂载在这个虚线容器内部。</TypographyText>
                <div style={{ marginTop: '8px' }}>
                    <Select
                        aria-label="ConfigProvider getPopupContainer 示例"
                        placeholder="点击展开下拉"
                        optionList={[
                            { value: 'a', label: '选项 A' },
                            { value: 'b', label: '选项 B' },
                        ]}
                    />
                </div>
            </div>
        </ConfigProvider>

        <Divider>ConfigProvider：timeZone（全局默认时区，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <ConfigProvider timeZone="+09:00">
            <div style={{ width: '260px' }}>
                <TimePicker
                    defaultValue={new Date('2026-01-01T12:00:00.000Z')}
                    onChange={(v) => { configProviderTimeZoneLog.value = `ConfigProvider timeZone onChange：${v ? (v as Date).toISOString() : 'null'}`; }}
                    aria-label="ConfigProvider timeZone 示例"
                />
                <TypographyText type="secondary" aria-label="ConfigProvider timeZone 事件日志">{configProviderTimeZoneLog.value}</TypographyText>
            </div>
        </ConfigProvider>

        <Divider>ConfigProvider：responsiveObserve + onBreakpoint（响应式断点监听，对齐 Semi，此前 lotus 完全没有实现）</Divider>

        <ConfigProvider responsiveObserve>
            <ConfigProviderBreakpointWatcher />
        </ConfigProvider>

        <Divider>CodeHighlight：代码高亮</Divider>

        <div style={{ display: 'flex', flexDirection: 'column', gap: '16px', maxWidth: '640px' }}>
            <CodeHighlight
                class="demo-code-highlight-ts"
                language="typescript"
                code={`function greet(name: string): string {\n  return \`Hello, \${name}!\`;\n}\n\nconsole.log(greet('lotus'));`}
            />
            <CodeHighlight
                class="demo-code-highlight-css"
                language="css"
                lineNumber={false}
                code={`.lotus-button {\n  border-radius: 4px;\n  background: var(--lotus-color-primary);\n}`}
            />
            <CodeHighlight
                class="demo-code-highlight-json"
                language="json"
                defaultTheme={false}
                code={`{\n  "name": "lotus",\n  "version": "0.0.0"\n}`}
            />
        </div>

        <Divider>MarkdownRender：Markdown 渲染</Divider>

        <div style={{ maxWidth: '640px' }}>
            <MarkdownRender
                class="demo-markdown-render"
                raw={`# 标题一\n\n段落文本，包含 **加粗** 和 *斜体*，以及 [链接](https://example.com)。\n\n- 列表项一\n- 列表项二\n\n| 姓名 | 年龄 |\n| --- | --- |\n| 张三 | 20 |\n| 李四 | 25 |\n\n\`\`\`ts\nfunction greet(name: string): string {\n  return \`Hello, \${name}!\`;\n}\n\`\`\`\n\n行内代码 \`const a = 1\` 示例。\n\n![示例图片](/images/markdown-example.svg)\n\n<script>alert('xss')<\/script>\n\n> 引用文本示例。\n`}
            />
        </div>

        <div style={{ maxWidth: '640px', marginTop: '12px' }}>
            <MarkdownRender
                class="demo-markdown-components"
                components={{ a: DemoMdLink, code: DemoMdCode }}
                raw={`自定义 [链接](https://example.com/x) 与 \`inline\`。\n\n\`\`\`js\nconst x = 1;\n\`\`\`\n`}
            />
        </div>

        <Divider>JsonViewer：JSON 查看器</Divider>

        <div style={{ display: 'flex', gap: '24px', flexWrap: 'wrap' }}>
            <div style={{ width: '360px' }}>
                <JsonViewer
                    class="demo-json-viewer-default"
                    value={{
                        name: 'lotus',
                        version: '0.0.0',
                        private: true,
                        keywords: ['ripple', 'tsrx', 'ui'],
                        author: { name: '张三', age: 20 },
                        homepage: null,
                    }}
                />
            </div>
            <div style={{ width: '360px' }}>
                <JsonViewer
                    class="demo-json-viewer-expanded"
                    defaultExpandDepth={Infinity}
                    showCopy={false}
                    value={{ a: { b: { c: [1, 2, 3] } } }}
                />
            </div>
            <div>
                <TypographyText type="secondary">width/height（超出容器尺寸时滚动）</TypographyText>
                <JsonViewer
                    aria-label="JsonViewer width height"
                    width={300}
                    height={150}
                    value={{ a: 1, b: 2, c: 3, d: 4, e: 5, f: 6, g: 7, h: 8 }}
                    defaultExpandDepth={Infinity}
                />
            </div>
            <div>
                <TypographyText type="secondary">editable（点击叶子值原地编辑，Enter/失焦提交，Esc 取消）</TypographyText>
                <JsonViewer
                    aria-label="JsonViewer editable"
                    editable
                    value={jsonViewerEditableValue}
                    onChange={(next) => { jsonViewerEditableValue.value = next; }}
                    defaultExpandDepth={Infinity}
                />
            </div>
            <div>
                <TypographyText type="secondary">showSearch（搜索 key/叶子值，自动展开+高亮定位+上一个/下一个）</TypographyText>
                <JsonViewer
                    aria-label="JsonViewer showSearch"
                    showSearch
                    height={200}
                    value={{
                        users: [
                            { name: 'Alice', role: 'admin' },
                            { name: 'Bob', role: 'user' },
                            { name: 'Charlie', role: 'user' },
                        ],
                        total: 3,
                    }}
                />
            </div>
        </div>

        <Divider>Chat：聊天组件</Divider>

        <div class="demo-chat" style={{ width: '520px', height: '520px', border: '1px solid var(--lotus-color-border)', borderRadius: 'var(--lotus-border-radius-medium)' }}>
            <Chat
                chats={chatMessages}
                roleConfig={{
                    user: { name: '我', avatar: svgImage(48, 48, '#94a3b8', '我') },
                    assistant: { name: 'lotus 助手', avatar: svgImage(48, 48, '#3b82f6', 'L') },
                }}
                hints={chatHints}
                showStopGenerate={true}
                showClearContext={true}
                uploadProps={{ action: 'https://example.com/upload', customRequest: mockUploadRequest }}
                getChatApi={(api: ChatApi) => { chatApi = api; }}
                onChatsChange={(next) => { chatMessages.value = next; }}
                onHintClick={() => { chatHints.value = []; }}
                onMessageSend={(content) => { chatSendLog.value = `发送：${content}`; simulateChatReply(); }}
                onMessageReset={() => simulateChatReply(true)}
                onStopGenerator={() => { stopChatReply(); }}
                onClear={() => { chatSendLog.value = '已清空上下文'; }}
            />
        </div>
        <Space>
            <TypographyText type="secondary" aria-label="Chat 事件日志">{chatSendLog.value}</TypographyText>
            <Button onClick={() => chatApi?.sendMessage('通过 API 发送')}>API 发送</Button>
        </Space>

        <Divider>AudioPlayer：音频播放器</Divider>

        <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
            <div class="demo-audio-player-single" style={{ width: '360px' }}>
                <AudioPlayer audioUrl="/demo-track-1.mp3" />
            </div>
            <div class="demo-audio-player-playlist" style={{ width: '360px' }}>
                <AudioPlayer
                    theme="light"
                    audioUrl={[
                        { src: '/demo-track-1.mp3', title: '演示曲目一' },
                        { src: '/demo-track-2.mp3', title: '演示曲目二' },
                    ]}
                />
            </div>
        </div>

        <Divider>VideoPlayer：视频播放器</Divider>

        <div style={{ marginBottom: '8px' }}>
            <Button onClick={() => { videoPlayerMounted.value = !videoPlayerMounted.value; }}>
                {videoPlayerMounted.value ? '卸载 VideoPlayer（验证定时器/监听器清理）' : '重新挂载 VideoPlayer'}
            </Button>
        </div>
        @if (videoPlayerMounted.value) {
            <div class="demo-video-player" style={{ width: '480px' }}>
                <VideoPlayer src="/demo-video.mp4" width="100%" height={270} />
            </div>
        }

        <Divider>Lottie：动画</Divider>

        <div class="demo-lottie-wrap" style={{ display: 'flex', alignItems: 'center', gap: '16px' }}>
            @if (lottieMounted.value) {
                <div class="demo-lottie" style={{ width: '160px', height: '160px', border: '1px solid var(--lotus-color-border)' }}>
                    <Lottie
                        params={{ path: '/demo-lottie.json' }}
                        width="160px"
                        height="160px"
                        getAnimationInstance={(instance) => { lottieInstance = instance; }}
                    />
                </div>
            }
<div class="demo-lottie-tracked" data-loads="0" style={{ display: 'flex', gap: '8px', alignItems: 'center' }}>
                <Lottie
                    params={lottieParams}
                    width="80px"
                    height="80px"
                    data-demo="lottie-tracked"
                    getAnimationInstance={(instance) => {
                        const el = document.querySelector('.demo-lottie-tracked') as HTMLElement | null;
                        if (el && instance) { el.dataset.loads = String(Number(el.dataset.loads) + 1); el.dataset.name = String(instance.name); }
                    }}
                />
                <Button onClick={() => { lottieParams.value = { path: '/demo-lottie.json', name: 'second' }; }}>切换 params（track 传入）</Button>
            </div>
            <Space>
                <Button onClick={() => lottieInstance?.play()}>播放</Button>
                <Button onClick={() => lottieInstance?.pause()}>暂停</Button>
                <Button onClick={() => lottieInstance?.stop()}>停止</Button>
                <Button onClick={() => lottieInstance?.setSpeed(2)}>2 倍速</Button>
                <Button onClick={() => { lottieMounted.value = !lottieMounted.value; }}>
                    {lottieMounted.value ? '卸载 Lottie（验证 destroy 清理）' : '重新挂载 Lottie'}
                </Button>
            </Space>
        </div>

        <Divider>DragMove：拖拽移动</Divider>

        <div class="demo-drag-move-constrainer" style={{ position: 'relative', width: '400px', height: '240px', border: '1px solid var(--lotus-color-border)', overflow: 'hidden' }}>
            <DragMove class="demo-drag-move-target" constrainer="parent">
                <div style={{
                    width: '80px',
                    height: '80px',
                    background: 'var(--lotus-color-primary)',
                    color: '#fff',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    borderRadius: 'var(--lotus-border-radius-medium)',
                    userSelect: 'none',
                }}>
                    拖我
                </div>
            </DragMove>
        </div>

        <div class="demo-drag-move-styled-box" style={{ position: 'relative', width: '400px', height: '160px', marginTop: '12px', border: '1px solid var(--lotus-color-border)' }}>
            <DragMove
                class="demo-drag-move-styled"
                style={{ top: '20px', left: '20px' }}
                onMouseMove={() => { const el = document.querySelector('.demo-drag-move-styled') as HTMLElement; el.dataset.moves = String(Number(el.dataset.moves ?? 0) + 1); }}
            >
                <div style={{ width: '60px', height: '60px', background: 'var(--lotus-color-success)', userSelect: 'none' }}>style.top</div>
            </DragMove>
        </div>
        <div class="demo-drag-move-custom-box" style={{ position: 'relative', width: '400px', height: '120px', marginTop: '12px', border: '1px solid var(--lotus-color-border)' }}>
            <DragMove
                class="demo-drag-move-custom"
                customMove={(el: HTMLElement, top: number, left: number) => { el.style.transform = `translate(${left}px, ${top}px)`; }}
            >
                <div style={{ width: '60px', height: '60px', background: 'var(--lotus-color-warning)', userSelect: 'none' }}>custom</div>
            </DragMove>
        </div>

        <Divider>HotKeys：快捷键</Divider>

        <div class="demo-hotkeys" style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <span>按下</span>
            <HotKeys
                hotKeys={['control', 's']}
                preventDefault={true}
                onHotKey={() => { hotKeyTriggerCount.value = hotKeyTriggerCount.value + 1; }}
            />
            <span class="demo-hotkeys-count">触发次数：{hotKeyTriggerCount.value}</span>
        </div>

        <Divider>HotKeys：onClick 可点击提示徽标（回归防护：键盘用户应能用 Enter/Space 等效触发点击，Class C 补齐键盘无障碍）</Divider>

        <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <HotKeys
                hotKeys={['control', 'k']}
                aria-label="HotKeys 可点击示例"
                onClick={() => { hotKeyClickLog.value = '点击生效'; }}
            />
            <TypographyText type="secondary" aria-label="HotKeys 点击日志">{hotKeyClickLog.value}</TypographyText>
        </div>

        <Divider>控制流首行插值回归（Steps icon / HotKeys render / NavFooter children / Table rowSelection.title）</Divider>

        <div class="demo-first-line-expr">
            <Steps
                current={0}
                items={[{ title: '自定义', icon: <IconSetting aria-label="步骤自定义图标" /> }, { title: '默认' }]}
                aria-label="自定义图标步骤条"
            />
            <HotKeys hotKeys={['control', 'j']} render={() => <span class="demo-hotkeys-render">自定义快捷键渲染</span>} />
            <Nav style={{ width: '220px' }}>
                <NavItem itemKey="a" text="一项" />
                <NavFooter><span class="demo-nav-footer-child">底部自定义内容</span></NavFooter>
            </Nav>
            <Table
                columns={tableTreeColumns}
                dataSource={tableTreeData}
                pagination={false}
                rowSelection={{ title: <span class="demo-row-selection-title">选择</span> }}
                aria-label="Table 自定义选择列标题"
            />
        </div>

        <Divider>Sidebar：AI 侧边信息栏</Divider>

        <div class="demo-sidebar">
            <Space>
                <Button onClick={() => { sidebarMode.value = 'main'; sidebarVisible.value = true; }}>打开主视图</Button>
                <Button onClick={() => { sidebarMode.value = 'code'; sidebarVisible.value = true; }}>打开代码详情</Button>
                <Button onClick={() => { sidebarMode.value = 'file'; sidebarVisible.value = true; }}>打开文件详情</Button>
            </Space>
            <div class="demo-sidebar-backward-log">{sidebarBackWardLog.value}</div>

            <Sidebar
                visible={sidebarVisible}
                mode={sidebarMode}
                title="AI 助手"
                detailContent={track(() => sidebarMode.value === 'code' ? sidebarCodeDetail : sidebarMode.value === 'file' ? sidebarFileDetail : undefined)}
                options={[
                    { key: 'mcp', name: 'MCP 工具配置' },
                    { key: 'annotation', name: '引用溯源' },
                ]}
                renderMainContent={() => (
                    <div class="demo-sidebar-main">
                        <SidebarMCPConfigure
                            options={[
                                { value: 'web-search', label: 'Web Search', desc: '联网搜索工具', active: true, disabled: true, configure: true } as SidebarMCPOption,
                                { value: 'calculator', label: 'Calculator', desc: '数值计算工具', active: false },
                            ]}
                            customOptions={[{ value: 'my-tool', label: '我的自定义工具', active: false, configure: true } as SidebarMCPOption]}
                        />
                        <SidebarAnnotation
                            info={[
                                {
                                    key: 'group-1',
                                    header: '参考资料',
                                    annotations: [
                                        { type: 'text', title: 'lotus 组件库文档', detail: '对齐 Semi Design 的 tsrx 组件库', siteName: 'lotus docs', order: 1 },
                                    ],
                                } as SidebarAnnotationGroup,
                            ]}
                        />
                    </div>
                )}
                onCancel={() => { sidebarVisible.value = false; }}
                onBackWard={() => {
                    sidebarBackWardLog.value = `返回触发：${sidebarMode.value}`;
                    sidebarMode.value = 'main';
                }}
            />
        </div>

        <Divider>AiChatDialogue：AI 对话</Divider>

        <div class="demo-ai-chat-dialogue" style={{ height: '360px', border: '1px solid var(--lotus-color-border)', borderRadius: '8px' }}>
            <AiChatDialogue
                chats={aiDialogueMessages}
                roleConfig={{ user: { name: '我' }, assistant: { name: 'Lotus AI' } }}
                hints={['介绍一下 lotus 组件库', '帮我写一段 TypeScript 代码']}
                showReset={true}
                onChatsChange={(next: AiDialogueMessage[]) => { aiDialogueMessages.value = next; }}
                onMessageGoodFeedback={() => console.log('good feedback')}
                onMessageBadFeedback={() => console.log('bad feedback')}
                getAiChatDialogueApi={(api: AiChatDialogueApi) => { aiDialogueApi = api; }}
            />
        </div>
        <div class="demo-ai-chat-dialogue-controls" style={{ display: 'flex', gap: '8px', marginTop: '8px' }}>
            <Button
                onClick={() => {
                    const chunks = [
                        { type: 'response.output_item.added', sequence_number: 0, output_index: 0, item: { type: 'message' } },
                        { type: 'response.output_text.delta', sequence_number: 1, output_index: 0, content_index: 0, delta: '这是' },
                    ];
                    const result = streamingResponseToMessage(chunks, aiStreamState);
                    aiStreamState = result?.nextState ?? null;
                    const message = result?.message;
                    if (message) {
                        aiDialogueMessages.value = [...aiDialogueMessages.value, { ...message, id: 'ai-stream-demo' }];
                        aiStreamingLog.value = '流式消息已开始';
                    }
                }}
            >模拟流式回复开始</Button>
            <Button
                onClick={() => {
                    const chunks = [{ type: 'response.output_text.delta', sequence_number: 2, output_index: 0, content_index: 0, delta: '流式增量文本，逐步追加。' }];
                    const result = streamingResponseToMessage(chunks, aiStreamState);
                    aiStreamState = result?.nextState ?? null;
                    const message = result?.message;
                    if (message) {
                        aiDialogueMessages.value = aiDialogueMessages.value.map((m) => (m.id === 'ai-stream-demo' ? { ...message, id: 'ai-stream-demo' } : m));
                        aiStreamingLog.value = '流式消息已追加增量';
                    }
                }}
            >追加流式增量</Button>
            <Button
                onClick={() => {
                    const chunks = [{ type: 'response.completed', sequence_number: 3, response: { status: 'completed' } }];
                    const result = streamingResponseToMessage(chunks, aiStreamState);
                    aiStreamState = result?.nextState ?? null;
                    const message = result?.message;
                    if (message) {
                        aiDialogueMessages.value = aiDialogueMessages.value.map((m) => (m.id === 'ai-stream-demo' ? { ...message, id: 'ai-stream-demo' } : m));
                        aiStreamingLog.value = '流式消息已完成（回归防护：aria-live 应从生成期间的 off 恢复为 polite，详见 specs 踩坑记录）';
                    }
                }}
            >标记流式完成</Button>
            <Button onClick={() => aiDialogueApi?.scrollToTop()}>滚动到顶部</Button>
            <Button onClick={() => aiDialogueApi?.scrollToBottom()}>滚动到底部</Button>
            <span class="demo-ai-streaming-log">{aiStreamingLog.value}</span>
        </div>

        <Divider>AiChatInput：AI 输入框</Divider>

        <div class="demo-ai-chat-input" style={{ maxWidth: '600px' }}>
            <AiChatInput
                placeholder="输入消息，或按 / 触发技能..."
                skillHotKey="/"
                skills={[
                    { value: 'translate', label: '翻译', hasTemplate: true },
                    { value: 'summarize', label: '总结' },
                ]}
                suggestions={['介绍一下 lotus 组件库', '帮我写一段 TypeScript 代码']}
                onSuggestClick={(s) => aiInputApi?.setContent(typeof s === 'string' ? s : s.content)}
                references={aiInputReferences}
                onReferenceDelete={(r) => { aiInputReferences.value = aiInputReferences.value.filter((x) => x.id !== r.id); }}
                showTemplateButton={true}
                renderTemplate={(skill, onTemplateClick) => (
                    <div style={{ padding: '8px' }}>
                        <div style={{ marginBottom: '4px', fontSize: '12px', color: 'var(--lotus-color-text-2)' }}>{skill.label} 模版</div>
                        <div
                            style={{ padding: '4px 8px', cursor: 'pointer', fontSize: '13px' }}
                            onClick={() => onTemplateClick('帮我把这段翻译成英文：')}
                        >翻译模版</div>
                    </div>
                )}
                mcpOptions={[{ value: 'search', label: 'Web Search', active: true }, { value: 'calc', label: 'Calculator', active: false }]}
                onMcpConfigureClick={() => console.log('mcp configure clicked')}
                uploadProps={{ action: '/api/upload' }}
                generating={aiInputGenerating}
                onStopGenerate={() => { aiInputGenerating.value = false; }}
                onMessageSend={(message: AiInputMessageContent) => {
                    aiInputSentLog.value = JSON.stringify(message);
                    aiInputGenerating.value = true;
                }}
                getAiChatInputApi={(api: AiChatInputApi) => { aiInputApi = api; }}
            />
            <div class="demo-ai-input-sent-log" style={{ marginTop: '8px', fontSize: '12px', color: 'var(--lotus-color-text-2)', wordBreak: 'break-all' }}>{aiInputSentLog.value}</div>
        </div>

        <Divider>Chart：图表（柱状/折线/面积/饼图/漏斗/雷达）</Divider>

        <div class="demo-chart-grid" style={{ display: 'grid', gridTemplateColumns: 'repeat(3, minmax(0, 1fr))', gap: '16px' }}>
            <div class="demo-chart-bar" style={{ width: '100%', height: '260px', border: '1px solid var(--lotus-color-border)' }}>
                <Chart
                    type="bar"
                    data={[{ id: 'bar', values: chartCategoryData }]}
                    spec={{ xField: 'category', yField: 'value' }}
                    width="100%"
                    height="100%"
                    aria-label="Chart 柱状图示例"
                />
            </div>
            <div class="demo-chart-line" style={{ width: '100%', height: '260px', border: '1px solid var(--lotus-color-border)' }}>
                <Chart
                    type="line"
                    data={[{ id: 'line', values: chartCategoryData }]}
                    spec={{ xField: 'category', yField: 'value' }}
                    width="100%"
                    height="100%"
                    aria-label="Chart 折线图示例"
                />
            </div>
            <div class="demo-chart-area" style={{ width: '100%', height: '260px', border: '1px solid var(--lotus-color-border)' }}>
                <Chart
                    type="area"
                    data={[{ id: 'area', values: chartCategoryData }]}
                    spec={{ xField: 'category', yField: 'value' }}
                    width="100%"
                    height="100%"
                    aria-label="Chart 面积图示例"
                />
            </div>
            <div class="demo-chart-pie" style={{ width: '100%', height: '260px', border: '1px solid var(--lotus-color-border)' }}>
                <Chart
                    type="pie"
                    data={[{ id: 'pie', values: chartCategoryData }]}
                    spec={{ categoryField: 'category', valueField: 'value' }}
                    width="100%"
                    height="100%"
                    aria-label="Chart 饼图示例"
                />
            </div>
            <div class="demo-chart-funnel" style={{ width: '100%', height: '260px', border: '1px solid var(--lotus-color-border)' }}>
                <Chart
                    type="funnel"
                    data={[{ id: 'funnel', values: chartFunnelData }]}
                    spec={{ categoryField: 'category', valueField: 'value' }}
                    width="100%"
                    height="100%"
                    aria-label="Chart 漏斗图示例"
                />
            </div>
            <div class="demo-chart-radar" style={{ width: '100%', height: '260px', border: '1px solid var(--lotus-color-border)' }}>
                <Chart
                    type="radar"
                    data={[{ id: 'radar', values: chartRadarData }]}
                    spec={{ categoryField: 'category', valueField: 'value', seriesField: 'series' }}
                    width="100%"
                    height="100%"
                    aria-label="Chart 雷达图示例"
                />
            </div>
        </div>

        <Divider>Chart：点击/悬浮数据点触发事件回调</Divider>

        <div class="demo-chart-event" style={{ width: '100%', height: '260px', border: '1px solid var(--lotus-color-border)' }}>
            <Chart
                type="bar"
                data={[{ id: 'bar', values: chartCategoryData }]}
                spec={{ xField: 'category', yField: 'value' }}
                width="100%"
                height="100%"
                aria-label="Chart 事件回调示例"
                onClick={({ datum }) => { chartEventLog.value = `点击：${JSON.stringify(datum)}`; }}
                onHover={({ datum }) => { chartEventLog.value = `悬浮：${JSON.stringify(datum)}`; }}
            />
        </div>
        <TypographyText type="secondary" aria-label="Chart 事件日志">{chartEventLog.value}</TypographyText>

        <Divider>Chart：导出图片按钮</Divider>

        <div class="demo-chart-export" style={{ width: '100%', height: '260px', border: '1px solid var(--lotus-color-border)' }}>
            <Chart
                type="line"
                data={[{ id: 'line', values: chartCategoryData }]}
                spec={{ xField: 'category', yField: 'value' }}
                width="100%"
                height="100%"
                aria-label="Chart 导出图片示例"
                showExportButton
                exportFileName="lotus-chart-demo"
                onExport={() => { chartExportLog.value = '已触发导出'; }}
            />
        </div>
        <TypographyText type="secondary" aria-label="Chart 导出日志">{chartExportLog.value}</TypographyText>

        <Divider>Chart：loading / 空数据态</Divider>

        <Space>
            <div class="demo-chart-loading" style={{ width: '260px', height: '200px', border: '1px solid var(--lotus-color-border)' }}>
                <Chart
                    type="bar"
                    data={[{ id: 'bar', values: chartCategoryData }]}
                    spec={{ xField: 'category', yField: 'value' }}
                    width="100%"
                    height="100%"
                    aria-label="Chart 加载中示例"
                    loading={chartLoading}
                />
            </div>
            <div class="demo-chart-empty-demo" style={{ width: '260px', height: '200px', border: '1px solid var(--lotus-color-border)' }}>
                <Chart
                    type="bar"
                    data={[{ id: 'bar', values: [] }]}
                    spec={{ xField: 'category', yField: 'value' }}
                    width="100%"
                    height="100%"
                    aria-label="Chart 空数据示例"
                />
            </div>
            <Button onClick={() => { chartLoading.value = !chartLoading.value; }}>切换 Chart 加载态</Button>
        </Space>

        <Divider>Semi 2.105：公共子组件独立使用</Divider>
        <ConfigureComponentsDemo />
        <ReasoningComponentDemo />
        <CodeItemComponentDemo />
        <Divider>Semi 2.105：组合组件</Divider>
        <InputGroupDemo />
        <SplitButtonGroupDemo />
        <FloatButtonGroupDemo />
        <Divider>Semi 2.105：Feedback 用户反馈</Divider>
        <FeedbackBasicDemo />
        <FeedbackTextDemo />
        <FeedbackRadioDemo />
        <FeedbackCheckboxDemo />
        <FeedbackCustomDemo />
        <FeedbackModalDemo />
        <FeedbackThanksDemo />
        <Divider>AI 任务步骤与引用摘要</Divider>
        <FormBoundFieldsDemo />
        <FormComplexFieldsDemo />
        <FormHelpersDemo />
        <ContainerUserGuideDemo />
        <UserGuideLifecycleDemo />
        <OverPositionDemo />
        <FloatingFollowDemo />
        <UploadFileCardDemo />
        <TabsTabButtonDemo />
        <AiStepDemo />
        <AiAnnotationDemo />
        <AiReasoningAnnotationDemo />
        <ImperativeModalDemo />
        <StepItemInteractionDemo />
        <BreadcrumbItemConfigDemo />
        <AutoCompleteOptionConfigDemo />
        <TreeIconsDemo />
        <TreeSelectionEventsDemo />
        <TreeFullLabelExpandDemo />
        <TreeFullLabelDragDemo />
        <TreeFullLabelIconDemo />
        <TreeDoubleClickDemo />
        <TreeFullLabelSearchDemo />
        <TreeFullLabelCheckDemo />
        <TreeSelectFullLabelCheckDemo />
        <TreeSelectFullLabelExpandDemo />
        <TreeSelectFullLabelStableDemo />
        <TreeSelectDoubleClickDemo />
        <TreeSelectFullLabelIconDemo />
        <TreeSelectFullLabelSearchDemo />
        <TreeSelectTriggerSearchDemo />
        <TreeSelectLabelSearchDemo />
        <TreeSelectFilterFieldDemo />
        @if (typeof window !== 'undefined' && new URLSearchParams(window.location.search).has('ai-plan')) {
            <AiPlanDemo />
        }
    </div>
    <BackTop visibilityHeight={200} aria-label="回到顶部（playground 演示）" onClick={() => console.log('back-top clicked')} />
    </>
}

const verticalNavItems: NavItemInput[] = [
    { itemKey: 'home', text: '首页', icon: <span>🏠</span> },
    {
        itemKey: 'components',
        text: '组件',
        icon: <span>🧩</span>,
        items: [
            { itemKey: 'basic', text: '基础组件' },
            {
                itemKey: 'nested',
                text: '嵌套子导航',
                items: [
                    { itemKey: 'nested-a', text: '子项 A' },
                    { itemKey: 'nested-b', text: '子项 B' },
                ],
            },
        ],
    },
    { itemKey: 'disabled-item', text: '禁用项', disabled: true },
    { itemKey: 'about', text: '关于', link: 'https://example.com' },
];
