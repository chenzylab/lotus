# Semi 2.105 组件覆盖补齐

## 目标

以本地 Semi Design 2.105.0、提交 `a7833812f`（2026-11-16）为对照，纠正组件清单误判，区分真正缺少的实现、内部组件未公开和数据式 API 差异。历史 Phase 完成记录不代表最新公开 API 已完整覆盖。进度只维护在 `specs/component-inventory.md` 的本次补齐小节。

## 范围

第一批交付新增 Pin 图标与已有内部子组件的公共入口，同时修正影响这些入口使用的属性透传和按钮模式。沿用根入口具名导出，不新增静态成员命名空间或开放内部文件通配路径。

后续独立实现 Feedback、FloatButtonGroup、SplitButtonGroup、InputGroup、AI 对话步骤及聚合引用组件；每项实现前按 Semi 源码补齐自身完整 Props/事件契约、文档和测试。Feedback 是反馈采集组件，不是 Result 结果页。FileCard、TabButton 需先整理公开协议与生命周期，不能机械 export。UserGuide 的滚动跟随、挂载容器等按当前上游实现重新核对。

## 依赖 Skill

`semi-porting`、`component-authoring`、`testing`、`a11y-audit`。新增状态机、token 或用户文案时分别应用 `foundation-authoring`、`theme-tokens`、`i18n-locale`。

## 第一批公共 API 契约

所有组件从 `@lotus/ripple` 根入口导入；所有相关 Props 类型同时公开。受控数据和状态沿用 `MaybeTracked<T>`，调用子组件时保留 Tracked 容器。

| 公共入口 | Props / 行为 |
|---|---|
| `IconPin`、`IconPinOff`、`IconPinStroked`、`IconPinOffStroked`（`@lotus/icons`） | 沿用图标生成器的 `class` / `style`，24×24 viewBox、currentColor、aria-hidden。SVG 图形按上游文件原样同步，不按名称推测或交换图形；保留 MIT 来源声明。 |
| `AiChatReasoningBlock` / `AiChatReasoningBlockProps` | `item: MaybeTracked<AiReasoningContentItem>`；`messageStatus?: MaybeTracked<AiMessageStatus>`。不依赖对话容器；已传状态且非 completed 时初始展开；未传状态初始收起，后续用户控制折叠，状态更新刷新标题和内容。 |
| `AiChatInputConfigureSelect` / `AiChatInputConfigureSelectProps` | `optionList?`、`value?` 支持 MaybeTracked；`onChange?`、`placeholder?`、`aria-label?`、`class?`、`style?`。固定 small 尺寸；不依赖输入框私有配置状态。 |
| `AiChatInputConfigureButton` / `AiChatInputConfigureButtonProps` | 沿用 ButtonProps；缺省 `theme=outline`、`size=small`，透传 disabled/loading/htmlType/ARIA/data 属性和点击事件。移除未实现的 field 语义，配置状态由调用方显式管理。 |
| `AiChatInputConfigureRadioButton` / `AiChatInputConfigureRadioButtonProps` | `options?`、`value?` 支持 MaybeTracked；`onChange?`、`aria-label?`、`class?`、`style?`；必须使用 RadioGroup 的 button 模式。 |
| `AiChatInputConfigureMcp` / `AiChatInputConfigureMcpProps` | `options: MaybeTracked<AiChatInputMcpOption[]>`；`showConfigure?: MaybeTracked<boolean>`（默认 true）；`onConfigureButtonClick?`、`class?`、`style?`。列表和计数跟随 options 更新，配置按钮只发送回调。 |
| `SidebarCodeItemView` / `SidebarCodeItemViewProps` | `item: MaybeTracked<SidebarCodeItem>`；`jsonViewerProps?: Partial<JsonViewerProps>`。按 isJson 选择 JsonViewer 或 CodeHighlight，item 内配置优先。 |

数据类型同步公开：`AiReasoningContentItem`、`AiChatInputMcpOption`。Select 的取值类型直接从已公开的 `SelectProps` 表达，避免要求使用者导入 Foundation 私有路径。

## 第二批：组合组件契约

以 `semi-ui/input/inputGroup.tsx`、`button/splitButtonGroup.tsx`、`floatButton/floatButtonGroup.tsx` 的真实消费为基准，三个组件从根入口具名导出，Props 与数据类型同步公开。纯布局及 DOM 绑定不新增 Foundation。

| 组件 | 公开契约与行为 |
|---|---|
| `InputGroup` | children、class、style、size（small/default/large，默认 default）、disabled、label、labelPosition（left/top）、onFocus、onBlur；追加 aria-label。size/disabled 使用 MaybeTracked；通过 Context 向 Input、InputNumber、DatePicker、TimePicker、AutoComplete、Select、Cascader、TreeSelect、TagInput 下发，子项显式 disabled（含 false）及焦点回调优先。组尺寸统一覆盖子项；共享边界和内部圆角按组处理。label 支持 align、class、children、disabled、id、required、text、name、width、style、extra、optional，optional 消费 Form.optional 语言 token。 |
| `SplitButtonGroup` | children、class、style、aria-label；纯视觉分组，不增加上游没有的 size/disabled 透传。支持 Dropdown 等中间包装及按钮动态增删；首尾按钮保留逻辑方向圆角。 |
| `FloatButtonGroup` | items、disabled、class、style、onClick；追加 aria-label。items/disabled 使用 MaybeTracked。每项支持 value、icon、content、badge、href、target、disabled、class、style、onClick、aria-label；使用原生 button 保证键盘可达。组禁用阻止所有项目动作，单项禁用不触发组回调；回调传 value 与 MouseEvent。没有展开/收起状态，不暴露未消费的 group shape/type/size 或 children。 |

第二批验收：文档及运行示例覆盖全部组特性，页面静态注册齐全；Playwright 验证继承/显式覆盖、动态配置、焦点、键盘、布局、事件及禁用；相关既有组件回归、axe（沿用已记录的对比度例外）、locale/icons/ripple/docs/playground 五处类型检查与两个生产构建通过。使用既有全局 Token，不新增重复语义色。

第二批实现说明：

- InputGroup 使用独立 `.lotus-input-group-container`，避开 Input 内部前后置标签的同名类；原生 fieldset/legend 为组提供可访问名称，label.name 关联组内输入框 id，不复用上游的固定 id。原生 fieldset 不设置 disabled 属性，以保留子项显式 disabled=false 的覆盖能力；Input/InputNumber 及步进按钮显式输出 aria-disabled，避免被组级状态错误覆盖。
- size 使用 Tracked 容器从组贯通到复合控件的内部 Input；TagInput 内部 Tag 的尺寸也保持响应式。DatePicker 保留带 rangeType 的原有 onFocus 签名。
- 组内六类浮层触发包装铺满控件宽度，修正 Popover 的 inline-block 收缩造成的组合缝隙；首尾圆角使用逻辑方向属性。
- FloatButtonGroup 的单项回调先于组回调，尊重 stopPropagation；链接先跳转再回调。列表以数据项对象为 key，允许多个未设置 value 的项，未设置时组回调收到 undefined。
- 三个默认视觉基线均已实际查看；RTL 圆角、动态继承、可选提示切换、label 聚焦、Dropdown 包装与按钮键盘操作已由真实文档示例的 Playwright 用例验证。

## 第三批：Feedback 反馈采集契约

依据 `semi-ui/feedback/index.tsx`、`semi-foundation/feedback/foundation.ts` 逐项核对：

- 自身 API：mode（默认 popup）、type（emoji/text/radio/checkbox/custom，默认 emoji）、onValueChange、textAreaProps、radioGroupProps、checkboxGroupProps、renderContent；无顶层 value/defaultValue/disabled/loading。公开 FeedbackValue 与 FeedbackEmojiResult，选择值遵循 lotus 的 string/number 及其数组。
- popup 复用 SideSheet：默认 bottom、mask=false、disableScroll=false、canVerticalSetWidth=true、height=auto；modal 复用 Modal。按 mode 区分继承 lotus 容器的实际 Props，不暴露其尚未实现的 React 专属属性。支持 class/style、visible、title、children、footer、按钮覆盖和关闭生命周期。
- onValueChange 接收值；子控件 onChange 先执行。onOk/onCancel 接收事件，无关闭函数；取消包含 KeyboardEvent。visible 始终由外部控制，提交成功不自动关闭。同步成功与 Promise fulfilled 清空非受控值，不额外通知 null；rejected 保留输入并允许重试。等待中阻止默认重复提交/取消，卸载后不写入宿主状态。
- 每次选择 emoji 重建 `{ emoji }`，清除旧原因；仅 😞 展示可选 TextArea。custom 内容由调用方管理并通过 okButtonProps.disabled 控制提交。renderContent 适用于所有类型。
- 修正上游已核实的预填和显示不同步：读取子控件 defaultValue 初始化，并持续读取 value 容器；非受控提交成功清空控件显示，受控值仍由调用方更新。数字 0 是有效选择。外部单纯修改 visible 不重置值。
- okButtonProps/cancelButtonProps 后展开，可覆盖 disabled/loading/onClick；自定义 onClick 绕过默认回调及清空链。footer=null/false 隐藏默认操作区。popup 关闭后先 afterVisibleChange(false)，再 afterClose。
- 默认内容、按钮和表情可访问名称均消费 Feedback locale；表情使用原生 button 与 aria-pressed。使用既有 Token，不新增第三方运行时依赖。
- 文档保留上游七类示例及标题顺序；“反馈完成提示”由业务状态、renderContent 与定时关闭演示，不照抄上游文档错误的自动关闭承诺。

第三批验收记录（2026-11-17）：

- 同一次相关 Playwright 回归 75/75 通过（2.8 分钟，2 workers），包含 Feedback、Radio、Checkbox、TextArea、Modal、SideSheet 与全页 axe。随后修正动态 JSX 的样式作用域并重新查看两份首次基线；最终源码 Feedback 专项 9/9 通过（20.3 秒，不更新快照）。本批未重跑全量 E2E。
- Foundation 全量 133 文件、1909/1909 通过；Feedback 自身 9 项状态测试，语句覆盖率 96.96%、分支 90.9%、函数与行覆盖 100%。locale 单测 4/4；foundation/locale/ripple/docs/playground 五处类型检查通过，两个消费方生产构建通过，相关源码 ESLint 与 git diff --check 通过。
- 七类文档示例、导航、路由、静态注册及 playground 入口齐全。生产页水合后实测 8 个入口无缺失示例；表情键盘与原因输入、32px 字号、语言即时切换、感谢替换与隐藏页脚、定时关闭均正常。刚导航后一次点击发生在水合完成前，未触发；完成水合后实际交互正常。
- 两份基线最初暴露浏览器默认按钮样式：track 中 JSX 没有获得 scoped 类名，样式选择器却要求该类名。已用组件前缀限定的 global 选择器修正，实测 32px 字号、flex 与 24px 间距，并在 E2E 中断言样式命中。
- 新场景暴露 Radio/Checkbox 默认标签 id 重复，导致反馈选项名称引用已有标签；改用页面共享的唯一 id 分配。Checkbox 原生 Space 激活与 label preventDefault 组合会回滚勾选显示，现由 keydown 明确处理；CheckboxGroup 改为 group，移除 label 上无效 listitem，axe 实测通过，同步更新 Checkbox 文档。
- Modal/SideSheet 标题与页脚插槽读取 Tracked 容器，TextArea placeholder/aria-label 支持 MaybeTracked，保证感谢内容与语言更新贯通。custom 分支使用真实容器承接 children，避开模板裸插值静默不输出。
- 200% 使用页面 CSS zoom 实测，840×680 的差评面板在 1512×839 视口内可编辑并按 Esc 关闭；不是原生浏览器缩放验收。文档固定侧栏的页面级布局限制仍保留。axe 沿用 color-contrast 例外，不代表对比度验收完成。
- 构建仍报告 lottie-web 5.13.0 eval 与 playground 大 chunk，未提高预算或屏蔽告警；本次 docs 服务端另有 PLUGIN_TIMINGS 诊断：5.0 秒中 92% 位于插件 hooks，Ripple transform 1468 次、3.0 秒，占 60%；这是实测构建耗时提示，构建 exit 0，未屏蔽。

## 第四批：AI Step 与 Annotation 契约

源码基准为 `aiChatDialogue/widgets/contentItem/dialogueStep.tsx`、`annotation.tsx`、`widgets/dialogueContent.tsx` 与 Foundation 数据定义；不将导航 Steps、单条引用链接或 references 能力计为等价覆盖。

- `AiChatStep` 唯一 Props 为 `steps: MaybeTracked<AiChatStepItem[]>`，必传。Step 含可选 type/status/summary/actions；Action 含可选 status/summary/description/icon。初始与数组引用改变后全部展开，各步骤独立切换，Enter/Space 等价点击。仅 completed 显示完成，其余显示进行中；type 与 Action.status 不参与展示。没有 current、展开回调或 action 点击。使用原生 button、aria-expanded/controls、可见 locale 状态与 reduced-motion 支持。
- `AiChatAnnotation`：annotation/maxCount 必传且无默认值；description 可选，假值回退到数组总长与 annotationText；onClick(event, items) 回传完整数组。仅带 logo 的项生成头像，超限 +N，业务负责预览/跳转。数据、上限和摘要支持 MaybeTracked。原生按钮的键盘激活仍提供 MouseEvent，修正上游键盘路径丢事件的不一致。
- 对话文本块保留 annotations，在正文前过滤 file_citation/container_file_citation 后聚合，内部 maxCount 固定 15。onAnnotationClick 明确接收 AiAnnotation[]，旧单条 annotation 内容块也统一包装数组；1.0 前同步调整契约，无单项兼容分支。
- 非流式 responseToMessage 保留完整 annotations；先用回归测试实证丢失，再修正。流式原已有 annotation.added 归约，不重复建设。
- `renderDialogueContentItem` 按 type 注册，并支持工具 name 嵌套映射；新增自定义内容块类型。遵循 Ripple 模型，渲染器接收 item/message 容器，文档明确与 React 值参数的差异。推理块 customRenderer 接收 item/messageStatus 容器，用于组合聚合资料与 Markdown。
- 根入口具名公开两个组件、Props、Step/Action/Annotation/文本/自定义数据和 renderer 类型。展开集合与展示留在 Adapter，不新增独立 Foundation 类；既有 Foundation 承载数据协议和转换测试。复用现有 Collapsible、Avatar 与 Token，locale 同步中英文。

第四批验收记录（2026-11-17）：

- 最终同一次关联 Playwright 58/58 通过（2.7 分钟、2 workers、不更新快照），覆盖新增组件、AI 对话/输入、Sidebar、Avatar、Collapse/Collapsible 与全页 axe；Sidebar 两类关闭场景各重复 5 次，共 10/10 通过。未重跑全量 E2E。
- Foundation 全量 133 文件、1911/1911 通过，locale 4/4；foundation/locale/ripple/docs/playground 五处类型检查与相关源码 ESLint 零告警通过，git diff --check 通过。
- 最终消费方生产构建均通过：docs client 10.36s/server 5.23s，playground 7.92s；Foundation 与 locale 源码已重建 dist。
- 新增四类真实文档示例及静态注册，playground 保留用户既有内容并接入独立示例；计划集成通过 `?ai-plan` 展示，避免干扰既有单对话用例。两份默认视觉基线已实际查看；最终回归验证基线未更新。暗色引用专用 axe 启用 color-contrast 后通过。
- ego-browser 已验证生产水合后的四类新示例、键盘操作、完整资料回调、同一消息的计划/正文/数量更新、减少动画偏好与缩放；最终源码另跑专项 6/6（21.5s、不更新快照），其中对话集成用例针对最终 docs 生产预览，其余五项复用真实 playground 示例。

第四批实测修正与限制：

- 非流式资料丢失先由 Foundation 测试复现；保留字段后回归通过，另覆盖流式 annotation.added 与完整完成响应。
- 格式化会改变 JSX 中混合插值的边界空格，导致示例输出与首次快照差异；改为完整模板字符串。Annotation 首次基线只截组件本体，不把业务计数文案纳入视觉契约；样式变化须单独核对。
- 生产页存在 SSR 节点已可点击但水合尚未完成的窗口，已观测一次点击不触发回调；验收用例明确等待页面请求稳定后操作，不以重试或增大超时处理。
- ego-browser 实测浅色文字对比度 4.68:1～16.54:1；暗色状态/描述为 6.20:1，但 +N 使用 text-1 时只有 4.23:1。改用 text-0，并增加启用 color-contrast 规则的暗色引用专用 axe 用例；全页既有对比度例外仍保留。
- 关联回归曾出现 Sidebar 退场后残留 DOM；进一步新增“外部 CSS 禁用过渡”的用例，稳定复现其只依赖 transform transitionend 的收尾缺陷。现使用容器实际 getAnimations().finished 补足无过渡/取消过渡场景，并在重开与卸载时取消收尾、避免重复回调；不通过扩大测试超时处理。首次偶发失败的唯一触发条件未完全证明，不能直接归为新增 AI 组件导致。
- ego-browser 实测 prefers-reduced-motion 后加载图标 animationName=none；200% 使用页面 CSS zoom，1352px 步骤区在 1512px 视口内可操作，键盘折叠与资料预览均正常。浏览器原生缩放快捷键未改变视口，不能声称完成原生 200% 缩放验收。
- 构建仍含 lottie-web 5.13.0 direct eval、playground 大 chunk 及插件耗时提示；本轮并行检查期间实测 playground 30.85s、docs client 29.26s/server 12.44s，不能与独占资源时的历史耗时直接比较，未屏蔽提示或抬高预算。

## 第五批：UploadFileCard 与 TabsTabButton 契约

上游入口核对为 `Upload.FileCard`（upload/fileCard.tsx、interface.ts）及 `Tabs.TabItem`（tabs/TabItem.tsx），此前清单的 TabButton 是 lotus 内部名称。根入口具名导出 `UploadFileCard`、`TabsTabButton` 及各自 Props，不增加静态成员。

- UploadFileCard 沿用 lotus 文件模型：`item: MaybeTracked<FileItem>`（必传，包含 uid/name/size/percent/status、可选 fileInstance/url/validateMessage），代替上游扁平文件字段；index 默认 0，listType 默认 list，showTooltip 默认 true，其余 showRetry/showReplace/showPicInfo/disabled 默认 false，hotSpotLocation 默认 end。数据和状态开关支持 MaybeTracked。picWidth/picHeight、style/class、previewFile/renderThumbnail/renderPicPreviewIcon/renderPicClose/renderPicInfo/renderFileOperation/renderFileItem 沿用已有渲染协议；回调收到最新 FileItem，替换使用 onReplace、重试使用 onRetry。renderer 接收 RenderFileItemProps，关闭 renderer 接收 className/remove；不持有网络、队列或 Upload 上下文。默认外层 group，父 Upload 内设 listitem；预览使用原生 button，禁用阻止所有操作。对象 URL 随文件替换及卸载释放，优先使用显式 url，图片失败回退，源变化后重置失败态。保留 lotus 已有大小/错误信息和替换按钮显示行为，在文档明确与上游差异。
- TabsTabButton 接收 tab/icon、itemKey、selected/closable/disabled、size/type/tabPosition、onClick(itemKey,event)、handleKeyDown(event,itemKey,closable)、deleteTabItem(itemKey,event)；数据及状态支持 MaybeTracked。lotus 默认 itemKey 空字符串、line/top/large，其余 false。额外支持 class/style/id/aria-controls/ref 及 DOM 属性透传，调用方负责 tablist、面板关联及方向导航；自身支持 Enter/Space 激活、Delete 关闭，禁用阻止操作，关闭阻止激活冒泡，无 Tabs Context 依赖。样式自带；内部 Tabs 共用同一实现并传递响应式容器，保持既有键盘路由。
- 两者只抽离展示与 DOM 绑定，不新增 Foundation 状态机；复用现有 Upload/Tabs locale 和 Token。验收须覆盖独立与原父组件、动态更新、资源释放、键盘、axe 和默认视觉基线，通过后再勾清单。

第五批验收记录（2026-11-17）：

- 最终同一次关联 Playwright **63/63** 通过（2.1 分钟、2 workers、不更新快照），覆盖两个独立子组件、Upload、Tabs、IconButton、Progress、AiChatInput 附件与全页 axe。此前首次专项 4/5，失败为 Playwright 对 aria-disabled 元素的普通 click 等待，改用 force 派发来实测禁用拦截；中间关联 33/33，通过后补齐字号与动态名称，再执行最终 63 项。未重跑全量 E2E。
- docs 最终生产构建专项 **3/3** 通过：在真实 /input/upload 与 /navigation/tabs 页面验证本地 URL 替换/卸载释放、图片失败后恢复、独立样式与 axe。另由 ego-browser 实测两页水合后的 Space 预览、方向导航与焦点、DOM ref 以及 12px 元信息字号，无缺失示例。
- 复用的 Foundation 模块定向 7 文件、**91/91** 通过；本批未改 Foundation/locale 源码，不新增状态机。ripple/docs/playground 三处类型检查与相关源码 ESLint 零告警通过，git diff --check 通过。逐项核对两组件的 Token 引用（Tabs 18 个、UploadFileCard 14 个），均在生成 CSS 中存在。
- 两个消费方生产构建通过：docs client 13.29s/server 16.66s，playground 15.36s，运行期间与浏览器检查共享资源，不作为性能基准。保留已定位的 lottie-web 5.13.0 direct eval、playground >500kB chunk 和 docs PLUGIN_TIMINGS（91% / 15.1s）提示，没有屏蔽或抬预算。
- 两份首次视觉基线均已实际查看。Token 校验发现旧卡片使用不存在的 font-caption-size，已改为现有 font-label-size，同时修正同文件父 Upload 提示字号。卡片元信息从浏览器继承字号恢复 12px，因此更新本批首次基线；最终 63 项未更新快照。
- 操作回调与 renderer 使用最新 item；进一步发现 IconButton/Progress 的 aria-label 原为挂载快照，现支持 MaybeTracked，卡片传递名称容器，回归同时断言改名后的移除按钮与进度名称。图片使用显式 url 优先、Blob URL 复用与清理，新源重置失败态。
- 两倍页面 CSS zoom 下实测 Space 预览、方向键与焦点正常，卡片实测宽 1340px、视口 1500px；这是页面 CSS zoom，不是原生浏览器 200% 缩放验收。暗色组件样式已实际查看，playground 周围页面仍是固定白底。axe 沿用 color-contrast 例外，不能宣称完成全页对比度验收。
- 本批只开放根入口与 Props、同步两页真实示例及 playground 注册，保留用户原有内容；未提交或推送。

## 第六批：Form 字段绑定与辅助组件契约

依据上游 form/field.tsx、hoc/withField.tsx、label.tsx、section.tsx、errorMessage.tsx、group.tsx 核对，新增根入口具名 FormInput/TextArea/InputNumber/Select/Checkbox/CheckboxGroup/Radio/RadioGroup/DatePicker/TimePicker/Switch/Slider/TreeSelect/Cascader/Rating/AutoComplete/Upload/TagInput/PinCode，共 19 类包装与 Props；不增加 Form 静态成员。SelectOption/SelectOptGroup 仍用现有独立入口。

- 包装复用既有 Field 的注册、rules、convert、trigger、keepState、初始值、校验和清理链；增加统一字段/原控件属性拆分，fieldClassName/fieldStyle 控制外层，class/style 控制原控件。field 必传；value/defaultValue/checked/defaultChecked/fileList/defaultFileList 由表单管理，不作为包装初始化入口，使用 initValue 或 Form.initValues。Checkbox/Radio/Switch 接管 checked，Upload 接管 fileList，其余接管 value。lotus 原控件回调首参已是值，不照抄上游 React target 路径。业务 onChange/onBlur 保留原实参，先执行用户回调，成功后更新 Field。默认触发仍沿用 lotus blur，不悄悄改为上游 change；空字符串保留，不引入上游空串转 undefined、附加 values 参数与回调回滚协议。异步校验去重/远程校验、React HOC/hooks 不在本批。
- FormLabel：text/children/extra、name/id、align/width/class/style、required/optional/disabled；状态支持 MaybeTracked，optional 走现有 Form.optional locale。FormSection：text/children/class/style；不修改字段路径。FormErrorMessage：error/helpText、validateStatus/showValidateIcon/isInInputGroup、errorMessageId/helpTextId/class/style；error 优先，数组过滤假值并以逗号连接，布尔值不产生文字，空字符串 error + error 状态抑制 helpText。两者均无内容时不渲染。
- FormInputGroup：复用现有 InputGroup 的尺寸/禁用/焦点与相邻边框，继承 Form labelPosition/disabled，支持 label、extraText/位置，集中显示子字段错误。通过 Context 收集实际挂载字段，不用 React 子节点反射；任意层级字段可参与，也保留普通子内容，与上游只筛直接 field 子节点不同。组内字段隐藏各自标签和错误，控件通过 ARIA 引用集中错误。独立组不注册值。
- 新包装使用唯一控件 id、持续传递 Tracked value/disabled/ARIA 容器；底层原控件不支持的 ARIA 由字段容器承接并明确边界。复用既有 Foundation；有新增纯状态机逻辑时先写 Foundation 单测。完整真实文档、公共类型、交互/axe/视觉及消费方构建通过后再勾清单。
- 未初始化值按原控件语义映射：文本为空串、布尔为 false、数组为空数组、日期/时间为 null、Rating 为 0；Slider 使用 min（默认 0），range 使用 [min, min]，避免受控 undefined 造成缺失 aria-valuenow。Field.initValue 仅在路径无值时消费，已有 Form.initValues 优先；已同步修正文档和类型注释中的相反说法。
- 真实交互修复两个底层缺陷：DatePicker 未编辑输入失焦不再重复提交旧日期，避免受控回流在 mousedown/click 之间重建日期格而吞点击；TreeSelect 的单选、多选和移除标签使用 Foundation 本次计算出的新值通知，避免受控模式回调读取内部旧状态。TextArea/Switch/Select/Cascader/DatePicker/Rating/AutoComplete 的错误与描述 ARIA 支持 MaybeTracked，原生属性 resolveProp、跨组件保留容器，避免输出 [object Object]。

## 第六批验收记录（2026-11-17）

- 最终同一次 Playwright 定向回归 188/188 通过（9.1 分钟、3 workers、未更新快照），覆盖新套件及旧 Form/ArrayField、DatePicker、TreeSelect、TextArea、Switch、Select、Cascader、Rating、AutoComplete。随后以最终 docs client/server 产物运行生产文档交互 4/4 通过（7.1 秒），包含日期/时间参数交换、树单选/多选/移除标签、文件列表、表单禁用/reset/keepState/卸载、原控件写回和组错误清理。
- Form Foundation 既有纯状态机测试 42/42 通过（250ms）；本批未更改 Foundation 源码或依赖。ripple/docs/playground 三处类型检查通过，docs 客户端/服务端与 playground 生产构建通过；本批源码和示例 ESLint 零告警，git diff --check 通过。E2E 路径由 eslint.config.js 的 e2e/** 明确忽略，首次调用产生的 ignored warning 已核实；未将它计作测试文件通过 ESLint。
- 三组文档示例均静态注册，并同步 Markdown key、playground 挂载与完整 API 表。默认外观首次基线已实际查看；最终回归未更新基线。基线包含对象标签的 class/style/align/width/optional 展示，测试断言宽度 160px、字重 600 与 end 对齐；FormLabel 可选提示中英切换已在真实浏览器与 Playwright 验证。
- 首轮交互/axe 暴露空值 Slider 缺少 aria-valuenow、ARIA 容器被输出为 [object Object]；日期专项暴露失焦重复提交吞点击，树专项暴露受控通知旧值，均按真实源码修复。两个测试定位问题分别为 Upload 同时存在选择/替换文件 input，及旧 Form “重置”按钮的模糊匹配与新示例冲突；已精确定位。临时字段卸载后 onValueChange 展示快照不自动刷新，测试改为通过公开 API 读取实际状态，确认值已清除，keepState 字段保留。未扩大超时、增加重试或调整截图容差。
- ego-browser 在最终生产文档验证日期点击后 Date:5、原回调 string:5、键盘 ArrowRight 将 Slider 从 35 改为 36，响应式 ARIA 的 [object Object] 属性计数为 0。查看暗色主题、两倍 CSS zoom 下组合字段的实际截图；此处是局部 CSS zoom，不等同于原生浏览器 200% 缩放验收。暗色文档的代码展示区仍固定白底，普通原生 input 示例也保留浏览器默认样式，不在本批改造。axe 沿用既有 color-contrast 例外，不宣称完成全页对比度验收。
- 最终并发构建实测 docs client 40.62 秒、server 40.54 秒，playground 44.25 秒；共享资源下耗时不作为性能基线。告警仍定位于 lottie-web 5.13.0 的 eval、playground 整页入口大 chunk 与插件耗时提示，未屏蔽告警或提高预算。本批未重跑全量 E2E，未提交或推送；用户原有 playground 内容保留。

## 第七批：UserGuide 滚动、容器与配置契约

- 对照当前上游 userGuide/index.tsx 的 capture scroll/resize、getCardContainer、syncSpotlightOrigin 与步骤 mask 实现。打开或换步时允许 scrollIntoView；滚动和 resize 仅重新测量，不把用户滚动拉回。监听、动画帧在隐藏和卸载时清理。
- 增加 getPopupContainer，优先组件配置，其次 ConfigProvider，最后 body；popup 卡片和遮罩共用实际容器，补偿具有平移 transform 的祖先与容器滚动造成的坐标原点偏移。与上游相同，缩放/旋转容器的矩阵换算不在本批。modal 透传显式容器，沿用 Modal 的定位约定。
- popup 展示且存在步骤、未显式传入 getPopupContainer 时复用共享 body scroll-lock；隐藏和卸载释放自己的引用，和 Modal/SideSheet 嵌套时不提前解锁。全局容器配置不改变上游的锁定判断，显式容器不加 popup 锁。modal 保持 Modal 自身的滚动锁。
- UserGuideStep 增加 mask，两种模式均以 step.mask ?? mask 决定遮罩，false 必须有效。对齐全局或步骤任一 primary 即主色主题；最后一步 finishText/locale 完成优先于 nextButtonProps.children；按钮自定义 onClick 覆盖默认推进。保留 lotus 的边界钳制、键盘支持与 MaybeTracked 受控入口。
- steps/global mask 接受 MaybeTracked，步骤数组可替换、清空和恢复；空步骤释放 popup 锁。modal 的步骤类名传递容器，Modal 的 mask/class 消费 resolveProp，防止切步只留下挂载快照。自定义 onClick 也接管最后一步，业务自行关闭。
- 生产浏览器确认旧 SVG mask 仅改变绘制、不会挖空点击命中区域，透明孔被整张 fill 矩形拦截。视觉矩形改为不接收点击，另外四个透明矩形只拦截孔外；真实点击目标验证穿透。目标不存在时不显示卡片或遮罩，避免全屏阻塞；目标重试由打开/换步/steps 更新/scroll/resize 触发，不新增异步 DOM 观察器。
- 不扩展共享定位引擎的 leftTopOver/rightTopOver；仍公开现有 FloatingPosition 集合，并明确与上游的此项差异。补真实文档示例、滚动/容器/锁/步骤配置交互、视觉和可访问性验证，实际通过后再勾清单。

## 第七批验收记录（2026-11-17）

- 同一次关联回归 61/61 通过（2.9 分钟、3 workers、未更新快照），覆盖旧 UserGuide、两个新示例、Modal、SideSheet、Popover。随后生产文档交互 6/6 通过（4.5 秒）；生产专项修正测试入口后，最终新增专项再跑 7/7 通过（17.6 秒、未更新快照）。未重跑全量 E2E。
- Foundation 引导与共享滚动锁 33/33 通过；本批只为 StepData 增加 mask 类型，不新增 Foundation 状态机或纯算法，已重建 dist。ripple/docs/playground 三处类型检查、docs client/server 和 playground 构建、涉及源码与示例 ESLint 零告警通过。Token 引用并集 17 个，全部实际存在。
- 首轮几何测试误把定位引擎的边缘自动对齐当作必须居中，按实际方向修正断言；第一次完整回归 60/61，唯一失败为长页面亚像素位置导致圆角边缘 3 个像素差异，已查看实际图及差异图。视觉测试先断言真实定位，再仅在截图期间固定卡片原点，保留组件内容、尺寸和样式，未扩大截图容差；首次基线已实际查看，最终未更新快照。标题原先引用不存在的 font-heading-size-small，现消费实际存在的 font-h6-size；新示例边框消费 border-width-control。
- 生产专项首次 3/6：两个断言将 Math.round 生成的 -0 与 0 判为不同，另一个入口在水合前点击。统一零值表达和生产页面 networkidle 等待后，6/6 通过；定位允许的误差没有增加。Modal 步骤类名实际落在 dialog 内容节点，测试已按源码定位。
- ego-browser 实际查看最终生产亮色/暗色外观、API 两张表（24/11 行）及两个真实示例，未出现缺失示例；平移容器中 portal 原点为 (0,0)，标题字号 16px。先在真实浏览器确认 SVG mask 不挖空点击命中区域，再写红测试复现，修复后真实点击孔内目标成功，完成关闭后 overflow 恢复空字符串。另确认并补齐嵌套区域裁剪目标时的 nearest 滚动校正；用户 scroll/resize 仍只测量，不自动拉回。
- 两种模式均验证步骤 mask，显式容器优先于全局配置，动态 steps 替换/清空/恢复及 global mask 更新有效。共享锁验证原 body 样式恢复、隐藏/卸载释放、与 Modal 的两种关闭顺序；modal 步骤 class 也随容器更新。
- 保留边界：scale/rotate 容器无矩阵换算，祖先 overflow 仍可裁剪容器内容，leftTopOver/rightTopOver 未扩展；目标延迟挂载不新增自动观察器，更新 steps/显示状态或 scroll/resize 会重新解析。axe 沿用 color-contrast 例外，未完成全页对比度或原生浏览器 200% 缩放验收；暗色文档代码块仍白底。
- 最终构建实测 playground 29.41 秒、docs client 27.47 秒、server 5.75 秒；已核实告警仍来自 lottie-web 5.13.0 eval、playground 全组件入口大 chunk 及 PLUGIN_TIMINGS，未屏蔽告警或提高预算。Ego Lite 提示可更新，本次未升级。用户原有 playground 内容保留，未提交或推送。

## 第八批：共享浮层 Over 定位契约（2026-11-22）

- 参考上游 tooltip/foundation.ts 的四个 Over 锚点、变换原点和独立轴翻转，按 lotus 纯函数接口重新实现，不搬运交互基础代码。共享 FloatingPosition 增加 leftTopOver/rightTopOver/leftBottomOver/rightBottomOver，现有 12 种方向不改变。
- Over 的左/右角锚定目标 left-spacing/right+spacing，上/下角锚定 top-spacing/bottom+spacing，translate 在两轴分别取 0/-100%；不是普通 leftTop/rightTop 的别名。spacing 同时作用于两轴，0 有效。动画原点取相应浮层角，不被 transformFromCenter 改写。
- autoAdjustOverflow 开启时按实际浮层边界分别判断水平/垂直翻转，对侧放得下才翻；保留 Over 语义，不降级为普通侧边位置。复用 margin 的视口收缩规则；两侧均放不下、尺寸未知时保留首选方向，不新增像素级吸附和容器缩放矩阵换算。
- Tooltip/Popover/UserGuide 在 Over 下统一不渲染箭头，Tooltip 的自定义箭头也不例外，showArrow 在 Over 下不生效。上游 arrow.scss 没有 Over 样式，但 renderIcon 仍按 showArrow 渲染节点；lotus 明确消除此未定义样式状态，不宣称上游也隐藏箭头。Popover 默认 spacing 仍按 showArrow ? 10 : 4 解析，可显式传 spacing 固定覆盖间距。方向示例、公开 API 及旧的不支持说明同步更新。文档仅在现有小节扩展此次能力，不借本批改写整页章节结构。
- 先写 Foundation 红测试，再实现并重建 dist；真实 Tooltip/Popover/UserGuide 示例验证四角、翻转、margin/spacing、动画原点、键盘与视觉，并回归既有浮层及代表性输入消费方。通过后再勾清单。

## 第八批验收记录（2026-11-22）

- 共享 FloatingPosition 已覆盖 16 个值；Over 四角锚点、spacing=0/自定义值、每轴及双轴翻转、margin、未知尺寸/超大浮层、禁止翻转、动画原点均有测试。先运行新增 25 项得到 25 项失败，再实现；最终新旧定位 51/51，语句覆盖率 96%、分支 92.06%、函数 100%。Foundation build 已同步 dist。
- 最终同一次关联 Playwright 回归 81/81（1.3 分钟、3 workers、未更新快照），包含新增 16 项、旧 Tooltip/Popover/UserGuide、容器/滚动锁、Dropdown、AutoComplete；生产 SSR/水合后 15/15（6.4 秒），生产未运行 playground 的视觉基线比较。首次 Popover Over 基线已实际查看，后续关联回归使用原基线通过。未重跑全库 E2E。
- 三处 typecheck 通过；playground build 11.66 秒，docs client 11.42 秒、server 7.87 秒。最终源码 ESLint 通过。首次将 E2E 文件传 ESLint 得到 ignored 告警，核实为仓库忽略配置，E2E 未计入源码 Lint 通过声明。新增示例引用的 5 个 Token 全部存在；未新增依赖或 Token。
- 真实文档新增三组件四方向对照示例，Tooltip 原方向示例扩为 16 项；静态注册、Markdown key、playground 入口、三个 API 方向/箭头说明同步。清理 Tooltip 的旧不支持 Over/已实现 Props 列表与 Popover 的旧 margin 未实现说明。保留既有章节顺序；逐项检查标题发现 Tooltip 整页与上游仍有既有章节/demo 差距，本批不宣称整页文档全量对齐。
- ego-browser TaskSpace 3：生产实际点击 Popover leftTopOver、UserGuide rightBottomOver，聚焦 Tooltip rightTopOver；对应两轴误差均为 0，箭头未渲染，Tooltip transform-origin 为 240px 0px、aria-describedby 对应真实浮层 id。Esc 后三类浮层全部关闭，body overflow 恢复空串。亮/暗主题截图 `/tmp/lotus-over-production-light.png`、`/tmp/lotus-over-production-dark.png` 已查看，空间已正常 finish。
- 中间失败如实记录：首轮新增 E2E 9/16，Popover 定位器误匹配 playground 其他示例的离场浮层，已按内容收窄；边缘测试发现自动宽度被浏览器收缩，且新示例数字 width 未生成 CSS 单位，已用明确 240px 宽度展示双轴翻转。随后 16/16 通过。首轮关联 80/81，AutoComplete 在缩放入场动画中测到 159.228px、布局宽度 160px；保留原精度，改轮询等待稳定后最终 81/81，不扩大超时或容差。生产预览使用 ripple-preview 与 PORT 环境变量，localhost 绑定成功；最初 Vite 静态预览的 404 及 127.0.0.1 绑定不通不是页面实现失败。
- 保留边界：Over 按实际矩形独立判断两轴，并非上游保守空间预算的逐行复刻；不新增 spacing 对象、半空间吸附或容器 scale/rotate 换算。Tooltip/Popover 原有重新测量触发机制保持不变，本批不宣称新增其窗口 resize 跟随。axe 扫描覆盖新增示例触发区域，沿用 color-contrast 例外，不宣称全页/浮层全部可访问性或原生浏览器 200% 缩放验收。暗色代码块仍白底。构建仍提示 lottie-web eval、playground 大 chunk、PLUGIN_TIMINGS，未改依赖、阈值或隐藏告警。

## 第九批：Tooltip / Popover 可见期间定位跟随契约（2026-11-22）

- 参考上游 Tooltip 的 resize 与捕获 scroll 监听；两组件共享 Adapter 层的 DOM 订阅与 RAF 调度，继续复用已有 Foundation 定位算法。只在浮层可见时订阅，窗口/文档或包含触发器的滚动祖先才触发测量；浮层自身和无关区域滚动不触发。
- 同一帧合并多次相关 scroll/resize，重新读取触发器和浮层的实际几何尺寸，更新最终方向；普通方向与 Over 规则不改变。事件处理不滚动目标、不主动关闭浮层，不观察任意内容尺寸或布局突变。
- 隐藏（含 keepDOM / 离场动画）、重新打开、卸载均正确清理与重建；取消待执行 RAF，初次挂载补测也纳入同一清理机制，不持有旧浮层节点继续测量。
- 真实文档示例覆盖嵌套滚动和窗口变化。先用 Playwright 复现旧坐标，再实现并验证普通/Over 方向、窗口变化后的翻转、无关滚动过滤、帧合并与隐藏/卸载后零测量，回归 Dropdown/AutoComplete。无新增公共 Props、依赖或 Foundation 算法，不扩大为容器 scale/rotate 坐标换算。

## 第九批验收记录（2026-11-22）

- Tooltip/Popover 已共享 Adapter 层 `floating-follow.ts`：可见期间订阅 window resize/capture scroll，仅窗口/文档或包含触发器的滚动目标触发，RAF 合并同帧事件。初次挂载补测与事件补测共用调度，隐藏（含 keepDOM）、卸载时移除监听并取消待执行帧。继续读取当前连通的目标/浮层节点，不改 Foundation 算法和 16 方向协议。
- 先跑真实滚动红测试，Tooltip 在内层滚动后偏差 20px，确证旧实现未跟随；实现后专项 9/9。首次查看视觉基线发现示例根节点 width 规则被编译器标成 unused，容器被 800px 内容撑宽；将 scoped style 移到根节点的 Fragment 兄弟位置后，产物保留根类规则、示例宽 320px。补断言目标确实横移 25px/纵移 20px，修正布局基线并实际查看后，再跑专项 9/9。
- 最终同一次关联回归 90/90（1.5 分钟、3 workers、未更新快照），覆盖新跟随、Over、旧 Tooltip/Popover/UserGuide/容器、Dropdown 和 AutoComplete；生产 SSR/水合后 8/8（4.9 秒，未比较 playground 视觉基线）。测试验证窗口缩小/恢复后的翻转、内外层和页面滚动、10 次 resize 合并为 1 次测量、无关滚动不测量、排队帧在关闭/卸载时取消、keepDOM 重新显示及卸载重建。未运行全库 E2E。
- 三处类型检查、源码 ESLint、两个消费方生产构建通过；playground 4.34 秒、docs client 4.27 秒/server 6.19 秒。新增示例 4 个 Token 引用均存在。没有新增依赖、公共 Props 或 Foundation 状态机，未重复构建/运行未修改的 Foundation。构建继续提示 lottie-web eval、playground 大 chunk 和 PLUGIN_TIMINGS，未隐藏告警或放宽门禁。
- 新增四个真实示例（Tooltip/Popover × bottomLeft/leftTopOver），文档静态注册、Markdown key、playground 入口齐全；两个滚动区具备 region 名称及键盘聚焦入口。Tooltip/Popover 原有位置小节扩充跟随说明，不改章节结构；既有整页文档与上游的差距仍独立保留。
- ego-browser TaskSpace 5：生产文档四个示例宽度均为 320px，无缺失 demo；真实滚轮操作后浮层仍按目标几何对齐，随后明确设置内层 scrollLeft=25/scrollTop=20、外层 scrollTop=15，实测 Popover 两轴偏差均为 0。关闭后 keepDOM 存在且 display=none。亮/暗截图 `/tmp/lotus-follow-production-light.png`、`/tmp/lotus-follow-production-dark.png` 已实际查看；空间已 finish。
- 保留边界：不自动观察浮层内容大小、任意 CSS 布局突变、VisualViewport 或容器 scale/rotate；目标滚出滚动区时继续跟随其几何位置，不新增自动关闭策略。axe 扫描只覆盖新增示例触发区域且沿用 color-contrast 例外，未完成全页对比度或原生浏览器 200% 缩放验收；暗色代码块仍白底。第八批关于未补 resize 跟随的记录为当时状态，本批已补齐上述范围。

## 第十批：ToastFactory 多实例契约

以 `semi-ui/toast/index.tsx` 的 `createBaseToast` / `ToastFactory.create` 及 Foundation `ConfigProps` 为基准，自行实现 Ripple Adapter 闭包；不复制 React 类或 hooks。

- 根入口公开 `ToastFactory.create(config?: ToastConfig): ToastApi`、`ToastApi`、`ToastConfig`、已有 Toast 类型；默认 `Toast` 也由工厂创建。创建 API 不访问 DOM，首次展示才挂载，SSR 可安全求值模块和创建实例。
- 每个实例独立持有默认配置、按父容器划分的 roots、消息 ID 路由、配置订阅和 Foundation 队列；相同父容器中的不同实例也分别挂载。实例间可使用相同 ID，`close` / `destroyAll` 仅作用当前实例。
- `ToastConfig` 在框架无关 `ToastGlobalConfig` 的位置、theme、duration 字段上追加 Adapter 专属 `getPopupContainer: () => HTMLElement | null`，null 回退 body。单条挂载容器优先于实例默认；保留一个实例可向多个父容器投放的现有能力。改变默认容器仅影响之后的新消息，不迁移已有 root。
- 同实例 ID 唯一：重复 ID 更新原队列中的消息并重启计时，不因本次指定另一容器而复制或遗留旧条目。自动关闭、关闭按钮、API close 均清理 ID 路由；关闭回调可同步重新打开同 ID。批量 destroyAll 沿用现有 Foundation 语义：清定时器和队列，不逐条调用 onClose；实例配置保留，可再次挂载。
- 实例 config 的位置/zIndex 实时推送给该实例已挂载 roots；theme/duration 作为后续消息默认值，单次参数优先。单条位置参数仍更新所属实例的位置配置，不影响其他实例。
- 新真实示例展示默认 Toast、双实例、共享/不同容器、同 ID 更新、单独配置/销毁、计时和回调；同步文档、静态 demo 注册和 playground。测试覆盖真实 DOM 隔离、计时清理、销毁重建、键盘关闭和示例区域 axe。Foundation 算法不变，不扩展为 Context holder、动画系统或 NotificationFactory。

## 第十批验收记录（2026-11-22）

- 根入口已公开 `ToastFactory`、`ToastApi`、`ToastConfig`、`ToastGlobalConfig`、`ToastTheme` 等完整相关类型；值和类型 re-export 分开。默认 Toast 也由工厂创建，每个实例闭包独立持有配置、按父容器划分的 roots、ID→Foundation 归属和配置订阅。创建工厂不访问 DOM，docs SSR 已实际构建并水合。
- 保留一个实例的多容器投放；不同实例即使使用同一父容器及同一消息 ID，也独立渲染。重复 ID 留在原 Foundation 更新，关闭后清理归属，`onClose` 可同步在另一容器重开同 ID。destroyAll 清理所属队列、计时器、roots 和订阅，配置保留。未修改 Foundation 算法，没有新增依赖或语言包字段。
- 最终同一次关联 Playwright 29/29（1.2 分钟、3 workers、未更新快照），覆盖 Factory 专项 10 项、原 Toast 10 项和 Notification 9 项；生产文档水合后 9/9（5.5 秒，不比较 playground 视觉基线）。包含共享/不同父容器、三实例同 ID、单实例多 root、初始及后续配置、单次参数优先、自动关闭和重启计时、回调重开、null→body、键盘关闭、100 次销毁重建。真实点击期间记录业务 setTimeout/clearTimeout，确认创建后 1、销毁后 0、重建后 1、到期后 0；未以“消息不见了”替代计时器清理证据。
- Toast/Notification 原 Foundation 单测 15/15；三处类型检查、最终源码 ESLint 和两个消费方生产构建通过。playground 最终构建 4.83 秒；文档修订后另行重建并检查产物，避免 source/dist 不一致。Foundation 未改，不重复 build；本批未运行全库 E2E。继续报告 lottie-web eval、playground >500kB chunk 及 PLUGIN_TIMINGS 告警，未隐藏或抬高预算。
- 新真实示例的 Markdown、静态 import、DEMO_COMPONENTS key 和 playground 挂载齐全；playground 相对批次前备份仅新增 import 与挂载两行。新增样式全部消费既有 Token，未新增组件颜色/间距变量。默认态基线 `e2e/feedback/toast-factory.spec.ts-snapshots/toast-factory-default-darwin.png` 已实际查看。
- 中间验证失败如实保留：首轮 9/10，整页 alert 断言误计入 Banner/表单错误，已缩到 Toast roots；下一轮遇到主机/页面时钟的 pauseAt 向过去推进及冻结时钟阻塞 axe 调度，改为导航前固定时钟、扫描前恢复。计时器探针首次在 capture listener 中通过 microtask 关闭记录窗口，实际未覆盖按钮回调；改为明确包围真实点击的记录窗口，最终真实计数通过。没有放宽容差、超时或重试次数。
- ego-browser TaskSpace 7 的生产文档无缺失 demo；共享容器 2 个独立 root，更新 A 后实测 A top=160px/zIndex=2222、B top=80px、默认 Toast top=24px，焦点仍在触发按钮。暗色、CSS zoom=2 下键盘关闭 B 后仅剩默认 Toast，A 批量销毁未触发逐条回调。亮/暗截图 `/tmp/lotus-toast-factory-production-light.png`、`/tmp/lotus-toast-factory-production-dark.png` 已查看，事件列表为空，空间已 finish。
- 已核对上游差异：Semi 每个工厂只有一个 wrapper；其 config 修改默认值，本身不立即推送已挂载 wrapper；单次位置参数不写回 defaultOpts。lotus 保留多容器、实时位置广播及单次位置配置持久化的既有扩展，文档如实说明。React useToast/contextHolder、getWrapperId 等入口未提供，不将多实例隔离表述为 Context 继承；也修正原文档关于 ConfigProvider 语言实时继承的误述。
- 保留边界：本批只补工厂生命周期，不重写原有 Toast 动画、尺寸 Token 或调色板。axe 只扫描新增示例和 Toast roots，沿用 color-contrast 例外；未完成全页对比度及原生浏览器 200% 缩放验收。CSS zoom 仅验证键盘关闭，暗色代码块仍白底，light Toast 的透明背景仍沿用既有 Token。Toast 整页 H3/demo/API 与 Semi 仍有既有差距，新增小节标题使用上游“创建不同配置 Toast”，不宣称整页已全量对齐。

## 第十一批：Calendar 缺失端点的同日补全

核对 `semi-foundation/calendar/eventUtil.ts` 的 amendEvent：只缺 start 时默认从 end 回退一小时，若越到前一天则取 end 当天 00:00:00.000；只缺 end 时默认从 start 增加一小时，若越到次日则取 start 当天 23:59:59.999。lotus 使用已有同日判断与日界工具自行实现，不搬运 React/上游工具代码。

- 完整传入 start/end 的事件保留原对象及原区间，显式跨日、多日事件继续按原逻辑分组/拆分；不改事件重叠算法、时间格最小高度或全天事件规则。
- 补全不修改调用方对象或 Date；普通时段仍补实际经过的一小时，沿用 timestamp 加减，避免 DST 切换时误用本地时钟 setHours。月末、年末、闰日及日初/日末边界需覆盖。
- 真实几何验收发现 day/week/range 共用日期列被 flex stretch 到窗口高度，24 个小时格却溢出列高，使事件百分比定位与刻度脱节。补 `height: max-content` 让定位容器与全部小时格同高；不改变小时格尺寸、事件高度算法或月视图。断言列高与首尾小时格边界一致，滚动后日初/日末事件实际处于视口内。
- start/end 均缺的 lotus 既有“当前时刻起一小时”回退、本来无效的 Date/反向区间等输入策略不在本批调整；不扩大为所有 Calendar 差距已清零。
- 先新增 Foundation 红测试，再修正并 build 同步 dist；真实 range 文档示例展示缺端点与显式跨日、动态补全/恢复及滚动查看日初/日末。用 Playwright 确认事件只落在正确日期，生产 SSR 水合、默认视觉及既有 Calendar 关联用例通过。

## 第十一批验收记录（2026-11-23）

- Calendar amendEvent 对只缺一个端点的事件，先按 timestamp 加减一小时，再以已有端点的本地日期裁剪至日初/日末；完整 start/end、原对象和 Date 不变。沿用现有日界工具，没有搬运上游代码、新增依赖或改重叠算法。Foundation 已真实 build 同步 dist。
- 新增 14 条边界用例，旧实现 11 条失败，直接复现相邻日期多出事件；修正后与既有用例共 51/51。本机及 `TZ=America/New_York` 各自完整跑 51/51。构建产物另以纽约时区实测：春季 01:30→03:30、秋季 01:30 EDT→01:30 EST，elapsed 均为 3600000ms。覆盖月末、年末、闰日、午夜及最后一毫秒、对象不变、全天事件及显式跨日保留。Calendar 定向语句覆盖率 97.01%、分支 94.82%、函数 100%、行 98.29%；未覆盖的两行是本批明确保留的双端点缺失回退。
- 首次专项 3/4，真实几何断言发现日期列被 flex stretch 到窗口高度，24 个小时格溢出，百分比定位与刻度不一致；截图可见日末事件误出现在约 5:00 的窗口底部。修正日期列 `height: max-content` 后，新增列高=首尾小时格边界的断言，并要求滚动后的事件实际在 viewport 内。修正并查看首次基线后专项 4/4，没有放宽误差或删除失败断言。
- 最终同一次关联 Playwright 30/30（48.2 秒、3 workers、未更新快照），覆盖日界专项 4 项、旧 Calendar 23 项及 day/week/range 三种列高回归；生产 SSR 水合后 3/3（3.0 秒，不比较 playground 视觉基线）。三处类型检查、Foundation build、本批含 Adapter 的源码 ESLint 和两个消费方生产构建通过；playground 4.14 秒、docs client 5.15 秒/server 2.94 秒。未运行全库 E2E。
- 新增 range 真实示例、静态 import/注册 key、Markdown 和 playground 入口同步；示例允许显式补齐与恢复缺失端点、键盘查看日初/日末，并显示补全后的实际时间。playground 相对批次前备份只增加 import 和挂载两行。新 Adapter CSS 只增加内在尺寸关键字，没有新增硬编码 Token 值或语言包文案。
- 默认态视觉基线 `e2e/show/calendar-day-boundary.spec.ts-snapshots/calendar-day-boundary-default-darwin.png` 已查看。ego-browser TaskSpace 9 生产页无缺失 demo，实测列高与小时格高度均 1152px，日末事件相对 23:00 格偏移 24px、高 23.984375px；初始各列事件数 `[0,3,1]`，显式补齐后 `[1,3,2]`，恢复后清除多余副本。亮暗截图 `/tmp/lotus-calendar-boundary-production-light.png`、`/tmp/lotus-calendar-boundary-production-dark.png` 已查看；事件列表为空，空间已 finish。
- 保留边界：仍保留双端点均缺时“当前时刻起一小时”的 lotus 回退（上游忽略该事件），不调整无效 Date/反向区间、通用事件重叠算法或最小高度策略。文档保持原小节结构，既有整页与 Semi 的标题/示例/API 差距未全量处理。axe 仅扫描新示例且沿用 color-contrast 例外；未宣称全页对比度或原生 200% 缩放验收。暗色代码块白底及 lottie-web eval、playground 大 chunk、PLUGIN_TIMINGS 告警继续记录，未屏蔽或抬高门禁。

## 第十二批：Modal 命令式方法契约

- 以 Semi `modal/confirm.tsx`、`ConfirmModal.tsx`、`Modal.tsx` 真实源码为准，补齐 `Modal.info/success/warning/error/confirm/destroyAll`，公开 `ModalConfirmProps/Result/Type`；保留声明式入口。五类默认图标、error danger 确认按钮、默认取消按钮、448px small 宽度与上游源码一致，不照抄文档 520px 和“回调传关闭函数”的错误说明。
- 句柄 `update` 顶层浅合并，更新同一个渲染实例；`destroy` 请求关闭，经关闭完成通知后微任务卸载；destroyAll 只处理调用时存量命令式实例，不关闭声明式 Modal。正文消费 content，忽略配置 children，保留 0 与空值语义。属性、按钮配置、最新业务回调及容器更新走响应式配置源，不重新挂载整个弹窗。
- Foundation 独立处理同步自动关闭、异步 loading、resolve 关闭、reject 保留/重试、关闭及 dispose 幂等、迟到 Promise；回调接收事件，false 不阻止关闭。lotus 追加等待期间统一防重复操作、关闭后 update 无效、afterClose 异常仍安排卸载的保护，不照搬上游泄漏边界。visible 由内部管理，不在命令式配置中公开。
- Adapter 复用 Modal 的遮罩、焦点陷阱、共享滚动锁与样式；补齐无动画关闭通知、transitionend 自身过滤/单次通知、缺失事件的计时收尾，以及多 Modal 仅栈顶响应 Esc。独立根不继承调用位置 Context；自定义 DOM 容器不等于 Context holder。当前不实现 React useModal/contextHolder。服务端创建返回空操作句柄，不访问 DOM。
- 真实 docs/playground 示例覆盖五类、更新、异步确认/取消、拒绝/成功、销毁/重开、自定义容器和空图标/零正文；新 Foundation 先写测试。收尾要求旧 Modal/SideSheet/Feedback 关联回归、生产水合后交互、三处类型检查、Foundation 与消费方构建、源码 Lint、真实视觉及区域 axe 验证。文档只补本项已有标题“命令式调用”与方法表，既有整页标题/示例/API 差距不宣称完成。

## 第十二批验收记录（2026-11-26）

- 已补齐 Modal.info/success/warning/error/confirm/destroyAll 及三个公共类型，声明式入口和命令式入口复用 ModalDialog。update 顶层浅合并配置，保留未替换的正文节点；按钮配置及业务回调使用最新值。五类图标、error danger、默认取消按钮、事件参数、同步 false 自动关闭和 content=0 均与上游源码逐项核对；未复制 React 实现或新增运行时依赖。
- 新 Foundation 先写测试，首次因 confirm 模块尚未创建而整套加载失败（实际执行 0 条），实现后新旧用例共 24/24。新 confirm.ts 的语句、分支、函数、行覆盖率均为 100%；覆盖同步异常重试、thenable、异步成功/拒绝、防重复、幂等关闭、dispose 与迟到结果。Foundation 已 build 同步 dist。三处类型检查、源码 ESLint、playground 和 docs client/server 生产构建通过；最终构建耗时分别为 10.98 秒、11.30 秒、11.01 秒。
- 最终同一次关联 Playwright 56/56（1.2 分钟、3 workers、不更新快照），覆盖新专项 19 项、旧 Modal 15 项、SideSheet 12 项、Feedback 9 项和首页 axe。生产文档 SSR 水合后专项 18/18（8.8 秒），排除不同应用背景下的视觉比较。所有新交互用例断言无 pageerror；未运行全库 E2E。实际执行服务端编译后的五种无参创建方法、update/destroy 和 destroyAll，无 DOM 环境安全返回空操作句柄。
- 首轮专项发现 motion=false 关闭时焦点归还被自身栈顶阻挡，修正为先退栈再归还；100 次立即创建销毁暴露首次 effect 前关闭漏通知，改按初始 visible 初始化关闭状态。保留原失败断言，最终确认根、Portal 宿主及滚动锁均恢复，afterClose 单次通知、关闭后重开和仅栈顶 Esc 生效。
- 容器迁移回归曾出现输入清空。亲查 Ripple 0.6.1 Portal 源码，target 改变会销毁原子树；改为稳定 Portal 宿主并移动宿主 DOM，迁移后保留输入节点标记、值及焦点，最新 onOk/afterClose 仍生效。生产页还实测到带图标弹窗声明 448px、实际总宽 496px；Modal 自身增加 box-sizing:border-box，真实 boundingBox 宽度断言与生产实测均为 448px。
- 新命令式首次视觉基线已按上述真实盒模型修正从 496×174 更新为 448×174，并亲自查看。Feedback 旧基线曾因半透明遮罩边缘采入背后长页面产生 95 个超阈值像素；定向移除新 demo 后仍复现。仅截图期间将遮罩固定为等效不透明灰，稳定背景后更新并查看基线；前后尺寸均为 448×216，排除 8px 圆角/阴影边缘后内部逐像素相同。未修改产品遮罩或放宽视觉阈值。
- docs 示例、静态 import/注册 key、Markdown、公共导出与 playground 入口齐全。playground 相对批次前备份只增加 import 和挂载两行。ego-browser TaskSpace 62 实测最终生产页亮暗色外观及 448px 总宽，截图已查看；关闭过渡后 dialog/root 均为 0、body overflow 为空，事件列表为空，空间已 finish。
- 保留边界：尚无 useModal/contextHolder，独立根不继承调用位置 ConfigProvider/LocaleContext；默认按钮回退 zhCN，可显式配置。服务端安全空操作是 lotus 与上游直接访问 document 的差异。未完成整页 Semi 标题/示例/API 全量对齐，未全面重构原 Modal 硬编码尺寸/遮罩 Token。axe 沿用 color-contrast 及首页已知例外，不代表完整对比度验收；原生浏览器缩放快捷键实测未改变倍率，未宣称通过 200% 缩放。暗色代码块白底及 lottie-web eval、playground 大 chunk、PLUGIN_TIMINGS 构建告警保留，未屏蔽或提高门禁。

## 第十三批：Steps 单步配置与交互契约

- 对照 Semi steps 的 Step/BasicStep/FillStep/NavStep 与父 Steps 源码，沿用 lotus items 数据入口，补齐单项 class/style、role、aria-label、onClick/onKeyDown。不引入 React children 反射或仅作别名的 Steps.Step；Foundation 保持框架无关，DOM 事件类型只在 Adapter 公开项类型中定义。
- 三种类型均支持焦点与键盘激活，仅当前项 aria-current=step，禁用项退出 Tab 顺序、声明 aria-disabled，并阻止单项和组级通知。点击先调用单项 onClick，再按绝对 stepNumber 通知组级 onChange；再次点击当前项只调用单项回调，不重复通知组级。Enter 调用单项 onKeyDown 后切步，不冒充鼠标点击；Space 为 lotus 追加的键盘等价操作并阻止页面滚动，忽略嵌套交互元素冒泡的键盘激活。
- items 支持 MaybeTracked 数组替换，保留最新单项配置、回调、禁用态与现有受控/非受控状态及 initial 编号语义。basic/fill/nav 共用交互规则，nav 继续只展示 title，保留旧图标/连接线及状态计算。
- 真实文档示例覆盖三类型、初始偏移、受控/非受控、单项事件顺序、动态配置及禁用恢复；完成 Foundation 定向单测、真实键盘/鼠标交互、旧 Steps 与首页 axe 回归、三处类型检查、消费方构建、源码 Lint、首次视觉与生产 SSR 水合验证。文档只补本批契约，既有整页小节/API 差距另行保留。

## 第十三批验收记录（2026-11-27）

- 亲读 Semi Step/BasicStep/FillStep/NavStep 与 BasicSteps 的单项属性、事件及父级过滤源码，确认真实差距是单步配置和交互。lotus 在公开 StepItemInput 增加 class/style、role、aria-label、onClick/onKeyDown，通过现有 items 数据入口交付；没有照搬 React 实现、增加依赖或新建空壳 Steps.Step。DOM 事件类型仅属于 Adapter；Foundation resolveSteps 只增加保留扩展字段的泛型声明，运行时计算不变，既有 9/9 单测通过，dist 已 build 同步。
- basic/fill/nav 三种类型统一默认 button 角色、Tab/Enter 操作、当前项 aria-current 和禁用语义；Space 为 lotus 增强并阻止页面滚动。鼠标只调用 onClick，键盘只调用 onKeyDown，均在切步通知前执行；再次操作当前项不重复通知 onChange。以 initial=10 验证回调 10/11/12 和显示序号 11/12/13。受控暂停回写时不越权更新，非受控 nav 正常切换；动态 items 替换后标题、ARIA、class/style、禁用态及回调更新，原根节点标记保留。
- 最终同一次关联 Playwright 22/22（37.0 秒、3 workers、未更新快照），覆盖新专项 16 项、旧 Steps 5 项及首页 axe；随后生产 SSR 水合专项 15/15（6.6 秒，不比较不同应用背景）。新用例全部断言无 pageerror。三处类型检查最终输出均 Done 且无诊断，源码 ESLint、Foundation build、playground 和 docs client/server 构建通过；消费方耗时分别 5.61 秒、5.34 秒、8.49 秒。未运行全库 E2E。
- 初次示例的 @if 分支漏包同级节点，导致 Vite build 和交互入口失败；同时发现 tsrx-tsc 虽打印语法错误却返回 exit 0，未将其当作通过。补齐容器后重新检查完整类型输出与生产构建。随后专项 13/15 的两项失败来自测试将整步序号/描述当作纯标题；改为断言实际标题节点，保留 DOM 身份、样式、回调和焦点断言后通过。首次基线查看发现外部 BackTop 混入边缘，最终仅截图期间显式隐藏该页面悬浮按钮，干净基线已查看，没有改产品样式或放宽视觉阈值。
- docs 新增真实三类型示例、静态 import/注册 key、onChange 回调小节和 Steps.Step 对应 items 配置表，修正原文 type 默认 basic 与 initial 语义错误。playground 相对批次前备份只增加 import 和挂载两行。库内没有新增面向用户的默认文案；焦点样式复用现有 Token，没有新增 Token。ego-browser TaskSpace 23 实测生产键盘切步、最新回调及亮暗外观，截图已查看。新增焦点轮廓对其实际背景的对比度为亮色 4.996:1、暗色 6.266:1；浏览器检查无 Runtime exception/Network loading failure，空间已 finish。
- 保留边界：未提供同名声明式 Steps.Step，整页 Semi 标题/示例/API 尚未全量对齐；不扩展为所有 Steps 差距已清零。旧连接线、尺寸和状态色硬编码未全面重构，未新增 Foundation 状态机。区域 axe 与首页扫描沿用 color-contrast/文件头例外，新增焦点对比度实测不代表整页对比度验收；本批未验收原生 200% 浏览器缩放。暗色文档代码块白底及 lottie-web 5.13.0 eval、playground 全组件入口大 chunk 告警继续保留，未屏蔽或提高预算。

## 第十四批：Breadcrumb 单项配置与导航外壳契约

- 对照 Semi Breadcrumb.Item、路由模式和 itemFoundation 的真实消费，沿用 lotus routes 数据接口，补单项 class/style、separator、noLink、onClick。单项回调先于组级回调，均使用现有 NormalizedRoute/event 口径，origin 保留原输入引用；事件类型只在 Adapter 定义，Foundation 不依赖 DOM。
- renderItem 只替换文字内容，保留组件提供的图标、链接/当前页标签、点击绑定及 ARIA 外壳。当前页为 span；非当前项 href 非 null/undefined 时用原生 a（含空字符串 href）。noLink 只去链接外观、不移除已有 href 和导航语义；单项 separator 真值优先，否则回退全局分隔符，与上游逻辑一致。
- Foundation 明确区分 isActive 当前页与 isLast 物理末项：activeIndex 不再改变分隔符位置，最后一项不带分隔符。先写相关状态计算测试，再修正；覆盖折叠/展开、显式当前项和越界索引。保留旧折叠和自定义省略号行为，不扩展 popover 中隐藏项的交互能力。
- 动态 routes/activeIndex 更新时，单项内容、图标、href、样式、回调、当前页及末项分隔符均跟随实际数据。真实示例包含默认和自定义内容两种渲染、配置替换、原生链接键盘激活、单项/组级回调顺序与 origin 身份、折叠/展开。验收包含 Foundation 单测/构建、新旧交互与首页 axe、三处类型检查、生产消费方构建、源码 Lint、首次视觉及 SSR 水合后的真实交互；保留整页文档和对比度/缩放边界。

## 第十四批验收记录（2026-11-30）

- 亲读 Semi Breadcrumb 路由模式、Item 与 itemFoundation 消费源码，在现有 routes 入口补齐单项 class/style、separator、noLink、onClick。配置从归一化路由的 origin 读取，保留原输入对象身份；单项先通知、组级后通知，均维持 NormalizedRoute/event 口径。DOM 事件类型只在 Adapter 定义，公开根入口沿用原类型导出，没有增加 React children 反射、同名空壳 Item 或第三方依赖。
- renderItem 仅替换文字，保留图标、原生链接、点击及当前页外壳；当前页用 span，非当前项 href 非 null/undefined 时用 a（含空字符串）。noLink 只去链接外观，单项 separator 以真值优先。Foundation 独立计算 isActive/isLast，当前页移动、越界、折叠与展开均不改变物理末项的分隔符规则。先跑红测试 20 项中 6 项失败，再修正；最终单测 20/20，定向覆盖率语句/分支/函数/行均 100%，Foundation dist 已 build 同步。
- 最终同一次关联 Playwright 17/17（48.3 秒、3 workers），包含新专项 10 项、旧 Breadcrumb 6 项、首页 axe；随后生产 SSR 水合专项 9/9（5.2 秒，排除不同应用背景的截图项）。覆盖默认/自定义内容、动态 routes/activeIndex、空 href、noLink、图标、单项 class、最新回调与 origin 引用、原生 Enter/Space/Tab、折叠展开、Tooltip 最新文字。新专项全部断言无 pageerror。未运行全库 E2E。
- 初轮 14/15 的唯一失败为首次视觉基线缺失，生成图片已亲读；最终复跑未更新快照、未放宽阈值。生产暗色截图又发现 Tracked 对象被 Tooltip.content 原样显示为 [object Object]：核实该接口接收渲染内容后，改为在内容 span 中读取响应式 name.value，并新增更新前后悬停文字断言；最终 types、build、关联与生产测试均在该修正后重跑通过。ego-browser TaskSpace 50 实测生产键盘激活、动态配置、初始/最新 Tooltip 与亮暗外观，最终两张截图已亲读，过滤 Runtime exception/Network loading failure 结果为空，空间已 finish。
- 三处类型检查完整输出均 Done 且无诊断，源码 ESLint 零告警，playground 与 docs client/server 构建通过（分别 8.88 秒、8.58 秒、8.66 秒）。E2E 按仓库配置不属于 ESLint 范围。docs 新示例、静态 import/注册 key、Markdown 与 API 同步；playground 相对批次前备份只增加 import 和挂载两行。没有新增库内默认文案或 Token，单项示例样式复用现有 Token。
- 保留边界：未增加声明式 Breadcrumb.Item，整页 Semi 小节/示例/API 尚未全量对齐；popover 隐藏项交互和旧尺寸硬编码未扩展。区域 axe 关闭 color-contrast，首页沿用文件头例外，不代表全量对比度验收；未验收原生 200% 浏览器缩放。暗色文档代码块仍白底；构建保留 lottie-web 5.13.0 eval、playground 全组件入口大 chunk，以及 Ripple 插件耗时诊断（transform/resolveId/closeBundle），没有屏蔽或抬高预算。

## 第十五批：AutoComplete 单项样式与候选更新契约

- 对照 Semi AutoComplete 的 data→Option 真实消费链，补齐单项 class/style，绑定到选项根节点，保留内置 focused/disabled 类及 raw 原始数据引用；不增加 className 别名、同名静态 Option 或任意事件覆盖内部处理的机制。renderItem 继续只替换内容，整项 renderOptionItem 不在本批扩展。
- data 替换后复用现有匹配规则重算有效 focusIndex，尊重 defaultActiveFirstOption、renderSelectedItem 和 disabled；关闭时更新 data 不主动打开面板或改写自由文本。先增加 Foundation 测试跑红，再实现；覆盖异步空→有、缩短、重排、当前项禁用、全禁用及清空。
- Adapter 将高亮项滚入当前列表可视区，覆盖初始打开、上下键、首尾回绕和动态候选更新；滚动只发生在该实例的列表内，不移动整页，待执行帧随状态变化/卸载取消。maxHeight 必须约束实际滚动列表。
- 鼠标或 Enter 成功选择后通知 onDropdownVisibleChange(false) 一次，保留既有 onSelect/onChange 数据口径及顺序；禁用项不选择、不关闭。搜索从关闭态打开时也通知 true，保证搜索→选择的开关通知完整。
- 区域 axe 暴露的列表命名与滚动区域键盘入口一并修正：listbox 使用独立 AutoComplete.optionListLabel 本地化名称，有 aria-label 时附加该词条，没有时直接使用词条，不直接复用输入框 aria-labelledby；中英文随 ConfigProvider locale 动态更新，原节点保留。tabIndex=0，获得焦点后沿用方向键/Enter/Esc/Tab 处理，并阻止嵌套挂载时向 root 重复冒泡。combobox 输入关联语义另留边界。
- 真实文档示例与新旧交互覆盖单项样式新增/更新/移除、异步结果默认首项 Enter、动态焦点、长列表滚动与选择通知；完成单测/覆盖率、Foundation build、三处类型检查、源码 Lint、消费方生产构建、默认视觉、区域/首页 axe 及生产水合交互。整页文档、combobox 关联语义、对比度/原生缩放和其他 API 差异保持明确边界，不宣称 AutoComplete 全量对齐。

## 第十五批验收记录（2026-11-30）

- 核对上游 autoComplete Foundation 的 handleDataChange、选择通知与方向键滚动，以及 UI Option 的 className/style 消费。lotus data 单项使用 class/style，应用到真实 li；动态更新和移除保留 keyed 节点、内置 focused/disabled 状态及 raw 身份。renderItem 仍只替换内容，没有复制 React 实现或新增交互依赖。
- Foundation 先增加测试：首次 46 项中 7 项失败，其中 5 项因新方法缺失，另 2 项因 it.each 参数构造错误；修正构造并实现后 **46/46** 通过，语句/函数/行覆盖率均 **100%**，分支 **97.36%**（37/38，未覆盖为既有 handleSelect 的回填转换分支）。Foundation build 已同步 dist。
- data 更新仅在面板打开时按当前输入、自定义回填与禁用状态重算焦点；支持异步空→有、缩短、重排、禁用首项、全禁用及清空恢复。Adapter 只订阅候选变化，调用 Foundation 时 untrack，避免键盘移动被重置。选择沿用 onSelect→onChange，随后通知 visible=false；搜索从关闭态打开时先通知 true。
- maxHeight 实际约束 ul。键盘高亮、首尾回绕和重开已选末项只调整列表 scrollTop；生产实测发现入场 scale 使 rect 差值与布局像素不一致，现除以 scaleY 补偿并补重开末项可见断言。ego-browser 最终生产实测末项完整可见，scrollTop=452，异步结果 Enter 回填和开关通知顺序正确。
- 区域 axe 首次发现 listbox 无名称及滚动区域无键盘入口，已补 tabIndex/键盘处理和独立的 AutoComplete.optionListLabel。中英文语言包同步、构建，单测 **4/4**；locale 切换时原 list 节点保留。初次复用输入框同名标签导致旧测试定位歧义，改用带本地化后缀的列表名后旧交互全部恢复，未修改旧测试规避。新测试曾未限定 listbox 范围而匹配其他组件，已限定当前面板。
- 最终关联回归 **29/29**（55.6 秒，不更新快照），包含新专项 15 项、旧 AutoComplete 13 项、首页 axe 1 项；最终 docs 生产水合专项 **12/12**（8.9 秒），显式排除三项不同应用背景的视觉比较。区域 axe 仅关闭既有 color-contrast，首页沿用原有已知限制排除；所有专项用例捕获 pageerror 并断言为空。
- 默认示例与两种面板的三张基线均已亲读。默认示例因新增语言切换按钮由 504px 增至 529px，按实际内容更新后回归通过，未提高容差。ego-browser TaskSpace 54 复核最终生产交互及亮暗外观，截图已亲读，事件中未发现 Runtime exception/Network loading failure，空间已 finish。暗色代码块白底仍为文档站既有边界。
- locale/ripple/docs/playground 四处类型检查完整输出均 Done，无诊断；源码 ESLint 零告警。示例最初直接导入 docs 未声明依赖的 @lotus/locale 导致类型与构建失败，已改用 @lotus/ripple 现有导出；最终 playground build 5.12 秒、docs client 4.97 秒/server 7.32 秒均通过。构建保留 lottie-web 5.13.0 eval 与大 chunk 告警，未屏蔽；本批不调整 Lottie 或全组件入口架构。
- docs 示例、静态 import/注册 key、Markdown/API、locale 公共类型及消费产物已同步；playground 相对批次前备份仅新增 import/挂载两行，既有工作区路径没有消失，git diff --check 通过。没有新增 Token，示例单项样式使用已有 Token。
- 边界：不新增 AutoComplete.Option、整项 renderOptionItem 或任意单项事件透传；未宣称整页文档/API 全量对齐。完整 combobox/aria-expanded/aria-controls/aria-activedescendant、全量对比度、原生 200% 缩放及 AutoComplete 虚拟化/性能基线不在本批验收范围。

## 第十六批：Tree 展开图标与单项图标契约

- 对照 Semi TreeNode.renderArrow/renderIcon，默认节点实际消费 expandIcon；支持普通渲染内容及函数形式。函数接收 lotus 的 class、expanded、onClick，点击展开一次、不触发选择；loading 优先展示加载图标，叶节点保留占位，不展示展开图标。普通图标内容由既有开关包裹承接点击，不复制 React cloneElement。
- 单项 icon（含 keyMaps.icon）优先于全树 icon，后者继续支持原有 node 数据函数；均无自定义时保留 directory 默认图标。受控 expandedKeys 改变、同 key 数据替换、虚拟列表挂载均应读取最新节点与展开状态。
- 自定义 expandIcon 不由默认箭头样式强制旋转，函数可根据 expanded 决定内容。renderFullLabel 保留既有原始 expandIcon 参数口径，整行自定义的展开/拖拽组合和选择事件语义差异另留边界，本批不扩展。
- 真实文档示例和 E2E 覆盖普通/函数图标、默认回退、单项优先级、keyMaps、动态节点、受控展开、懒加载和虚拟化；新旧交互、视觉、区域/首页 axe、类型、Lint、消费方生产构建与水合交互通过后收尾。不新增 TreeNode 静态入口、Foundation 状态机、Token 或默认文案。
- 基线：Tree 单测 7 文件 77/77，既有 E2E 19/19。定向覆盖率命令因语句 81.81% 低于全局 85% 返回失败（函数 82.08%、行 84.32%、分支 80.97%），主要未覆盖位于现有 drag.ts/foundation.ts；不修改门槛，本批不得宣称 Tree 逻辑层覆盖率达标或全量对齐。

## 第十六批验收记录（2026-11-30）

- 已逐项核对上游 TreeNode.renderArrow/renderIcon、renderTreeNode 的 data/style 合并与节点 class 构造。确认单项 class/style、selectable/checkable/disableCheckbox 不能据字段名直接算 lotus 独有缺口；本批聚焦真实存在的 expandIcon 未消费和 icon 优先级错误，不增加静态 TreeNode。
- 两条真实交互用例先跑红，分别观察到函数展开图标不存在、单项图标被“全局：父节点”覆盖；初次 grep 使用标题开头锚点未匹配到测试，纠正匹配后才取得上述红测试结果，未将“未运行测试”算作功能失败。
- 默认节点支持普通 expandIcon 内容与函数形式，公开 TreeExpandIconProps（class/expanded/onClick）；自定义图标不套默认箭头的强制旋转。子内容绑定回调或使用包裹开关均只展开一次，不触发选择；loading 优先，显式叶节点（含 keyMaps.isLeaf）保留占位，展开入口与键盘判断同步遵守叶节点标记。
- 单项 icon（含 keyMaps.icon）优先于全树默认值/函数；缺省继续回退 directory 文件夹/文件图标。修正 TreeNodeItem 在 keyed 循环中接收 node 和 ARIA 名称快照的问题，两种渲染路径均持续传 Tracked；同 key 更新 label/icon、移除单项图标回退全局函数、回调读取新数据以及保留真实 DOM 节点均已验证。可懒加载标记也持续传递，避免数据更新留下旧开关状态。
- 最终关联回归 **33/33**（约 1 分钟，不更新快照）：新图标专项 13 项、旧 Tree 19 项、首页 axe 1 项；最终 docs 生产水合专项 **12/12**（7.9 秒），显式排除不同应用背景的视觉比较。区域 axe 仅关闭既有 color-contrast；首页沿用原有已知限制排除，所有新专项捕获 pageerror 并断言为空。
- 首轮关联 32/33，唯一失败为首次视觉基线不存在；生成截图已亲读，最终不更新基线通过。ego-browser TaskSpace 58 实测生产图标点击、节点更新/移除、键盘展开及懒加载完成，亮暗截图已亲读；未发现 Runtime.exceptionThrown/Network.loadingFailed，空间已 finish。
- Tree Foundation 源码未改动，无新增状态机或运行时依赖；现有 7 文件单测 **77/77**。定向覆盖率命令返回失败：语句 **81.81%** 低于全局 **85%**，分支 80.97%、函数 82.08%、行 84.32%，不足主要集中于既有 drag.ts/foundation.ts。此为明确保留的覆盖率债务，没有下调门槛或将其写成通过；本批图标渲染和实际交互由浏览器专项覆盖。
- 三处类型检查完整输出均 Done、无诊断，相关源码 ESLint 零告警，git diff --check 通过。最终 playground 构建 6.86 秒，最终文档内容同步后 docs client/server 构建 4.32/3.68 秒均通过；lottie-web 5.13.0 eval 和 playground 大 chunk 告警保留，未屏蔽或调整预算。
- 真实 demo、静态 import/注册 key、Markdown/API 与公共类型同步。playground 相对本批备份仅增加 import/挂载两行，既有状态路径没有消失。无新增 Token/库内默认文案；没有新增或修改虚拟化算法，不宣称新增性能基线。
- 保留边界：整页 Semi 文档/API 未全量对齐；renderFullLabel 继续接收原始 expandIcon 参数，整行自定义与点击展开/拖拽组合、单项 class/style、选择事件差异和多选 Checkbox 标签动态更新未在本批扩展。全量对比度、原生 200% 缩放及覆盖率补齐未通过本批验收，不宣称 Tree 整体达到完整对齐或全部 DoD。

## 第十七批：Tree 选择状态与通知契约

- 单选重复选择保留选中，始终通知 onSelect(key, true, node)，只有值改变才通知 onChange；替换原先再次点击取消的行为，并同步旧单测、E2E 与文档。
- 多选 related/unRelated 均通知当前操作节点的 onSelect，再通知归一化值的 onChange；保留级联、autoMergeValue/leafOnly、onChangeWithObject 和原始数据引用。
- 受控 value 暂不回写时保持外部状态，仅计算并通知候选值；回写后再同步界面。Foundation 提供不写入状态的计算路径，先补有意义的状态转移单测。初始化/受控同步同样传递 disableStrictly 的禁用集合，保证 leafOnly 叶子值回写后仍正确计算父节点全选；多选 treeitem 的 aria-selected 跟随 checked。
- 真实示例覆盖单选、多选、受控暂停/恢复、禁用节点、键盘及对象回调；验证新旧交互、生产水合、类型、Lint、构建与区域 axe。沿用既有图标视觉基线，不新增视觉分支。
- 不扩展 renderFullLabel 点击展开/拖拽、单项样式、虚拟化算法或默认文案；覆盖率按实测记录，不降低 85% 门槛，不宣称整页或 Tree 全量对齐。

## 第十七批验收记录（2026-11-30）

- 亲读 Semi Tree Foundation 的 handleSingleSelect/handleMultipleSelect，确认单选重复点击保持选中并仅重复 onSelect，多选 related/unRelated 都先 onSelect 后 onChange。lotus 以自己的 Foundation/Adapter 表达，没有复制 React 实现或新增依赖；onSelect 的 key 类型同步收窄为 string。
- Foundation 首轮 14 项中四项真实失败：重复选择变 null，以及单选/两种多选的受控候选计算提前改写状态。实现 updateState=false 的候选计算路径后通过。后续浏览器发现 leafOnly+disableStrictly 回写把全选父节点变半选，新增单测再次跑红，再让 calcCheckedKeys、Foundation 同步及 Adapter 初始化/受控同步传递同一禁用集合。
- Tree 最终 **81/81**，定向语句覆盖率 **86.59%（239/276）**，函数 86.56%、行 88.88%、分支 84.37%，覆盖率命令通过既有 85% 语句门槛；第十六批记录的该门槛债务已解除，但 drag.ts 与 Foundation 拖拽路径仍有未覆盖分支。共享算法全部 Foundation 回归 **1981/1981**（136 文件，5.53 秒）；Foundation build 已同步 dist。
- 单选重复选择保留值，不重复 change；多选按操作节点通知 selected 与原始 node，再按级联/归并/leafOnly 规则通知 value。受控暂停回写时不提前改动界面。新专项核对原始对象身份、对象值、多选两关系、严格禁用、外部清空、Checkbox、Enter/Space、焦点保持与通知次数。修复多选 treeitem 一直 aria-selected=false 的语义问题，使其持续读取 checked。
- 新示例初轮缺少 @if 内 Fragment，导致 11 项浏览器失败；tsrx-tsc 虽返回 0 仍有解析诊断，已更正过早的通过判断、补 Fragment 并重新完整检查。随后 5 通过/2 失败/1 中断/3 未运行的结果暴露多选 ARIA 缺陷；一次关联 62/63 则定位上述严格禁用同步问题。没有以测试定位、放宽断言或调整预算掩盖这些失败。
- 最终同一次关联回归 **63/63**（1.6 分钟，不更新快照）：新选择 13、图标 13、旧 Tree 19、Transfer 17、首页 axe 1；生产 SSR 水合选择专项 **13/13**（8.4 秒）。区域 axe 只关闭既有 color-contrast，首页沿用文件头例外。专项捕获 pageerror 并全部断言为空。没有运行全库 E2E。
- 三处类型检查完整输出 Done、无诊断；相关 Foundation/Adapter/demo/page 的 ESLint 零告警。最终 playground 构建 8.19 秒、docs client/server 7.17/7.58 秒通过；保留 lottie-web 5.13.0 eval、playground 全组件入口大 chunk 和 Ripple 插件耗时告警，未屏蔽或抬高预算。
- ego-browser TaskSpace 60 实测生产暂停回写、应用候选值后重复 Enter，以及严格禁用叶子值回写（parent=true、disabledChecked=false、select:parent:true:true → change:a,b）。亮暗截图均已亲读，运行异常/网络失败过滤为空；一次资源等待和一次截图超时后在原空间恢复，成功截图。空间已 finish，生产服务已停止。最初 preview 的 --port 被忽略，已改用 PORT=4177 后验证。
- demo、静态 import/注册 key、Markdown/API、公共 Props 类型与三个进度记录同步；App 相对本批备份仅新增 import/挂载两行，起始 744 个状态路径无消失。没有新增 Token、库内默认文案或视觉分支，沿用既有图标默认视觉基线。整页文档/API、renderFullLabel 展开/拖拽组合、单项样式、多选 Checkbox 动态标签、全量对比度和原生 200% 缩放仍留边界，不宣称 Tree 全量对齐或全部 DoD。

## 第十八批：Tree 自定义整行点击展开契约

- 核对 Semi TreeNode.onClick/onDoubleClick 与 renderFullLabel 回调接线，默认节点与自定义整行共用点击处理；expandAction='click' 时先选择再展开，doubleClick 时单击仅选择、双击展开，false 时只由 onExpand 展开。叶节点不通知展开。
- 保留既有禁用语义：禁用节点不选择，但仍能展开以浏览后代；不新增屏蔽展开的规则。展开开关调用 onExpand 后停止冒泡，不重复选择或展开。
- 新真实示例与浏览器测试先证明自定义行 click 模式的差异，再验证三种模式、通知顺序、受控暂停/回写、禁用、叶节点、原始数据以及虚拟路径；自定义行的键盘/ARIA 由示例显式接线，不宣称库自动注入完整自定义行语义。
- 不改变 Foundation 状态机、双击选择防抖、renderFullLabel.expandIcon 口径、拖拽组合或单项样式；完成关联回归、生产水合、类型、Lint、构建、既有视觉及区域 axe 后记录结果。保留整页文档、全量对比度/原生缩放和其他已知边界。
- [x] 自定义行更新后的焦点保留：第十八批 Enter 交互真实复现 DOM 重建，原断言曾保留为 test.fixme；第十九批已恢复为活动测试并修复，普通/虚拟连续键盘、输入保留及动态状态均通过，见下方第十九批记录。第十八批原验收结果保留，不据此宣称完整 a11y DoD。

## 第十八批验收记录（2026-11-30）

- 亲读 Semi TreeNode.onClick/onDoubleClick、renderFullLabel 的 labelProps 与 Foundation.handleNodeExpand：默认行和自定义行应共用 expandAction 接线，禁用只阻止选择、不阻止浏览展开。lotus 合并两条默认点击函数，自定义回调和默认内容使用同一 handleRowClick；click 模式先选择再展开，不复制 React cloneElement。
- 一条 click 自定义行真实交互先跑红：节点 aria-selected=true，但 aria-expanded=false。修复后普通/虚拟路径均可点击展开、再次点击收起；三种 action、独立开关停止冒泡、叶节点不展开、原始节点身份、选择/变化/展开通知顺序、受控暂停与回写均验证。
- 初轮专项 **9 通过、2 失败**：禁用节点点击被 Playwright 的 aria-disabled 自动检查拦截，尚未派发，改为真实 mouse 坐标后验证允许展开但不选择；另一项 toBeFocused 真实失败，确认自定义行更新会重建 DOM。没有宣称焦点问题已修复：原失败断言保留在 test.fixme，当前 Enter/Space 用例仅验证每次显式聚焦后的单次回调，完整连续键盘验收不通过。
- 关联回归 **74/74**（1.7 分钟，不更新快照）：本批活动用例 11、选择专项 13、图标 13、旧 Tree 19、Transfer 17、首页 axe 1。随后新增上述焦点 fixme 后，最终生产 SSR 水合专项为 **11 通过、1 跳过**（9.1 秒）；该跳过就是已复现而未修复的焦点待办，不计入通过数。专项捕获 pageerror 并断言为空；区域 axe 仅关闭既有 color-contrast，首页沿用文件头例外，未运行全库 E2E。
- Foundation 源码与状态机未改动，既有 Tree 单测 **81/81**；本批没有重测覆盖率，不将第十七批的 86.59% 写成新的覆盖率实测。三处类型检查完整输出 Done、无诊断，相关 Adapter/根导出/demo/page ESLint 零告警；playground 构建 5.38 秒，最终 docs client/server 4.43/5.77 秒通过。lottie-web 5.13.0 eval、大 chunk 及插件耗时告警保留，未抬高预算或屏蔽。
- 根入口公开既有 TreeExpandAction、TreeRenderFullLabelProps，真实 demo、静态 import/注册 key、Markdown/API 同步。无新增 Token、默认文案、运行时依赖或视觉分支，沿用已有图标默认视觉基线；整页 Semi 小节/示例/API 尚未全量对齐。
- ego-browser TaskSpace 63 实测生产单击展开、双击展开、受控暂停后应用候选；亮暗截图已亲读，Runtime.exceptionThrown/Network.loadingFailed 过滤为空。首次点击被文档固定 header 遮挡，居中目标后完成。生产再次验证焦点限制：Enter 后原节点标记消失，activeElement=BODY，展开状态正常切换，证实为 DOM 重建；空间已 finish，生产预览已停止。
- 工作区起始 750 个状态路径无消失，App 相对批次备份仅新增 import/挂载两行。边界：自定义行焦点保留未完成；双击选择防抖、自动拖拽接线、renderFullLabel.expandIcon 口径、单项样式、全量对比度、原生 200% 缩放和整页对齐仍未验收。只标记点击展开接线专项完成，不标记完整自定义行交付或 Tree 全部 DoD。

## 第十九批：Tree 自定义行稳定渲染契约

- 恢复第十八批焦点失败用例，展开/收起与选择状态变化应保留自定义行 DOM、键盘焦点及未受控输入内容；通过原节点标记确认身份，不采用更新后重新 focus 的补偿方式。
- 普通/虚拟路径、受控外部展开、同 key 节点更新、最新回调数据和自定义行状态持续更新均需真实验证；显式记录渲染回调的响应式求值约定，同步实际消费方。
- 不改 Foundation 状态机，不新增交互运行时依赖。专项先跑红，再验证关联回归、类型、Lint、消费方生产构建、SSR 水合、既有视觉及区域 axe；焦点待办只有在失败断言真实通过后才解除。

## 第十九批验收记录（2026-11-30）

- 普通/虚拟两条连续键盘用例先真实失败：Enter 后状态改变但焦点丢失；新增编辑示例也先失败，外部展开后输入从“保留的本地编辑”重置为“初始备注”。红日志分别为 `/tmp/lotus-batch19-red.log`、`/tmp/lotus-batch19-editor-red.log`，没有删除原断言或用重新 focus 补偿。
- 核对 Ripple expression runtime：回调在外层插值中重跑，每次产生新的 JSX 对象，运行时销毁原子块。改用静态 TreeFullLabelContent 组件边界，每行挂载时调用渲染回调一次；稳定参数对象用 getter 读取节点、样式、选择、勾选/半选及展开/加载状态，事件函数读取最新节点。未修改 Foundation、运行时依赖或默认文案。
- 普通/虚拟行展开收起保留原节点标记和焦点；外部受控展开、同 key 节点替换保留输入节点、已编辑值和焦点，名称/输入标签及原始对象回调同步更新。额外验证多选由半选→全选→未选的 getter 更新及行身份。真实示例使用派生 hasChildren；文档和公共类型注释明确 JSX/track 内读取约定，setup 解构、普通变量或对象展开得到快照。playground 既有 Tree 回调在 JSX 内读取，无需修改；TreeSelect 不在本批范围。
- 关联回归 **78/78**（2.1 分钟，不更新快照）：自定义行 15、选择 13、图标 13、旧 Tree 19、Transfer 17、首页 axe 1。随后仅调整示例窄屏换行，最终生产 SSR 水合专项 **15/15**（14.0 秒），无跳过；原焦点 fixme 已恢复为活动测试。专项 pageerror 断言为空，区域 axe 沿用 color-contrast 例外，首页沿用文件头例外；未运行全库 E2E。
- 既有 Tree 单测 **81/81**，本批没有更改 Foundation 或重新测覆盖率，86.59% 仍为第十七批实测值。最终三处类型检查完整输出 Done、无诊断；Adapter/demo 源码 ESLint 零告警。最初将 E2E 文件传入 ESLint 产生 ignored warning，已核实仓库配置显式忽略 e2e；最终按配置仅检查源码，不宣称 E2E 经过 ESLint。最终 playground 构建 5.60 秒，docs client/server 5.41/3.55 秒通过；lottie-web eval、大 chunk 与插件耗时告警仍保留。
- ego-browser TaskSpace 67 完成生产普通/虚拟连续键盘与原节点标记核验、输入编辑和外部更新；亮/暗/窄屏截图 `/tmp/lotus-batch19-production-{light,dark,narrow}.png` 均亲读。首轮页面导航未稳定及截图超时后在同一空间恢复；水合前探测不计入通过，等待 networkidle 后重新标记并验证节点与焦点均保留。窄屏截图发现标签被输入挤成竖排，调整 demo flex 换行/标签不折行后重新构建并跑生产专项，最终截图已核对。Runtime.exceptionThrown/Network.loadingFailed 过滤为空，空间已 finish。
- 工作区起始 **752** 个状态路径无消失，无新增状态路径；App 与批次起始备份字节一致。SPEC、inventory、Phase 与文档同步。仅保证同一次挂载内的 DOM 保留；过滤、祖先收起移除、虚拟滚出窗口、key 改变及自定义条件卸载仍可销毁内容，受控输入仍受 value 控制。双击选择防抖、自动拖拽接线、expandIcon 口径、单项样式、全量对比度、原生 200% 缩放及整页对齐继续保留边界，不宣称 Tree 全部 DoD。

## 第二十批：Tree 自定义行自动拖拽接线契约

- 对照 Semi renderFullLabel 返回后的拖拽注入链，补齐 lotus 自定义行自动接入既有拖拽状态机；调用方只提供自定义内容，不要求新增手写拖拽事件。
- Ripple 不使用 React cloneElement，由库提供有实际布局矩形的稳定拖拽宿主，复用默认行六个生命周期处理器；普通/虚拟路径覆盖真实鼠标拖拽、落点几何、原始数据回调及拖拽结束清理，默认禁用源不能启动原生拖拽。
- 自定义行保持第十九批 DOM/输入/焦点保留约定，使用既有 Foundation、Token 和 locale；不扩展排序算法，数据重排仍由消费方执行。先跑红，再完成关联回归、类型、源码 Lint、客户端/服务端构建、生产水合、视觉及区域 axe；键盘拖拽与全量无障碍另留边界。

## 第二十批验收记录（2026-11-30）

- 亲读 Semi TreeNode.labelProps、dragProps 与 renderFullLabel 返回后 cloneElement 的接线：六个拖拽事件由库自动注入，而非回调参数要求调用方转发。lotus 的默认分支已有绑定，自定义分支只有 display:contents 包装，无法进入既有拖拽状态机。新真实示例的首项测试先跑红：自定义行宿主没有 draggable=true，见 `/tmp/lotus-batch20-red.log`。
- 自定义分支改为稳定 DOM 宿主，启用拖拽时 display:block，提供实际行矩形；未启用时 display:contents。抽出默认行六个事件包装函数供两条渲染分支复用，禁用源禁止启动，落点和隐藏镜像继续使用 currentTarget 宿主；未复制 React 实现或新增交互依赖。自定义行内容仍经第十九批固定组件边界挂载，状态类和事件数据持续读取最新节点。
- 新 full-label-drag 真实示例覆盖普通、虚拟、禁用源和关闭拖拽，custom 路径同时开启 hideDraggingNode。原生鼠标测试验证开始→悬停反馈/自动展开→中央放置→结束清理、原节点身份、源及后代 key、最新数据对象及拒绝放入自身后代；合成 DragEvent 专用于核对三个矩形落点区间。数据重排仍由消费方决定，示例只记录结果。导出原有 TreeDragEventInfo 类型；初次 demo 类型检查因根入口缺少该导出真实失败，补齐后重跑。
- 两张首次视觉基线（默认/拖拽悬停）已生成并亲读，仅新增本批快照。最终关联回归 **93/93**（2.0 分钟，不更新快照）：新增 15、自定义行焦点/输入 15、选择 13、图标 13、旧 Tree 19、Transfer 17、首页 axe 1。之后只补强原生鼠标中央落点 position=0/gap=false 断言，最终生产 SSR 水合交互专项 **13/13**（9.9 秒，无跳过）；生产命令排除两条 playground 尺寸视觉基线，未以更新快照方式匹配不同消费页面。专项 pageerror 断言为空，区域 axe 沿用 color-contrast 例外，首页沿用文件头例外；未运行全库 E2E。
- 既有 Tree 单测 **81/81**；未更改 Foundation 或重测覆盖率，86.59% 仍为第十七批实测。最终 ripple/docs/playground 三处类型检查完整输出 Done、无诊断；Adapter、公共导出、demo/page 源码 ESLint 零告警（E2E 沿用仓库忽略配置）。playground build 6.70 秒，docs client/server 6.49/4.64 秒通过；lottie-web eval、大 chunk 与插件耗时告警保留。
- ego-browser TaskSpace 74 在 networkidle 后用真实指针分别验证普通/虚拟拖拽：悬停展开、目标框反馈、放置后 source/target 原始对象身份均为 true，position=0/gap=false，源和后代 key 正确，结束后拖拽类数量为 0，普通源原节点标记仍在。`/tmp/lotus-batch20-production-light.png` 与 `-dark.png` 均亲读；Runtime.exceptionThrown/Network.loadingFailed 过滤为空。空间已 finish，生产预览已停止。
- SPEC、inventory、Phase、Markdown、静态 demo 注册和公共类型同步；App 相对批次备份仅新增 import/挂载两行，起始 752 个状态路径无消失。没有新增 Token 或库内默认文案。本实现增加宿主 DOM，自定义内容须处于正常文档流，虚拟内容须满足固定 itemSize；不承诺任意绝对定位/跨虚拟卸载拖拽。键盘拖拽排序、双击选择防抖、expandIcon 口径、单项样式、全量对比度/原生缩放和整页 Semi 对齐仍未验收，不将自动拖拽接线等同 Tree 全部 DoD。

## 第二十一批：Tree 自定义行展开控件契约

- 核对 renderFullLabel.expandIcon 的真实上游消费链；自定义行直接渲染该参数应获得完整展开控件，涵盖默认/普通/函数图标、展开状态、加载优先、叶节点占位及点击停止冒泡。
- 复用默认行展开控件，保持同次挂载内自定义行 DOM/焦点与拖拽接线；覆盖普通/虚拟、受控外部更新、懒加载和叶节点的真实交互，先以失败用例确认当前原始 expandIcon 参数的缺口。
- 不改 Foundation 状态机，不新增 Token、默认文案或运行时依赖。完成关联回归、类型、源码 Lint、消费方客户端/服务端构建、生产水合、视觉与区域 axe；双击防抖、键盘拖拽和全量无障碍等其他边界保持独立。

## 第二十一批验收记录（2026-11-30）

- [x] 亲读 Semi TreeNode.isLeaf/renderArrow 与 labelProps.expandIcon：传入自定义行的是已生成的完整控件，加载态优先，隐式异步空叶和显式 isLeaf=false 的处理不同。lotus 原先传原始图标，直接消费的新用例先因缺少 switcher 跑红，见 `/tmp/lotus-batch21-red.log`。
- [x] 默认行与自定义行共用 TreeExpandControl，直接接收 Tracked 容器，保留第十九批稳定行边界；包含默认箭头方向、静态/函数图标、加载态阻止冒泡及叶占位。普通/虚拟两处可加载派生排除 loadedKeys，使未指定 isLeaf 的空加载节点完成后转为占位，显式 false 继续保留入口。不改 Foundation，不新增 Token、库内默认文案或运行时依赖。
- [x] 新 full-label-icon 真实示例覆盖九种模式，包括默认行 plain-empty 对照。活动测试覆盖直接消费、单次通知/不选择、外部展开、同 key 改叶、行 DOM/焦点、普通/虚拟、四种加载结果及禁用节点浏览。初轮点击旋转图标因元素持续不稳定而超时，实际未派发；改为点击稳定宿主后通过，未使用 force 或合成点击替代。最终关联回归 **108/108**（2.1 分钟，未更新既有快照），覆盖新增 15、自定义拖拽 15、自定义焦点/输入 15、选择 13、图标 13、旧 Tree 19、Transfer 17、首页 axe 1，见 `/tmp/lotus-batch21-regression.log`。
- [x] 生产 SSR 水合专项 **14/14**（11.1 秒，无跳过），见 `/tmp/lotus-batch21-production.log`；生产命令排除 playground 尺寸的首次视觉基线。各用例 pageerror 断言为空，区域 axe 沿用 color-contrast 例外，首页沿用既有文件头例外；本批未跑全库 E2E，未宣称全量 a11y/原生缩放通过。
- [x] 既有 Tree 单测 **81/81**；未改 Foundation 或重测覆盖率，86.59% 仍为第十七批实测。ripple/docs/playground 类型检查完整 Done、无诊断，源码 ESLint 零告警；E2E 沿用仓库忽略配置。playground build **4.58 秒**、docs client/server **4.24/3.15 秒**通过。已核实 lottie-web 5.13.0:14422 的 eval、playground 大 chunk 与插件耗时告警，保留既有边界，未屏蔽或提高预算。
- [x] 首次默认视觉基线已生成并亲读。ego-browser TaskSpace 77 在 networkidle 后真实点击默认/函数控件，均仅 expand:true 且 selected=false；empty/explicit 加载中重复点击计数仍为 1、无提前通知，完成后分别为叶占位/保留入口。初次点击被固定页头遮挡，确认未派发后调整视口重验；未用合成点击。`/tmp/lotus-batch21-production-light.png` 和 `-dark.png` 均亲读，浏览器事件记录为空。空间已 finish，生产预览已停止。
- [x] Markdown、静态 demo 注册、SPEC、inventory 与 Phase 同步。App 相对批次备份仅新增 import/挂载两行，起始 **755** 个状态路径无消失，新增 demo、测试与快照目录三项。函数图标沿用 lotus 的 class 参数；静态图标保留内部事件策略，由外层接入展开，不复制 React cloneElement 的覆盖行为。自定义行 ARIA/键盘仍由调用方负责；双击选择防抖、键盘拖拽、单项样式消费链、全量对比度/原生缩放及整页 Semi 对齐继续保留边界，不将本专项视为 Tree 全部 DoD。

## 第二十二批：Tree 双击选择防抖契约

- 对照 Semi TreeNode 的 500ms leading=true/trailing=false 选择防抖：doubleClick 模式首次 click 立即选择，窗口内后续 click 不通知选择且重置静默窗口；双击回调先于展开，独立开关与其他 expandAction 不进入该窗口。
- 默认/自定义/虚拟行共用事件处理，每行窗口独立；验证重复选择、多选不被第二次点击反转、静默恢复、同 key 更新后的最新数据和挂载边界。使用行内单调时间戳避免定时器及延迟回调，不改 Foundation 状态机或默认键盘导航。
- 先跑红，再完成关联回归、类型、源码 Lint、消费方构建、生产水合、ego 亮暗视觉与区域 axe；新增测试沿用真实示例，不新增运行时依赖、Token 或库内默认文案。

## 第二十二批验收记录（2026-11-30）

- [x] 亲读 Semi TreeNode 构造函数的 debounce(onSelect, 500, {leading:true, trailing:false}) 和 onClick/onDoubleClick：仅 doubleClick 模式的行点击防抖，首次立即选择，后续点击延长静默窗口，无尾随选择；双击回调先于展开。新真实双击用例先跑红，收到额外的第二条 select，见 `/tmp/lotus-batch22-red.log`。不复制 React 或引入 lodash。
- [x] TreeNodeItem 共用 handleRowClick 保存每行最近点击的 performance.now() 时间戳，窗口内点击只更新时间戳；同 key 更新保留窗口，key 更换/卸载重新挂载重新开始。没有定时器、延迟回调或卸载残留，未改 Foundation 状态机。click/false 模式、独立展开、checkbox 与默认行键盘选择保持各自处理路径；自定义行转发 props.onClick 的键盘操作与上游一样经过窗口，文档如实说明。
- [x] 复用 FullLabelTree 场景组件，独立 double-click demo 提供默认双击、虚拟双击、多选双击三种模式，同 key 更新/key 更换按钮在 doubleClick 场景提供。首轮交互与原自定义行 **26/26**（42.3 秒）通过；随后新增 key 更换与两类键盘断言。首次视觉命令因缺少快照返回失败并写入图片，见 `/tmp/lotus-batch22-baseline.log`；生成图片已亲读。第一轮关联回归 **45 通过/2 失败/1 中断/75 未运行**：拖拽两张旧快照文字和控件整体上移 1px，逐行像素计数确认并非图标或拖拽样式变化。将新增场景从旧示例拆为独立 demo，并在 playground 原有示例后挂载，恢复旧截图裁剪位置；新旧视觉专项 **4/4**（10.3 秒）直接比对通过，未更新旧快照、改变阈值或屏蔽断言。失败证据见 `/tmp/lotus-batch22-regression.log`，修复验证见 `/tmp/lotus-batch22-visual-final.log`。
- [x] 既有 Tree 单测 **81/81**；未更改 Foundation 或重测覆盖率，第十七批 86.59% 仅为历史实测。ripple/docs/playground 三处类型检查完整 Done、无诊断，Adapter 与 demo 源码 ESLint 零告警，E2E 沿用仓库忽略配置。最终 playground build **6.16 秒**、docs client/server **5.77/3.67 秒**通过；lottie-web 5.13.0:14422 的 eval、playground 大 chunk 及插件耗时告警已核实并保留，未抬预算或屏蔽。
- [x] ego-browser TaskSpace 81 在 networkidle 后真实双击默认/虚拟/多选自定义行，事件均为 select→change→double→expand 各一次，多选 checked=true。`/tmp/lotus-batch22-production-light.png` 与 `-dark.png` 已亲读，浏览器事件记录为空，空间已 finish。该次实测在示例拆分前，拆分只调整组合和挂载位置，事件处理及场景实现未改变；最终生产水合另行验证。没有新增样式、Token、默认文案、依赖或公共 API；App 仅追加独立 demo 的 import/挂载。

- [x] 最终关联回归 **123/123**（2.7 分钟，无跳过、不更新快照），见 `/tmp/lotus-batch22-regression-final.log`：双击 15、完整展开控件 15、自定义拖拽 15、自定义行焦点/输入 15、选择 13、图标 13、旧 Tree 19、Transfer 17、首页 axe 1。区域 axe 沿用 color-contrast 例外，首页沿用既有文件头例外；未运行全库 E2E。
- [x] 最终生产 SSR 水合 **29/29**（18.5 秒，无跳过）：双击交互/区域 axe 14 与原自定义行 15，包含静默窗口、最新数据、键盘、焦点/输入、禁用和受控展开，见 `/tmp/lotus-batch22-production-final.log`。生产命令排除一条 playground 尺寸视觉基线，未通过更新快照匹配不同页面；各用例 pageerror 断言为空。最终生产预览已停止。
- [x] Markdown 引用、静态 demo 注册与 App 消费同步；本批起始 **758** 个状态路径无消失，新增 demo、测试与快照目录三项。App 相对本批修改前备份仅新增 import/挂载两行，既有视觉快照无修改。未新增小节或宣称整页 Semi 对齐；单项 class/style 消费链、键盘拖拽、完整自定义行 ARIA、全量对比度与原生 200% 缩放继续保留边界，不将双击专项视为 Tree 全部 DoD。

## 第二十三批：Tree 自定义行搜索参数契约

- 核查单项样式消费链：Semi renderTreeNode 虽展开 data，但 style 被后续布局样式覆盖，TreeNode 的 nodeCls 不消费数据 className；不据属性名新增所谓对齐能力。该项以源码证据关闭误判，未扩展单项样式 API。
- 补齐 renderFullLabel 的 filtered/searchWord：filtered 仅表示节点自身命中，不含被保留的祖先/后代；searchWord 为当前输入，清空后为 false/空字符串。沿用稳定对象 getter 和 Tracked 容器，状态变化不重调整行回调。
- 覆盖普通/仅结果/虚拟/keyMaps/自定义筛选，验证搜索词切换、清空、同 key 数据更新及存活行 DOM/输入保留；不保证过滤或虚拟卸载后的内容保留。不改 Foundation，不新增样式、Token、默认文案或依赖；完成先红后绿、关联回归、生产水合、类型、源码 Lint、构建、视觉与区域 axe。

## 第二十三批验收记录（2026-12-01）

- [x] 亲读 Semi TreeNode labelProps 与 Foundation getTreeNodeProps：filtered 来自 filteredKeys.has(key)，searchWord 来自当前输入；保留展示的祖先/后代不等于自身命中。同时核对 renderTreeNode 的 spread 顺序与 nodeCls，确认数据 style 被布局样式覆盖、数据 className 不参与行类名，关闭此前单项样式消费链的误判，不新增对应 API。仅参考消费语义，未搬运 React 实现。
- [x] TreeRenderFullLabelProps 新增 filtered:boolean 与 searchWord:string；普通/虚拟两条路径传入 Tracked 容器，稳定参数对象用 getter 读取，继续保持每行挂载只调用一次 renderFullLabel。复用现有 computeSearchResult，不改 Foundation、虚拟化算法或库内样式/Token/默认文案/依赖。清空返回 false/空字符串；同 key 数据更新重新计算自身命中，存活行保留 DOM 与未受控输入。
- [x] 新真实文档示例覆盖普通、仅结果、虚拟、keyMaps、自定义筛选五种模式。初次用例曾被示例模板的全角冒号解析错误阻断，改为单个模板字符串后再跑功能红测：目标叶的 filtered 收到 undefined，见 `/tmp/lotus-batch23-red-functional.log`，未把解析失败当作功能复现。首轮交互 **16/16**（23.8 秒）通过后补强数据失去命中的断言，最终回归包含该补强：普通/虚拟/映射/自定义保留行并转 false，仅结果模式移除全部无匹配行。
- [x] 最终关联回归 **141/141**（3.1 分钟，无跳过、不更新快照），见 `/tmp/lotus-batch23-regression-final.log`：本批搜索 18、双击 15、完整展开控件 15、自定义拖拽 15、自定义行焦点/输入 15、选择 13、图标 13、旧 Tree 19、Transfer 17、首页 axe 1。新 default/matched 两张首次基线由仅本批 spec 的视觉命令生成，**2/2**（10.7 秒），已亲读；随后直接比对通过，旧快照无修改。区域 axe 沿用 color-contrast 例外，首页沿用既有文件头例外，未运行全库 E2E。
- [x] 最终生产 SSR 水合专项 **16/16**（11.5 秒，无跳过），见 `/tmp/lotus-batch23-production-final.log`，包含五模式搜索、切词/清空、同 key 更新/失去命中、输入保留、最新节点选择及区域 axe；各用例 pageerror 断言为空。生产命令排除两张 playground 尺寸视觉基线，不更新快照匹配不同页面。
- [x] 既有 Tree 单测 **81/81**（7 文件，416ms）；Foundation 未改，本批未重测覆盖率，第十七批 86.59% 为历史实测。ripple/docs/playground 三处类型检查完整 Done、无诊断，Adapter/demo/页面源码 ESLint 零告警，E2E 沿用仓库忽略配置。playground build **6.29 秒**、docs client/server **6.00/4.12 秒**通过。lottie-web 5.13.0:14422 的 eval、playground 全组件入口 4554.06 kB 的大 chunk 与 Ripple 插件耗时告警已定位并保留，未抬预算或屏蔽。
- [x] ego-browser TaskSpace 9 在生产页 networkidle 后真实操作搜索、清空、同 key 更新/最新节点选择、移除命中，以及虚拟/keyMaps/自定义筛选与切词；实测 Enter 选择目标叶，随后 Tab 进入该行备注输入。生产亮暗截图 `/tmp/lotus-batch23-production-light.png`、`-dark.png` 及完整 custom 示例 `-custom-light.png`、`-custom-dark.png` 均已亲读，浏览器事件记录为空，空间已 finish。暗色由现有 data-theme 选择器切换，示例原生 input/button 保留浏览器默认外观，不据此宣称全量主题或对比度验收。
- [x] Markdown 参数说明、静态 import/注册 key、公开类型、SPEC、inventory 与 Phase 同步，未新增 Markdown 小节或宣称整页 Semi 全量对齐。App 相对 `/tmp/lotus-batch23-App.tsrx.before` 仅增加 import/挂载两行。过滤/祖先收起/虚拟滚出/key 更换或自定义条件导致卸载时不保证输入保留；自定义行完整 ARIA/roving、键盘拖拽、全量对比度、原生 200% 缩放和整页 API 对齐仍保留边界，不将搜索参数专项视为 Tree 全部 DoD。

## 第二十四批：Tree 自定义行独立勾选契约

- 对照 Semi TreeNode.onCheck：独立勾选在可操作时停止事件冒泡，避免再次触发绑定 onClick 的整行；默认/自定义行继续共用现有选择状态机。公开 onCheck 接受 MouseEvent 或 KeyboardEvent，调用方可直接转发 Enter/Space，无需类型伪装。
- 普通 click/false/doubleClick 与虚拟场景验证一次勾选只通知一次 onSelect→onChange、不额外展开、反向取消一次；独立勾选不经过也不占用 doubleClick 的 500ms 行选择窗口。受控暂停回写、同 key 最新数据、存活 DOM/输入/焦点及禁用节点继续遵循已有契约。
- 用真实文档示例先跑红，再完成关联回归、生产水合、类型、源码 Lint、消费方构建、首次视觉与 ego 验证；不修改 Foundation、默认键盘路径、Token、库内默认文案或依赖。自定义行完整 ARIA/roving、键盘拖拽、对比度/缩放及整页对齐仍保留边界。

## 第二十四批验收记录（2026-12-01）

- [x] 亲读 Semi TreeNode.onCheck 的禁用判断、停止冒泡与 onNodeCheck 调用，以及 labelProps.onCheck 接线；lotus 原先直接调用 onSelectNode，没有事件隔离。首次带行首锚点的用例过滤未匹配（`/tmp/lotus-batch24-red.log`），修正过滤后功能红测 **1 失败/1 未运行**：单击后期望 checked=true，实际 false，见 `/tmp/lotus-batch24-red-functional.log`。不将选错用例的命令失败算作功能复现。
- [x] TreeNodeItem 增加 handleCheck，读取当前 isDisabled，允许操作时先用标准 DOM stopPropagation 再调用既有 onSelectNode；仅多选提供 onCheck。公开类型接受 MouseEvent | KeyboardEvent，示例 Enter/Space 直接转发键盘事件，调用方 preventDefault 阻止原生按钮合成重复点击。该处理器不调用行点击、展开或 500ms 防抖；未复制 React nativeEvent 接口，不改 Foundation、默认行键盘路径、样式、Token、默认文案或运行时依赖。
- [x] 六模式真实文档示例提供 click/false/doubleClick/virtual/controlled/disabled。首次交互与区域 axe **16/16**（27.7 秒）通过，覆盖一次勾选/取消只通知一次 onSelect→onChange、无额外展开、Enter/Space 与焦点保留、同 key 最新原始对象/DOM/备注、独立勾选绕过且不占用双击行选择窗口、受控暂停回写和应用候选、禁用控件。两张 default/checked 首次视觉基线 **2/2**（8.3 秒）生成并亲读，仅更新本批新 spec，旧快照未修改。
- [x] Tree 既有单测 **81/81**（7 文件，500ms），Foundation 未改且未重测覆盖率；第十七批 86.59% 仍为历史实测。ripple/docs/playground 三处类型检查完整 Done、无诊断，Adapter/demo/页面源码 ESLint 零告警；E2E 沿用仓库忽略配置。playground build **10.83 秒**、docs client/server **10.19/3.75 秒**通过。lottie-web 5.13.0:14422 的 eval、playground 4559.60 kB 大 chunk 与 Ripple 插件耗时告警已定位并保留，未屏蔽或抬预算。
- [x] ego-browser TaskSpace 13 在生产 networkidle 后真实验证父节点勾选及 Space 取消、虚拟/双击模式、同 key 最新对象与备注保留、受控候选应用和叶子勾选后的父级 mixed 状态。首次 fill 因长页自动滚动未到达目标超时，诊断目标仍在视口外、值未改变；同一空间居中后重新执行真实输入/点击通过。生产亮暗截图 `/tmp/lotus-batch24-production-light.png` 与 `-dark.png` 已亲读，浏览器事件记录为空，空间已 finish。沿用现有 data-theme 选择器，示例原生控件保留浏览器默认外观。

- [x] 最终关联回归 **159/159**（3.4 分钟，无跳过、不更新快照），见 `/tmp/lotus-batch24-regression-final.log`：本批勾选 18、自定义行搜索 18、双击 15、完整展开控件 15、自定义拖拽 15、稳定自定义行 15、选择 13、图标 13、旧 Tree 19、Transfer 17、首页 axe 1。区域 axe 沿用 color-contrast 例外，首页沿用文件头既有例外，未运行全库 E2E。
- [x] 最终生产 SSR 水合 **16/16**（11.9 秒，无跳过），见 `/tmp/lotus-batch24-production-final.log`，包括六模式交互、键盘/焦点、备注/最新对象、受控与区域 axe，各用例 pageerror 为空。生产命令排除两张 playground 尺寸视觉基线，没有更新快照匹配不同页面；本批生产预览已停止。
- [x] Markdown、静态 demo 注册、公共事件类型、SPEC、inventory 与 Phase 同步。App 相对 `/tmp/lotus-batch24-App.tsrx.before` 仅新增 import/挂载两行，第二十三批未提交改动及起始状态路径全部保留，git diff --check 通过。沿用自定义行挂载/卸载边界；完整 ARIA/roving、键盘拖拽、全量对比度、原生 200% 缩放与整页 Semi 对齐未验收。额外核查发现 TreeSelectNodeItem 使用独立实现（`input/tree-select/index.tsrx` 的 onCheck 仍直接调用 onSelectNode，未停止冒泡），并不消费本批 Tree 处理器；同类缺口明确记录为后续独立验证/修复项，不扩大本批验收结论。

## 第二十五批：TreeSelect 自定义行独立勾选契约

- Semi TreeSelect 复用 TreeNode/TreeContext.onNodeCheck，勾选处理遵循停止冒泡的契约。lotus 的 TreeSelectNodeItem 为独立实现，补齐 onCheck 的 DOM 事件隔离与 MouseEvent | KeyboardEvent 类型；保留仅多选提供的入口，不增加多选 onSelect 通知或改变 Foundation。
- 普通/虚拟、related/unRelated 与受控暂停回写验证一次勾选只通知一次 onChange、不误触发整行或面板关闭，键盘 Enter/Space 直接转发事件；同步旧 playground 中构造 MouseEvent 的消费方式。真实示例、先红后绿、关联回归、生产水合、类型/Lint/构建、视觉与 ego 验证齐全后记录结果。
- 本批不重构自定义行的渲染边界和节点数据容器；当前回调可能随状态重新求值，不保证存活行 DOM、未受控输入或连续键盘焦点保留。点击展开接线、完整 expandIcon、搜索参数与全部 ARIA/roving 等仍独立核查，不将 Tree 的既有能力推断为 TreeSelect 已交付。

## 第二十五批验收记录（2026-12-01）

- [x] 对照上游 `treeSelect/index.tsx` 的 TreeNode/TreeContext 消费链及 `tree/treeNode.tsx` 的 onCheck 处理确认缺口。真实红测 `/tmp/lotus-batch25-red.log`：一次勾选预期 aria-checked=true，实际 false。TreeSelectNodeItem 新增独立处理器，在整树/节点允许操作时停止冒泡，再调用既有选择路径；公开与内部参数类型同步为 MouseEvent | KeyboardEvent。未复制 React nativeEvent 接口，未修改 Foundation 或增加多选 onSelect。
- [x] 四模式真实文档示例已静态注册，覆盖普通/虚拟、related/unRelated、受控暂停回写、禁用与真实 Enter/Space。交互专项 12/12（21.7 秒），两张首次面板视觉基线 2/2（9.3 秒），均已亲读；旧 playground 示例从构造 MouseEvent 改为直接转发真实 onClick。键盘测试每次定位最新控件，不宣称跨更新保留焦点。
- [x] TreeSelect/Tree 既有 Foundation 单测 108/108（9 文件，333ms），三处类型检查及本批源码/示例/文档入口 ESLint 零告警通过。playground 生产构建 4.17 秒、docs client/server 4.00/2.97 秒通过；Foundation 源码未变。日志保留 lottie-web 5.13.0:14422 的 eval、playground 4563.92 kB 主 chunk 及 Ripple 插件耗时告警，未提高预算或屏蔽告警。
- [x] ego-browser TaskSpace 15 实测生产文档：普通子叶触发父 mixed，Space 全选/Enter 取消各通知一次；虚拟父节点一次 change:["parent"] 且面板保持打开；unRelated 子叶选中、父 false；受控暂停回写仍 false，应用外部候选后 true。生产亮暗截图已亲读，最终 events=[]，空间已 finish。切换示例首次因当前浮层挡住触发器失败，关闭后又遇到离场过渡中的旧面板产生临时重复节点；同空间检查后等待面板卸载再继续，未强制点击或另开空间。暗色首次截图仍处于入场过渡，等待 opacity=1 后重新截图核验。
- [x] 关联回归期间旧表单截图连续三轮出现同一项失败（其余 81 项通过）：长元素截屏调整视口时，全局固定 BackTop 进入右下角，连续帧存在 6 像素抗锯齿变化。显式聚焦未单独解决，截图选项中的临时样式也未解决；最终改为该测试页面持续注入 BackTop 隐藏样式，并显式设置旧基线中的验证码焦点。Pillow 比较确认失败保存的 actual 与旧 expected 像素完全一致，previous 的变化边界为 (1165,1015)–(1200,1077)。单项重验 1/1（7.8 秒），未更新旧基线或放宽阈值；全页 axe 仍由独立用例检查，组件样式不变。
- [x] 同一次关联回归 82/82（2.2 分钟，2 workers）通过，覆盖新 TreeSelect 专项、旧 TreeSelect、Form 绑定字段、Tree 独立勾选、Transfer 与首页 axe，无跳过、未更新旧快照。首次生产专项 11/12：打开面板后点击外部禁用按钮时，面板关闭但 aria-disabled 仍 false；带 trace 单独重复 3/3 通过，未稳定复现。核对 Popover 源码存在 100ms 入场动画后，用例改为等待真实浮层 opacity=1 再点击外部按钮，双 worker 重复 10/10（9.3 秒）通过，未修改组件或放宽禁用断言。此等待细化后，最终 playground 专项含视觉 14/14（21.7 秒）、最终 docs 生产水合交互 12/12（7.9 秒）通过，pageerror 均为空；不将入场时序推测写成已证实的组件根因。日志为 `/tmp/lotus-batch25-regression-complete.log`、`/tmp/lotus-batch25-specific-final.log`、`/tmp/lotus-batch25-production-final.log`。
- [x] Markdown、静态 import/注册 key、公共参数类型、inventory 与 Phase 4 同步。App 相对 `/tmp/lotus-batch25-App.tsrx.before` 仅新增 import、挂载及旧 checkbox 事件转发三处；第二十三、二十四批未提交成果保留，git diff --check 通过，旧视觉快照未修改。
- 当前边界：TreeSelect 自定义行仍重新求值，节点数据容器未重构，不保证 DOM、未受控输入或连续焦点保留；完整 expandIcon、搜索参数、整行展开接线、完整 ARIA/roving、全量对比度、原生 200% 缩放及整页 Semi 文档/API 尚未全量验收。axe 沿用 color-contrast 例外。第二十四批历史记录中的 TreeSelect onCheck 待办由本批专项解除，其余边界保留。

## 第二十六批：TreeSelect 自定义行点击展开接线

- 对照上游 TreeSelect 复用 TreeNode.onClick 的消费链，补齐 renderFullLabel.onClick 在 expandAction='click' 下先选择、再展开的接线，复用默认行已有处理器；false/doubleClick 的单击仍仅选择，独立 onExpand 不选择，独立 onCheck 不展开。
- 真实文档示例与先红后绿测试覆盖普通/虚拟、原生按钮键盘点击、受控展开候选、懒加载、禁用节点、叶节点、多选及单选 clickToHide 关闭后保留展开。沿用 Foundation，不扩展状态机或事件类型，不顺带修复 doubleClick 选择防抖、完整展开控件、稳定渲染、节点数据容器和搜索参数。
- 完成关联回归、消费方构建、生产 SSR 水合、三处类型、Lint、首次视觉基线、ego 与进度记录后验收；自定义行 DOM/焦点/未受控输入保留及完整无障碍仍不在本批结论中。

## 第二十六批验收记录（2026-12-01）

- [x] 已核对 Semi TreeSelect→TreeContext→TreeNode.onClick 的真实消费链：click 模式先 onSelect 再 onExpand；TreeSelect Foundation.handleNodeExpand 不因节点禁用而阻止展开。lotus 仅将自定义行 onClick 在 click 模式下改接默认行已有的 handleRowClickWithExpand，普通/虚拟共享；false/doubleClick 单击、独立 onExpand/onCheck 及 Foundation 均沿用原实现，未新增运行时依赖。
- [x] 真实红测 `/tmp/lotus-batch26-red.log`：父行点击后子 treeitem 预期 1、实际 0。八模式文档示例静态注册；交互专项 16/16（26.5 秒），覆盖两次点击展开/收起、select→change→expand 顺序、原生 Enter/Space 合成点击、独立展开不选择、独立勾选不展开、受控暂停回写/应用候选、单次懒加载、普通叶节点不展开、禁用父节点仅展开与单选关闭后重开保留展开。首次专项 15/16，禁用父节点用例因 locator.click 的 aria-disabled 前置检查而未派发点击；改用真实 mouse 指针坐标，保留展开及无新增选择通知的断言，无 force、无构造事件。
- [x] 两张首次面板视觉基线 2/2（9.2 秒），默认及展开状态均已亲读；未更新旧基线。TreeSelect/Tree 既有 Foundation 单测 108/108（9 文件，381ms），三处类型检查、本批组件/示例/文档入口源码 Lint 零告警通过。Foundation 源码未变，无需重建其 dist。
- [x] playground 生产构建 8.63 秒、docs client/server 8.28/4.76 秒通过。保留 lottie-web 5.13.0:14422 的 eval、playground 4569.59 kB 主 chunk 与 Ripple 插件耗时告警；未屏蔽告警或提高预算。
- [x] ego-browser TaskSpace 20 真实验证普通点击及 Space 收起、虚拟行、false/doubleClick 模式单击不展开、独立展开、多选独立勾选后行点击、受控候选回写、异步子叶及 clickToHide 关闭后重开。通知顺序与子节点可见状态符合示例；原生键盘每次重新聚焦，不宣称连续焦点保留。生产亮暗截图已亲读，events=[]。
- [x] 最终同一次关联回归 100/100（2.3 分钟，2 workers）通过，覆盖新展开/既有勾选专项、旧 TreeSelect、Form 绑定字段、Tree 勾选、Transfer 及首页 axe；随后生产 docs SSR 水合专项 16/16（10.6 秒）通过，pageerror 均为空，无跳过。日志为 `/tmp/lotus-batch26-regression.log` 与 `/tmp/lotus-batch26-production.log`；未更新旧快照或放宽超时、阈值。
- [x] Markdown、静态 import/注册 key、SPEC、inventory 与 Phase 4 同步。App 相对 `/tmp/lotus-batch26-App.tsrx.before` 仅新增 import/挂载两行，前批未提交改动保留；git diff --check 通过。TaskSpace 20 已 finish，生产预览已停止。
- 当前边界：自定义行仍重新求值，节点数据容器未重构；DOM/未受控输入/连续焦点、完整 expandIcon、双击展开事件入口及选择防抖、加载中重复操作保护、异步空叶判定、搜索参数、完整 ARIA/roving、全量对比度、原生 200% 缩放和整页 Semi 文档/API 仍未全量验收。axe 沿用 color-contrast 例外。第二十五批历史记录中的 click 模式整行展开接线由本批解除，其余边界不变。

## 第二十七批：TreeSelect 自定义行稳定渲染

- 双击接线核查中发现 renderFullLabel 整体依赖选择/勾选状态，节点也以普通值跨组件传递。本批先建立稳定行边界：回调每个存活行实例调用一次，动态 level/className/data/checkStatus 以 getter 读取，普通与虚拟路径均保留节点响应式容器。
- 真实文档示例与先红后绿测试验证 DOM 身份、未受控备注、连续键盘焦点、受控三态、同 key 数据替换后的最新对象和事件数据。key 更换、折叠移除、虚拟滚出、过滤移除、浮层卸载不承诺保留行内状态。
- 不新增公开参数，不扩展 Foundation；双击事件入口/选择防抖、完整展开控件、搜索参数、加载保护及完整无障碍继续独立处理。完成专项/关联回归、类型/Lint、消费方构建、生产水合与 ego 验证后记录实际结果。

## 第二十七批验收记录（2026-12-01）

- [x] 原实现真实红测 `/tmp/lotus-batch27-red.log`：Enter 选择已更新 aria-selected，但原行 isConnected 预期 true、实际 false。增加固定 TreeSelectFullLabelContent 边界及稳定 getter，两条父调用路径均传 Tracked<FlatTreeNode>；默认行与事件读取最新 node.value，内部回调类型引用公开 TreeSelectProps，未新增参数或 Foundation 状态机。
- [x] 四模式真实文档示例静态注册；最终交互/axe 专项 14/14（22.5 秒），验证普通/虚拟 DOM 身份、备注、连续 Enter/Space 焦点、同 key 标签及最新回调对象、class/层级更新、禁用控件同步、受控半选/候选应用、key 更换和折叠卸载边界。首次改写误改模板括号导致编译失败，已定向修正；首轮类型检查暴露示例使用不存在的 dropdownStyle，改用公开 style 后三处类型通过。
- [x] 两轮专项各 12/14，层级测试插入新祖先后原输入 isConnected=false；仅调整两次赋值顺序仍失败。进一步核对 calcExpandedKeys→findAncestorKeys 确认它保留输入 key，并不筛掉未知 key，因此不能把未知祖先过滤当根因；该两次更新与可见 key 序列变化的具体调度/复用原因未完成定位。最终示例预先保留已展开祖先，保持可见 key 顺序，单次数据替换验证存活行层级 getter；新增祖先并改变可见序列时的 DOM 复用作为明确未保证边界保留，不修改运行时批处理或放松最终用例的身份断言。
- [x] 两张首次视觉基线最终 2/2（9.0 秒）且已亲读。首次因基线不存在报 2 项失败并写入 actual；补上可见三态文字后仅更新本新 spec 基线，旧基线未更新。TreeSelect/Tree Foundation 单测 108/108（9 文件，217ms），最终三处类型与本批源码 Lint 零告警通过；Foundation 源码未变，无需重建 dist。
- [x] 最终 playground 构建 3.85 秒，docs client/server 3.77/3.03 秒通过。保留 lottie-web 5.13.0:14422 eval、playground 4576.71 kB 主 chunk 与 Ripple 插件耗时告警，未调高阈值或屏蔽告警。
- [x] ego-browser TaskSpace 24 生产页面验证普通/虚拟行保留 DOM 标记、备注及连续键盘焦点，同 key 新标签/事件对象、存活行层级、多选三态、受控暂停回写/应用候选、key 替换清除旧备注；生产亮暗截图已亲读，events=[]。原生自定义按钮/输入保留浏览器默认样式，暗色下仍为浅色控件；不把该示例视作完整主题或对比度验收。空间已 finish。
- [x] 最终同一次关联回归 131/131（3.0 分钟，2 workers）通过，覆盖新稳定行及既有勾选/展开、旧 TreeSelect、Tree 稳定行/独立勾选、Form 绑定字段、Transfer 与首页 axe；随后三组生产 docs SSR 水合交互/axe 42/42（24.4 秒）通过，pageerror 均为空，无跳过。日志为 `/tmp/lotus-batch27-regression.log` 与 `/tmp/lotus-batch27-production.log`。未更新旧快照、调高超时或放宽阈值。
- [x] Markdown、静态 import/注册 key、公开回调说明、inventory 与 Phase 4 同步。App 相对 `/tmp/lotus-batch27-App.tsrx.before` 仅增加本批 import/挂载并将旧行 callback 改为在 JSX 读取 props getter；前批未提交内容保留。两份旧专项只同步过期注释；最终 Markdown 边界通过既有 copy-doc-assets.mjs 同步生产资源并重启后再验水合。浏览器空间已 finish，生产预览已停止，git diff --check 通过。
- 当前边界：本批仅保证存活行；key 更换、折叠/过滤移除、虚拟滚出及面板卸载不保留行内状态。任意重排焦点、完整 expandIcon、双击事件入口/选择防抖、加载保护、搜索参数、完整 ARIA/roving、全量对比度、原生 200% 缩放与整页 Semi 文档/API 仍未全量验收。axe 沿用 color-contrast 例外；第二十六批稳定渲染和节点容器待办由本批解除，其余边界保留。

## 第二十八批：TreeSelect 双击展开与选择窗口

- 对照上游 TreeSelect→TreeNode 消费链，为 renderFullLabel 增加 onDoubleClick，并与默认行统一双击处理；仅 expandAction='doubleClick' 时展开。原生双击包含两次 click，首击立即选择，后续点击延长逐行 500ms 静默窗口，不安排尾随通知。
- 真实文档示例与先红后绿测试覆盖普通/虚拟/默认行、false/click 对照、多选、受控候选、同 key 最新对象及窗口保留、key 更换、原生键盘、独立 onCheck/onExpand 和懒加载。沿用上批稳定渲染边界，双击必须使用真实指针序列，不构造事件绕过首击状态更新。
- 本批不扩展 Foundation 或整组件双击通知，不处理新增祖先改变可见序列时的复用、完整 expandIcon、搜索参数和加载重复保护。完成关联回归、生产水合、类型/Lint、消费方构建、视觉与 ego 后记录实际结果。

## 第二十八批验收记录（2026-12-01）

- [x] 对照 Semi TreeSelect→TreeNode 消费链及 TreeNode 的 leading=true/trailing=false、500ms 选择防抖，新增 renderFullLabel.onDoubleClick: (e: MouseEvent) => void；调用方绑定原生 onDblClick，默认行共用 handleDoubleClick。双击停止冒泡及同节点后续监听，仅 doubleClick 模式对可展开节点操作；每个行实例以 performance.now() 记录静默窗口，无尾随定时器。Foundation 未变，不复制 React 实现或新增整组件双击通知。
- [x] 真实先红后绿：`/tmp/lotus-batch28-red.log` 三项均失败，自定义普通/虚拟行双击未展示子叶，默认行第二次 click 多出取消选择与 change:null；修复后首组 3/3，完整交互/axe 专项 19/19（37.5 秒）。八模式文档示例覆盖普通/虚拟/默认、false/click、多选、受控候选和懒加载；窗口延长、无尾随、逐行隔离、同 key 最新对象/窗口保留、换 key、叶/禁用、原生键盘及独立 onCheck/onExpand 均有实际断言。旧 full-label-expand 专项仅为 doubleClick 的两次独立操作推进时钟 500ms，快速连击由新专项验证，未放宽业务断言。
- [x] 两张首次视觉基线已亲读；首次运行 default 导航超时、expanded 通过，第二次 default 在截图收尾报 screencast.showOverlays 的 Target page/context/browser closed；带 trace 单独 default 得到稳定截图并通过，随后完整比较仍有 default 首次导航超时。独立网络诊断导航 4938ms 成功、pending=[]、readyState=complete、八示例齐全，未复现或确定根因。最终保留单一开发服务，同一次关联回归 167/167（3.3 分钟，2 workers），包含本批两项视觉比较及旧稳定行/勾选/展开、TreeSelect、Tree、Form、Transfer 与首页 axe，日志 `/tmp/lotus-batch28-regression.log`；未更新旧快照、提高超时或放宽像素阈值，不把本次通过当成超时根因已解决。
- [x] 四组真实生产 docs SSR 水合交互/axe 61/61（35.7 秒）通过，pageerror 均为空，无跳过；日志 `/tmp/lotus-batch28-production.log`。相关 TreeSelect/Tree Foundation 单测 108/108（9 文件，275ms），ripple/docs/playground 三处类型检查及本批源码 Lint 零告警通过，日志分别为 `/tmp/lotus-batch28-unit.log`、`/tmp/lotus-batch28-types.log`、`/tmp/lotus-batch28-lint.log`；Foundation 源码未变，无需重建 dist。
- [x] 两个消费方生产构建 exit 0，日志实报 docs client/server 7分34秒/17分24秒、playground 17分25秒；异常耗时未定位，不能改写成常规数秒或断言由休眠/负载引起。保留 lottie-web 5.13.0:14422 eval、playground 4584.15 kB 主 chunk 及插件耗时告警，未抬预算或屏蔽。docs 插件统计同时出现 callback 9.7/11.0s 与 hooks 1043.8/1497.6s，原文留在 `/tmp/lotus-batch28-docs-build.log`；playground 日志为 `/tmp/lotus-batch28-playground-build.log`。
- [x] ego-browser TaskSpace 27 生产页面实测普通/虚拟/默认行真实双击均只选择一次；自定义普通/虚拟通知为 select→change→double:parent:true→expand。false 模式执行两次选择但不展开，click 模式展开后收起；多选仅一次 change，受控暂停回写 UI 保留外部值、应用候选重开后父子均勾选，懒加载仅一次 load/loaded。同 key F2 更新保留原备注 DOM、内容及焦点，后续双击回调读取新版原始对象 latest=true；生产亮暗截图已亲读，events=[]。原生按钮/输入暗色下保留浅色默认外观，不作为完整主题/对比度验收。初次 preview 未 ready 导致连接拒绝，确认服务 ready 后在同空间恢复；自定义按钮焦点上的 Escape 不关闭、标题被浮层遮挡的操作失败后，改为聚焦现有触发器再按 Escape，未构造事件或新建空间绕过。空间已 finish，本批自启的生产预览与开发服务已停止。
- [x] Markdown 在既有自定义渲染小节补充接线与实际边界，静态 import、注册 key、inventory、Phase 4 同步；App 相对 `/tmp/lotus-batch28-App.tsrx.before` 仅新增本批 import/挂载，全部前批及用户未提交内容保留。未升级依赖、提交或推送。
- 当前边界：单选默认 clickToHide=true 时首击可能关闭面板，完整双击示例明确设置 false；默认触发器 Enter 绕过鼠标选择窗口，自定义原生按钮 Enter/Space 合成 click 遵循窗口；独立 onCheck 绕过且不占用或延长窗口，onExpand 不选择。第二十七批双击接线/防抖待办由本批解除；完整 expandIcon、加载中重复操作保护/异步空叶判定、搜索参数、任意重排/新增祖先改变可见序列时的行复用、完整 ARIA/roving、对比度、原生 200% 缩放和整页 Semi 文档/API 仍保留边界。axe 沿用 color-contrast 例外，不宣称整组件全部 DoD。

## 第二十九批：TreeSelect 完整展开控件与加载边界

- 核对上游消费链，为自定义行与默认行共用完整展开控件，覆盖默认/静态/函数图标、展开状态、加载状态和叶占位；沿用稳定行及节点容器。
- 真实示例和先红后绿测试验证独立控件不选择、不重复切换，普通/虚拟/受控、同 key 更新、加载中重复操作、失败重试及异步空叶/显式非叶节点；不扩展 Foundation 或引入行为运行时依赖。
- 搜索参数、任意重排与新增祖先改变可见序列的复用、完整无障碍及整页 Semi 文档/API 继续保留边界。

## 第二十九批验收记录（2026-12-01）

- [x] 真实红测 `/tmp/lotus-batch29-red.log` 普通/虚拟两项均失败：自定义行内没有完整 switcher，实际点击等待超时。新增 TreeSelectExpandControl，两条路径共用默认/静态/函数图标、加载态和叶占位；函数图标通过固定子组件边界及 expanded getter 保留存活按钮。公开参数沿用 TreeSelect 的 className/onClick/expanded，不复制 React cloneElement，不新增运行时依赖。
- [x] 所有展开路径共用 loadingKeys 入口保护；加载图标点击停止冒泡，行选择仍允许。flatNodes 的叶判定结合映射后的显式 isLeaf、children、loadData 与 loadedKeys：未加载且未声明叶子允许加载，成功空结果转叶，显式 false 保留非叶控件，显式 true 不加载；失败后清除加载状态，可重试。相关 TreeSelect/Tree Foundation 单测 108/108（9 文件，246ms），Foundation 源码未变，无需重建 dist。
- [x] 首轮交互/axe 16/18，两项点击旋转 spinner 的 bounding box 持续变化，日志明确为 element is not stable；改为点击同一控件固定外层，未 force 或构造事件。增加静态/函数加载模式后 20/22，静态文字在 20px 图标槽内折成四行而拦截相邻行点击；ego 生产 DOM 实测内容高度 72px。静态内容容器补 inline-flex/nowrap、槽内尺寸约束和裁切后，最终交互/axe 23/23（34.5 秒）；生产实测槽内 20×20、nowrap/overflow hidden。两轮失败与最终日志为 `/tmp/lotus-batch29-specific.log`、`/tmp/lotus-batch29-specific-final.log`、`/tmp/lotus-batch29-specific-verified.log`，未删除失败覆盖或提高超时。
- [x] 十二模式真实文档示例静态注册；覆盖普通/虚拟、默认/静态/函数图标、受控候选/外部变化、同 key 备注和焦点、最新标签、映射字段、loading 图标优先级、重复操作、空数组/显式非叶/明确叶、失败重试、默认触发器方向键和函数按钮连续 Enter/Space。两张首次视觉基线建立 2/2（4.9 秒），默认与加载态已亲读；只建立本新 spec 的基线，旧快照未更新。
- 兼容口径：Semi TreeNode.renderArrow() 提供完整控件，loading 只替换图标、Foundation 防止重复加载；lotus 本批进一步在公共展开入口阻止加载中重复展开通知，行选择仍允许。Semi 忽略 loadData 的 Promise 返回值，由调用方更新数据；lotus 沿用返回 children 数组并写入节点的既有契约。静态内容不做 React 式 clone/onClick 覆盖，使用外层控件接管点击；带事件的图标推荐函数形式。仅默认箭头自动旋转，函数通过 expanded getter 决定外观。
- 当前边界：不新增 expandStatus、loadedKeys 受控 API、异步取消或节点替换竞态处理；加载过程中替换同 key 对象、卸载后的异步结果、任意重排/新增祖先改变可见序列的行复用仍未保证。搜索参数、默认 span 控件独立键盘入口、完整 ARIA/roving、全量对比度、原生 200% 缩放及整页 Semi 文档/API 未全量验收；axe 沿用 color-contrast 例外，不扩大历史 DoD。
- [x] 关联回归 207/207（4.4 分钟，2 workers），包含本批两张视觉比较及既有 TreeSelect 双击/稳定行/勾选/展开、TreeSelect、Form、Transfer、Tree 与首页 axe；日志 `/tmp/lotus-batch29-regression.log`，未更新旧基线或放宽超时/像素阈值。随后仅将函数示例窄槽内换行的文字改为固定 20px 加减按钮；最终完整专项重新通过 25/25（47.0 秒，含两张视觉比较），日志 `/tmp/lotus-batch29-specific-complete.log`，不把前述 207 项说成展示调整后重跑。
- [x] 最终构建的五组真实生产 docs SSR 水合交互/axe 84/84（50.9 秒），pageerror 均为空，无跳过；日志 `/tmp/lotus-batch29-production.log`。最终 ripple/docs/playground 三处类型检查及源码 ESLint 零告警通过，日志 `/tmp/lotus-batch29-types-verified.log`、`/tmp/lotus-batch29-lint-complete.log`。docs client/server 构建 11.32/7.40 秒，playground 构建 11.53 秒，均 exit 0；日志 `/tmp/lotus-batch29-docs-build-verified.log`、`/tmp/lotus-batch29-playground-build-verified.log`。保留 lottie-web 5.13.0:14422 eval、playground 4592.16 kB 主 chunk 与插件耗时告警，未提高预算或屏蔽。
- [x] ego-browser TaskSpace 30 生产实测普通/虚拟独立展开、同 key 备注 DOM/内容/焦点保留及最新标签、受控候选 F8 应用/F9 外部收起、loading 防重、空结果/显式非叶及失败重试。最终产物函数按钮连续 Enter/Space 只展开/收起、不选择且保留焦点；异步完成后显示子叶，加减按钮实测 20×20。生产亮色及最终暗色截图已亲读；最终事件记录包含正常导航/网络事件，已筛查保存记录，Runtime.exceptionThrown、Network.loadingFailed、error 类型/级别标记均为 0，不将其写为 events=[]。原生按钮/输入在暗色下仍使用浅色默认外观，未据此验收完整主题/对比度。浏览器空间已 finish，本批自启开发服务和生产预览已停止。
- [x] Markdown、静态 import/注册 key、inventory 与 Phase 4 同步。App 相对 `/tmp/lotus-batch29-App.tsrx.before` 仅新增本批 import/挂载，全部前批与用户未提交内容保留；未升级依赖、提交或推送。

## 第三十批：TreeSelect 自定义行搜索状态

- 核对上游 renderFullLabel 搜索参数，补齐 filtered/searchWord 的公开类型与动态 getter；普通/虚拟行传递响应式容器，区分直接命中与仅因祖先/后代关系可见。
- 真实文档示例覆盖搜索切换/清空、仅展示匹配、映射字段、自定义匹配、多选独立勾选、同 key 数据更新及存活行备注；不改写搜索算法或扩大整组件 DoD。

## 第三十批验收记录（2026-12-01）

- [x] 对照 Semi TreeSelect Foundation.getTreeNodeProps→TreeNode.labelProps 的真实消费链，确认 filtered=filteredKeys.has(key)、searchWord=keyword/inputValue。直接命中与仅因祖先/后代可见分开；自定义过滤可按非标签字段命中。lotus 普通/虚拟节点分别传递 Tracked<boolean>/Tracked<string>，存活 fullLabelProps 通过 getter 暴露，沿用稳定组件边界，不重写 Foundation 搜索算法、不引入运行时依赖。
- [x] 初次测试选择器带 ^ 未匹配测试，日志 `/tmp/lotus-batch30-red.log` 明确为 No tests found，不算红测。修正选择器后，普通/虚拟两项真实失败：期望 filtered=true，收到 undefined，日志 `/tmp/lotus-batch30-red-verified.log`。补齐接线后的六模式搜索切换、清空、同 key 最新对象、存活行备注/DOM/焦点、仅匹配、字段映射、自定义匹配和独立勾选均通过。
- [x] 首轮交互/axe 21/22，真实非空搜索触发 aria-prohibited-attr：搜索清除 span 带 aria-label 但无合法角色，日志 `/tmp/lotus-batch30-specific.log`。改为 type=button 的原生按钮，使用已有 locale.Select.clear，重置原生外观并保留焦点提示；清除后聚焦搜索输入。新增原生 Enter 清除/参数复位/焦点断言，最终交互/axe 23/23，日志 `/tmp/lotus-batch30-specific-verified.log`；没有关闭该 axe 规则或隐藏清除控件。
- [x] 两张新首次视觉基线 2/2（3.4 秒），默认与搜索命中图均已亲读；日志 `/tmp/lotus-batch30-baseline.log`，只建立新 spec 基线，未更新旧快照。相关 Foundation 单测 108/108（9 文件，585ms），日志 `/tmp/lotus-batch30-unit.log`；Foundation 源码未变，无需重建 dist。
- [x] 最终 ripple/docs/playground 三处类型检查及源码 ESLint 零告警通过，日志 `/tmp/lotus-batch30-types-final.log`、`/tmp/lotus-batch30-lint-final.log`。最终 docs client/server 构建 9.59/6.26 秒、playground 9.82 秒，均 exit 0；日志 `/tmp/lotus-batch30-docs-build-final.log`、`/tmp/lotus-batch30-playground-build-final.log`。随后仅补充 Markdown 清除按钮说明，并真实运行 copy-doc-assets.mjs 同步到产物。保留 lottie-web eval、playground 4598.31 kB 主 chunk 和插件耗时告警，未抬预算或屏蔽。
- [x] ego-browser TaskSpace 34 真实生产页实测六模式：普通行父节点不命中、目标叶命中；F2 同 key 更新保留备注 DOM/内容/焦点，F3 移除命中后 getter=false 且焦点保留；原生清除按钮 Enter 清空输入/搜索参数并归还输入焦点。虚拟、映射及 code=target 的自定义匹配均正确；only 模式父命中时子叶可见但不命中，零匹配后清空恢复四节点。多选 Space 只通知一次 change:["target"]，保留焦点和搜索词。生产亮暗截图已亲读，events=[]，空间已 finish。一次 snapshot 错将 CSS selector 作为 root，被工具明确拒绝；随后在同空间通过 DOM 观察定位控件并继续，未新建空间、force 或合成事件。
- 当前边界：搜索参数接线不包含 remote、treeNodeFilterProp、默认标签高亮或 renderLabel 第三参。另经源码全量检索 searchPosition 与输入事件，现有 'trigger' 值只影响下拉搜索框条件与自动聚焦，触发器模板尚无搜索输入；其 API/文档所称可直接输入与实现不符，明确记录为后续接线待办，不算本批已完成。Semi 搜索中更新数据时的历史展开集合保留细节不在本批改写范围；lotus 沿用现有搜索算法。过滤移除/虚拟滚出/关闭面板仍卸载行；新增祖先改变可见序列/任意重排复用、异步取消/同 key 加载竞态/卸载后结果、默认 span 展开控件独立键盘入口、完整 ARIA/roving、对比度、原生 200% 缩放与整页 Semi 文档/API 仍未全量验收。axe 沿用 color-contrast 例外，原生示例按钮/输入在暗色下保留浅色默认外观，不扩大历史 DoD。
- [x] 同一次最终关联回归 310/310（5.8 分钟，2 workers），覆盖本批完整专项 25 项（23 交互/axe + 两张视觉比较）、既有 TreeSelect 全部相关专项、Tree 相关交互/视觉、Form 字段绑定、Transfer 及首页 axe；日志 `/tmp/lotus-batch30-regression.log`。无跳过，未更新旧基线、提高超时或放宽像素阈值。
- [x] 六组真实生产文档 SSR 水合交互/axe 107/107（1.1 分钟，2 workers），包含搜索、完整展开控件、双击、稳定行、独立勾选及整行展开，pageerror 均为空，无跳过；日志 `/tmp/lotus-batch30-production.log`。Markdown 在既有自定义渲染小节追加，静态 import/注册 key、inventory 与 Phase 4 已同步。App 相对 `/tmp/lotus-batch30-App.tsrx.before` 仅本批 import/挂载，用户及前批未提交内容均保留；git diff --check 通过。本批自启的生产预览和开发服务已停止，未升级依赖、提交或推送。

## 第三十一批：TreeSelect 触发器搜索输入

- 补齐 searchPosition='trigger' 的实际输入、过滤、焦点与键盘消费链，覆盖单选/多选、受控、禁用和默认下拉搜索回归。
- 核对 searchRender、triggerRender、搜索清空/关闭及输入法组合边界；沿用现有搜索 Foundation，避免新增仅为渲染绑定服务的状态机。
- [x] 完成真实示例、红绿专项、类型/Lint/消费方构建、关联回归、生产水合及浏览器验收，结果与边界如下。

## 第三十一批验收记录（2026-12-02）

- [x] 对照 Semi UI TreeSelect 单选 Input、多选 TagInput、searchRender/triggerRender 与 Foundation 搜索/关闭消费链，默认触发器在 filterTreeNode 且 searchPosition='trigger' 时渲染真实原生输入。搜索文本与选择值分离，单选关闭空词时以占位展示选中标签，多选保留标签并追加输入；不复制 React 实现、不新增运行时依赖，复用现有搜索 Foundation。
- [x] 原始普通/多选红测 2/2 失败，触发器缺少 input，日志 `/tmp/lotus-batch31-red.log`。首版把原生 input 保存为 JSX 变量后插值仍无 DOM，日志 `/tmp/lotus-batch31-initial.log`；改为模板内直接渲染后 2/2 通过，日志 `/tmp/lotus-batch31-inline.log`。只确认该写法的 DOM 结果差异，没有将开发 URL 返回的源码形态内容误作编译产物，也未宣称定位完整编译器内部根因。
- [x] 输入点击保持打开；上下键/Enter/Escape 复用现有导航，内置输入只对导航键停止冒泡，避免重复导航且保留示例 F2 回写入口；左右键与空格留给文本编辑。多选勾选清词但保留面板与焦点，单选 clickToHide=false 保留词；原生 blur 不清词，外点/Escape/选择关闭统一清理。内部清词不发 onSearch('')，用户主动清空仍通知。searchAutoFocus 在 trigger 搜索初始化时打开，并在面板打开后聚焦；定时聚焦在关闭/禁用时取消，执行前再次检查。
- [x] 单选 searchRender 函数使用稳定组件边界，value 通过 getter 读取、onChange 沿用 Event 契约，连续输入保留 DOM 与焦点；false 隐藏单选输入，多选 trigger 沿用内置输入，与上游该分支一致。triggerRender 完全替换默认触发器，本批不增加搜索参数。受控暂停回写、虚拟化、禁用、隐藏搜索及按按钮挂载自动聚焦均有真实示例和专项。
- [x] 首轮完整交互/axe 18/22，日志 `/tmp/lotus-batch31-specific.log`：自定义输入保留标记失败与禁用用例期间的 HMR/节点脱离同时出现，最终冻结源码后复验；禁用 locator.click 被 Playwright 拦截，改按实际矩形真实鼠标点击；隐藏搜索与自定义触发器切换时增加旧浮层卸载等待。多选 axe 发现默认 Checkbox 无名称，通过既有 addonId 关联节点标签，未关闭该规则。最终交互/axe 22/22（35.5 秒），日志 `/tmp/lotus-batch31-specific-final.log`。isComposing/keyCode=229 用例是合成 keydown 状态保护回归，不算原生操作系统输入法验收。
- [x] 两张新首次视觉基线 2/2（4.3 秒），默认单选与多选搜索态均已亲读，日志 `/tmp/lotus-batch31-baseline.log`；未更新旧快照。相关 Foundation 单测 108/108（9 文件，430ms），日志 `/tmp/lotus-batch31-unit.log`；Foundation 源码未变，无需重建 dist。
- [x] 最终 ripple/docs/playground 三处类型检查及源码 ESLint 零告警通过，日志 `/tmp/lotus-batch31-types-verified.log`、`/tmp/lotus-batch31-lint-final.log`。docs client/server 构建 8.62/5.60 秒、playground 8.76 秒，均 exit 0；日志 `/tmp/lotus-batch31-docs-build-final.log`、`/tmp/lotus-batch31-playground-build-final.log`。保留 lottie-web eval、playground 4606.66 kB 主 chunk（gzip 1126.65 kB）及插件耗时告警，未抬预算或屏蔽。随后仅修正文档 API 表中 searchAutoFocus/searchRender 的实际行为说明，已真实执行 copy-doc-assets.mjs 同步到产物。
- [x] ego-browser TaskSpace 38 最终生产页真实验证单选输入/重复点击/方向键两次后选择一次/关闭清词，多选归并父标签/清词/焦点/恢复完整列表，受控值回写前后占位，自定义搜索输入 DOM/连续焦点，虚拟输入左右键/空格编辑，隐藏搜索、自定义触发器、自动聚焦及禁用实际指针点击。自定义触发器首次被固定页头遮挡，经矩形观察后真实滚动避开并点击通过，未 force 或合成点击。生产亮暗截图已亲读，events=[]，空间已 finish。
- [x] 同一次最终关联回归 334/334（6.8 分钟，2 workers），覆盖本批完整专项 24 项（22 交互/axe + 两张视觉比较）、既有 TreeSelect 相关专项、Tree 交互/视觉、Form 字段绑定、Transfer 及首页 axe；日志 `/tmp/lotus-batch31-regression.log`。无跳过，未更新旧基线、提高超时或放宽像素阈值。
- [x] 七组真实生产文档 SSR 水合交互/axe 129/129（1.3 分钟，2 workers），覆盖本批触发器搜索及既有搜索参数、完整展开控件、双击、稳定行、独立勾选和整行展开；pageerror 均为空，无跳过，日志 `/tmp/lotus-batch31-production.log`。Markdown 在既有搜索小节追加，静态 import/注册 key、inventory 与 Phase 4 已同步。App 相对 `/tmp/lotus-batch31-App.tsrx.before` 仅本批 import/挂载，用户及前批未提交内容均保留；git diff --check 通过。本批自启生产预览和开发服务已停止，未升级依赖、提交或推送。
- 当前边界：lotus 多选勾选后清词立即恢复完整可见列表，不复刻 Semi 部分路径保留过滤缓存；单选重复选择可取消与 clickToHide 关闭沿用既有 lotus 行为。triggerRender 搜索参数、空 Backspace 删除标签/自由文本、triggerTagWrap 完整消费、关闭还原原始展开快照、remote/treeNodeFilterProp、默认标签高亮/renderLabel 第三参均未在本批补齐；异步取消/同 key 加载竞态/卸载后结果、任意重排/新增祖先复用、完整 ARIA/roving、对比度、原生 200% 缩放与整页 Semi 文档/API 仍未全量验收。axe 沿用 color-contrast 例外，不扩大历史 DoD。

## 第三十二批：TreeSelect 标签搜索渲染

- 核对 renderLabel 第三参的真实字段与默认标签搜索高亮语义，补齐普通/虚拟路径，保留自定义整行的优先级。
- 验证搜索切换/清空、直接命中与祖先可见、字段映射、自定义过滤、同 key 数据更新、自定义标签 DOM/焦点及默认标签类型边界；不重写搜索算法。
- [x] 完成真实文档示例、红绿专项、最终类型/Lint/消费方构建、关联回归、生产水合与浏览器验收，结果与边界如下。

## 第三十二批验收记录（2026-12-02）

- [x] 对照 Semi TreeSelect Foundation.getTreeNodeProps→TreeNode.renderRealLabel 真实调用，renderLabel 第三参是搜索原文字符串而非状态对象，空词为 ''；上游类型仍只有两参，以运行时调用为准。lotus 公开/内部类型与调用均补齐。默认分支仅在字符串、自身直接命中、非空词时复用已有 Highlight；大小写不敏感，字面转义、全部出现位置、相邻匹配合并，不 trim 或拆词。数字与任意 JSX 原样渲染，自定义 renderLabel/renderFullLabel 优先接管，不自动再次高亮。
- [x] 初始两项真实红测均失败：默认高亮片段为空、自定义标签第三参收到 undefined，日志 `/tmp/lotus-batch32-red.log`。首次接线三项均失败：条件分支裸 JSX 调用未产生自定义标签、清空后普通标签消失，以及选中项未消费 treeNodeLabelProp，日志 `/tmp/lotus-batch32-initial.log`。自定义标签改用组件边界，并按原始节点对象/label/搜索原文建立显式挂载键；普通标签以真实 span 包裹后清空恢复。只记录实测 DOM 差异，不宣称已定位全部编译器内部原因。
- [x] 修正树行与选中项字段分工：renderLabel 第一参始终取 flatten 后的映射 label，移除行层 treeNodeLabelProp 透传；默认单选值、多选标签与折叠气泡采用 keyMaps.label 优先、否则 treeNodeLabelProp 的展示字段。回调仍收到原始节点，选择值不改变，不重写搜索 Foundation。真实示例覆盖十三模式及 F2 同 key 数据替换；原生 F2 在触发器上操作，不能假设 portal 浮层键盘事件冒泡到示例 section。
- [x] 第一轮交互/axe 19/19（23.0 秒），日志 `/tmp/lotus-batch32-specific.log`；补充单选映射优先级、多选标签与折叠气泡，以及自定义标签仅移动键盘高亮时保留 DOM/搜索焦点，最终首轮 22/22（28.3 秒），日志 `/tmp/lotus-batch32-specific-final.log`。自定义标签的字符串参数是快照，label/数据对象/搜索词变化时重建标签内容；不承诺跨搜索切换保留内部备注或焦点，存活整行交互仍使用 renderFullLabel getter 接口。
- [x] 两张新首次视觉基线 2/2（3.4 秒），默认与搜索命中图已亲读，日志 `/tmp/lotus-batch32-baseline.log`，只建立新 spec 的基线。相关 Foundation 单测 127/127（10 文件，637ms，含 Highlight），日志 `/tmp/lotus-batch32-unit.log`；Foundation 源码未变，无需重建 dist。
- [x] 生产真机发现首版 primary 高亮色对比度：亮色 4.9961:1、暗色 4.2433:1，暗色低于常规文字 4.5:1。停止当时尚未完成的关联回归，保留 `/tmp/lotus-batch32-regression-interrupted.log`，不将其算作完整通过；仅将高亮文字改用既有 --lotus-color-link，背景继承、字重消费现有 token，不新增/修改全局 token。增加仅针对高亮文字、启用 color-contrast 规则的亮暗专项，保留整组件既有规则例外，随后重新构建并完整复验。
- [x] 对比度修正后完整专项 26/26（36.8 秒，含 24 交互/axe/亮暗高亮对比度与两张已有新基线比较），日志 `/tmp/lotus-batch32-specific-contrast.log`，未更新快照。最终三处类型、源码 ESLint 零告警通过，日志 `/tmp/lotus-batch32-types-verified.log`、`/tmp/lotus-batch32-lint-verified.log`；最终 docs client/server 8.51/5.21 秒、playground 8.65 秒均 exit 0，日志 `/tmp/lotus-batch32-docs-build-verified.log`、`/tmp/lotus-batch32-playground-build-verified.log`。保留 lottie-web eval、playground 主 chunk 4612.83 kB（gzip 1128.05 kB）及插件耗时告警，未抬预算或屏蔽。
- [x] ego-browser TaskSpace 44 真实生产验证普通/虚拟/映射/trigger 高亮，特殊字符与清空，三种自定义标签的原文/最新 label/键盘移动时 DOM 与搜索焦点，code 匹配无片段、数字和富标签原样、整行接管、多选值以及普通/映射折叠标签。最终重建产物又实测默认选择输出与 treeNodeLabelProp 展示、自定义虚拟同 key 更新。最终亮暗截图均已亲读；实测默认未选中行的高亮文字 16px、700 字重，亮色 4.9961:1、暗色 6.2664:1，均达到常规文字 4.5:1；这不等于所有选中/禁用/悬停状态或整组件对比度通过。最终 events=[]，空间已 finish。
- [x] 最终源码同一次关联回归 368/368（6.9 分钟，2 workers），包含本批完整专项 26 项、既有 TreeSelect/Tree 交互/视觉、Form 字段绑定、Transfer、Highlight 与首页 axe；日志 `/tmp/lotus-batch32-regression-final.log`。无跳过，未更新旧基线、提高超时或放宽像素阈值。先前因修正暗色对比度而停止的运行不计入此结果。
- [x] 八组最终真实生产文档 SSR 水合交互/axe/高亮对比度 153/153（1.6 分钟，2 workers），包含标签搜索、触发器搜索、完整标签搜索状态、展开控件、双击、稳定行、独立勾选及整行展开；pageerror 均为空，无跳过，日志 `/tmp/lotus-batch32-production.log`。示例 import/静态注册 key/Markdown 引用、inventory 与 Phase 4 已同步。App 相对 `/tmp/lotus-batch32-App.tsrx.before` 仅本批 import/挂载，用户及前批未提交内容均保留；git diff --check 通过。本批自启生产预览与开发服务已停止，未升级依赖、提交或推送。
- 当前边界：renderLabel 标签内容在参数变化时重新挂载；存活行稳定交互仍走 renderFullLabel。treeNodeFilterProp、函数过滤器原始非字符串目标值、远程搜索、搜索关闭时还原原始展开快照、triggerRender 搜索参数、空 Backspace 删除标签/自由文本、triggerTagWrap 完整消费、异步取消/同 key 加载竞态/卸载后结果、任意重排/新增祖先复用、完整 ARIA/roving、整组件对比度、原生输入法/200% 缩放与整页 Semi 文档/API 仍未全量验收。Semi 搜索中动态更新数据的过滤字段映射有上游路径不一致，不复制该不一致，不扩大历史 DoD。

## 第三十三批：TreeSelect 过滤字段消费链

- 新增 treeNodeFilterProp，默认 label；非 label 字段优先，否则使用 keyMaps.label。输入搜索、清空与搜索期间替换 treeData 采用同一字段解析。
- 保留共享 Tree 与 TreeSelect 现有过滤回调字符串第二参、原始节点第三参；明确与 Semi 运行时原值第二参的差异，不复制其数据更新路径遗漏映射的问题。
- [x] 完成真实示例、红绿交互/视觉、类型/Lint/消费方构建、相关单测与回归、生产 SSR 水合及 ego-browser 验收；不涉及 remote 或关闭恢复展开快照。

## 第三十三批验收记录（2026-12-02）

- [x] 核对 Semi TreeSelect 默认 treeNodeFilterProp='label'、输入字段解析以及 treeData 更新路径；输入默认字段使用 keyMaps.label，自定义字段优先，但上游更新路径没有同样映射。lotus 新增公开属性与单一 filterLabelOf，将派生搜索、输入搜索、dropdown 清除和 trigger 内部清词四处接线统一。搜索字段不改变树行标签、选中展示或选择值，保留 Foundation/共享 Tree 原有算法与过滤器字符串实参契约。
- [x] 初次测试筛选误用标题行首锚点，返回 No tests found，不算功能红测；修正筛选后普通/映射 code 搜索两项真实失败，均找不到显示目标，日志 `/tmp/lotus-batch33-red.log`。首次接线 13/14 通过，自定义示例的身份断言读取最新响应式数组，在数据更新与实体索引重建之间报错；同时首轮类型检查发现该示例对未知 children 值直接展开的 TS2488。示例改为 makeNode 时用 WeakSet 登记原始节点，过滤器不读取最新数据数组，仍验证原始引用、不接受浅拷贝；选择回调另断言最新标签。失败日志 `/tmp/lotus-batch33-specific.log`、`/tmp/lotus-batch33-types.log`。
- [x] 十二模式真实文档示例覆盖默认/映射/显式 label、独立 code/映射 code、虚拟、trigger、多选、函数过滤、内置/函数非字符串字段与整行 getter。最终交互/axe 15/15（28.3 秒），首次视觉基线 2/2（6.1 秒），两张图均已亲读；日志 `/tmp/lotus-batch33-specific-final.log`、`/tmp/lotus-batch33-baseline.log`。验证字面特殊字符/大小写、不 trim、清空与焦点、关闭重开、同 key 数据替换、最新选择值、filtered/searchWord，以及空词跳过自定义过滤、数字/null/缺失/对象的字符串实参。
- [x] 相关 Foundation 单测 127/127（10 文件，432ms），日志 `/tmp/lotus-batch33-unit.log`；Foundation 源码未改，无需重建 dist。最终 ripple/docs/playground 三处类型、源码 ESLint 零告警通过，日志 `/tmp/lotus-batch33-types-final.log`、`/tmp/lotus-batch33-lint-final.log`。docs client/server 构建 9.80/6.11 秒、playground 构建 10.03 秒均 exit 0，日志 `/tmp/lotus-batch33-docs-build.log`、`/tmp/lotus-batch33-playground-build.log`。仍报告 lottie-web 5.13.0 的 lottie.js:14422:33 eval、playground 主 chunk 4617.66 kB（gzip 1129.00 kB）告警，未抬预算或屏蔽。
- [x] ego-browser TaskSpace 48 真实生产验证所有十二模式的关键分支，包含非空词下更新后的命中节点/最新选择、默认映射与显式 label、数字和对象、不 trim、trigger 关闭清词与重开、多选可见方框点击通知一次。另先手动折叠父节点，再按 code 搜索，确认输入路径会自动展开命中祖先；清除后恢复全部节点并归还输入焦点。最初快照错误使用 CSS root、文本选择器未命中/跨触发器歧义，均查看同空间状态后改用语义 treeitem；原生 checkbox 为 1px 且 pointer-events:none，改点真实可见方框后 checked=true、change:["target"]，未 force 或合成点击。最终亮暗截图等待浮层入场结束后采集并亲读，events=[]，空间已 finish。
- [x] 最终源码同一次关联回归 385/385（7.5 分钟，2 workers），覆盖本批完整专项 17 项（15 交互/axe + 两张视觉比较），以及既有 TreeSelect/Tree、Form 字段绑定、Transfer、Highlight 与首页 axe；日志 `/tmp/lotus-batch33-regression.log`。无跳过，未更新旧基线、提高超时或放宽阈值。
- [x] 九组最终真实生产文档 SSR 水合交互/axe/高亮对比度 168/168（1.7 分钟，2 workers），覆盖过滤字段与既有八组 TreeSelect 专项，pageerror 均为空，无跳过；日志 `/tmp/lotus-batch33-production.log`。文档清理旧批次“尚未增加过滤字段/高亮/第三参”的过期说明，并真实执行 copy-doc-assets.mjs 同步；HTTP SSR 校验最终文案存在、实际十二个 section 均输出（初次宽泛属性计数包含展示源码的一处文本，改按实际 section 标签统计后为 12，不作为组件重复渲染）。静态 import/注册 key/Markdown 引用、inventory 与 Phase 4 已同步；既有文档标题未增删，本页与上游完整标题/API/demo 对齐仍保留边界。App 相对 `/tmp/lotus-batch33-App.tsrx.before` 仅新增本批 import/挂载，用户及前批内容均保留；git diff --check 通过。最终自启生产预览和开发服务已停止，未升级依赖、提交或推送。
- 当前边界：函数过滤器第二参仍为 String(字段值 ?? '')，不宣称对齐 Semi 原值实参；第三参保留 lotus 原始节点引用（Semi 建实体时为浅拷贝）。remote、关闭时还原原始展开快照、triggerRender 搜索参数、空 Backspace/自由文本、triggerTagWrap、异步取消/同 key 竞态、任意重排或新增祖先复用、完整 ARIA/整组件对比度/原生输入法/200% 缩放及整页 Semi 文档/API 仍未全量验收。axe 沿用 color-contrast 例外，不扩大历史 DoD。

## 实现说明与已知限制

- `.tsrx` 内值导出与类型导出分别声明：当前编译器会在混合 re-export 中残留 `type` 标记，类型检查不能替代消费方生产构建。
- 正式图标生成器统一输出 `aria-hidden="true"`，避免布尔形式在当前运行时被输出为空字符串；524 个既有生成文件仅同步这一处属性，四个新 SVG 与上游原文件一致。
- 独立示例暴露的基础交互问题一并修复：Button loading 时阻止默认表单提交；RadioGroup 使用 radiogroup 语义，方向键切换焦点并选择；Collapse 标题支持 Enter/Space，避免拦截内部交互元素的键盘事件。
- 附件删除使用 Upload 原始 UID 并调用 UploadApi.remove，遵守 beforeRemove 和底层队列状态；避免仅删除展示列表后被上传进度或成功回调重新加入。同名文件不再按名称合并标识。
- 文档页面采用静态 DEMO_COMPONENTS 映射，三个新示例的 import、注册 key 与 Markdown 引用同步维护。
- axe 验证沿用项目的 color-contrast 例外，不表示通过色彩对比度验收。真实浏览器检查三页生产示例及 200% 缩放下配置控件操作；缩放后的文档固定侧栏仍占用较大宽度，页面整体的窄屏布局不在本批调整范围。
- 生产构建仍报告 lottie-web 5.13.0 的表达式执行 eval，以及 playground 全组件入口超过 500 kB 的 chunk 告警；已定位来源，未提高预算或屏蔽告警。本批不调整 Lottie 执行方式或 playground 的整页架构。

## 第二批验收记录（2026-11-17）

- 同一次相关 Playwright 回归 236/236 通过（8.4 分钟，2 workers），覆盖九类输入控件、Tag、Button/FloatButton、新组合组件及全页 axe；随后 RTL 与无 value 数据项的专项 6/6 通过。最终源码另跑组合组件 + InputNumber 24/24 通过（53.1 秒，未更新快照），未扩大超时或重试。本批未重跑全量 E2E。
- locale 单元测试 4/4；locale/icons/ripple/docs/playground 五处类型检查通过；playground 生产构建及 docs client/server 构建通过。本批源码、语言包和示例 ESLint 零告警通过；E2E 文件按仓库配置不属于 ESLint 检查范围。
- 三页生产文档真实验证无缺失示例：InputGroup 动态尺寸/语言切换与编辑、SplitButtonGroup 动态首尾及预览操作、FloatButtonGroup 回调顺序/取消冒泡/角标/无值项均正常。三份首次视觉基线已经实际查看。
- 200% 采用页面 CSS zoom 实测，验证组合禁用后显式启用输入框仍可编辑，以及两类按钮的键盘/点击操作；本次浏览器缩放快捷键未生效，不能将该结果表述为原生浏览器缩放验收。文档固定侧栏在 200% 页面缩放下仍遮挡内容，已用无侧栏的 playground 真实示例另行核查组件，文档整体布局问题保留。
- 沿用已有 color-contrast 例外；构建仍报告 lottie-web 5.13.0 的 eval 与 playground 整页入口大 chunk，未屏蔽告警或抬高预算。

## 验收标准

- 四个源 SVG、四个生成组件和 barrel 导出完整；生成数量与源文件一致；单图标及全量构建验证按需引入，数量从实际 SVG 推导。
- 文档提供公共根入口的可运行示例，展示推理块、四类 Configure 控件和代码视图；相关 Props 与初始展开语义有明确说明。
- Playwright 在真实示例页面验证：按钮禁用/loading/事件属性透传、按钮式 Radio 受控更新、Select 选择、MCP 计数与列表更新、推理块折叠及内容更新、代码与 JSON 渲染，以及四图标 viewBox/currentColor。
- 组件包、icons、docs 和 playground 类型检查通过；消费方真实构建通过，避免仅导出类型而没有组件值。
- 组件清单恢复真实未完成项，清理已实现的 ResizeGroup、Steps nav、Calendar day/range、OverflowList scroll 旧限制；不将 React 与 Ripple 的 API 形式差异直接计为功能缺失。
