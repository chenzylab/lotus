# Phase 4 — 复杂数据录入与展示

> 依赖：Phase 3 已完成（浮层定位 Foundation 可复用于 Select/Cascader/DatePicker 等下拉面板）。
> 组件清单见 `specs/component-inventory.md` 「Phase 4」小节。这是全项目技术难度最高、`perf-baseline` skill 使用最密集的阶段。

## 目标

交付大数据量、高交互复杂度的组件：Select/Cascader/TreeSelect/AutoComplete/Table，以及独立的复杂输入控件 DatePicker/TimePicker/Slider/Rating/ColorPicker/Transfer/Upload/TagInput/PinCode。

## 范围

- **虚拟化基础设施先行**：Select/Cascader/TreeSelect/Table 共享同一套「虚拟滚动」Foundation（`packages/foundation/base/virtualList.ts`），必须先实现并单测这一层，再开始四个组件各自的 Adapter，避免四份重复实现。**自研实现，不依赖 `react-window`/`@tanstack/virtual` 等第三方虚拟化库作为运行时依赖**（见 AGENTS.md「基础能力自研」条款）；可阅读此类库的公开算法思路（可见区间计算、动态高度测量与缓存、滚动锚定防抖）作为设计参考，并参照 `specs/references/semi-design-articles.md` Performance 一节的拍平数据结构 + HashMap 映射思路重新实现。
- **Select/Cascader/TreeSelect/AutoComplete**：共用浮层定位（来自 Phase 3）+ 虚拟化列表（本阶段新增）。级联/树形选择的核心难度在「已选值与树节点展开状态的双向同步」，应完全在 Foundation 层实现并单测，不依赖真实渲染验证。
- **Table**：本项目复杂度最高的组件，涵盖排序、筛选、固定列、树形数据、虚拟化。建议拆成多个子 SPEC 或至少在实现顺序上分「基础表格 → 排序筛选 → 固定列 → 树形数据 → 虚拟化」五个里程碑，每个里程碑单独验证再叠加下一个，不要一次性实现。
- **DatePicker/TimePicker**：复用 Phase 3 Calendar 的日期计算 Foundation。
- **Slider/Rating/ColorPicker**：数值型输入，重点是拖拽手势的 Foundation 抽象（指针位置 → 数值的纯函数转换），沉淀为可复用的 `packages/foundation/base/dragTracker.ts`（自研，可参考 `interact.js` 等库的指针事件归一化/边界约束思路，不引入其作为依赖），与键盘方向键操作的等价支持。
- **Transfer/Upload/TagInput/PinCode**：中等复杂度，Upload 需要额外处理文件类型/大小校验、上传进度、断点续传（若要求）等异步状态机。

## TreeSelect 专项进度（2026-12-01，Semi 2.105 第二十五批）

- [x] 独立 TreeSelectNodeItem 的 renderFullLabel.onCheck 补齐事件冒泡隔离与 MouseEvent | KeyboardEvent 类型，同步旧 playground 的真实事件转发；普通/虚拟、级联/独立勾选、受控暂停回写、键盘、禁用和面板 axe 专项 12/12，既有 TreeSelect/Tree Foundation 单测 108/108，三处类型、源码 Lint 与两个消费方生产构建通过。关联回归 82/82，随后细化浮层入场等待后的最终专项含视觉 14/14、生产水合 12/12；两张首次基线及生产亮暗截图已亲读。表单截图隔离与生产首轮失败的完整证据见 `../cross-cutting/semi-2.105-alignment.spec.md` 第二十五批验收记录。
- 本批仅解除独立勾选的重复切换缺口，不增加多选 onSelect。自定义行仍重新求值，节点容器未重构，DOM/未受控输入/连续焦点保留、完整展开控件/搜索参数/整行展开接线及完整无障碍仍保留边界，不据历史 Phase 勾选宣称全部 DoD 已达标。

## TreeSelect 专项进度（2026-12-01，Semi 2.105 第二十六批）

- [x] 自定义行 onClick 在 click 模式下复用默认行先选择后展开路径，八模式真实示例覆盖普通/虚拟、false/doubleClick 单击不展开、多选独立勾选、受控候选、懒加载及单选关闭重开。最终关联 100/100、生产水合 16/16，既有 TreeSelect/Tree 单测 108/108、三处类型、源码 Lint、两个消费方生产构建通过；两张首次基线与生产亮暗截图已亲读。红测、禁用节点真实指针验证及告警证据见 `../cross-cutting/semi-2.105-alignment.spec.md` 第二十六批验收记录。
- 本批解除 click 模式整行展开接线待办；自定义行稳定渲染、节点数据容器、完整 expandIcon、双击完整事件/选择防抖、加载保护、搜索参数及完整无障碍仍独立处理，不宣称整组件全部 DoD。

## TreeSelect 专项进度（2026-12-01，Semi 2.105 第二十七批）

- [x] 自定义行采用稳定组件边界与 level/className/data/checkStatus getter，普通/虚拟路径同步节点容器；存活行的备注、DOM 身份、连续键盘焦点、同 key 最新对象、三态/受控回写、层级及卸载边界已验证。最终关联 131/131、生产水合 42/42，相关 Foundation 单测 108/108，三处类型、源码 Lint 及两个消费方构建通过；两张首次基线和生产亮暗截图已亲读，ego 事件为空。
- key 更换、折叠/过滤移除、虚拟滚出、面板卸载不保留行内状态；新增祖先且改变可见 key 序列时的复用、任意重排焦点未保证。双击完整接线/选择防抖、完整 expandIcon、搜索/加载保护和完整无障碍仍保留。失败与层级用例范围的证据见 `../cross-cutting/semi-2.105-alignment.spec.md` 第二十七批验收记录，不扩大历史 DoD 口径。

## TreeSelect 专项进度（2026-12-01，Semi 2.105 第二十八批）

- [x] renderFullLabel 新增 onDoubleClick 并与默认行共用双击处理；doubleClick 模式首击立即选择，后续点击延长逐行 500ms 静默窗口，无尾随通知。普通/虚拟/默认、false/click、多选/受控/懒加载、同 key 最新对象、换 key、键盘分路和独立 onCheck/onExpand 已验证。最终同一次关联回归 167/167（含两张新视觉比较），生产四组交互/axe 61/61，无跳过；相关单测 108/108、三处类型、源码 Lint 及两个消费方构建通过，ego 生产亮暗截图已亲读、events=[]。
- 首次导航与截图收尾曾超时，最终关联通过但根因未定；构建实报 docs client/server 7分34秒/17分24秒、playground 17分25秒，异常耗时及原有 eval/chunk/插件告警保留。双击示例统一 clickToHide=false；默认单选首击关闭面板、完整 expandIcon、加载保护/异步空叶判定、搜索参数、行卸载/重排与完整无障碍仍保留边界。完整证据见 `../cross-cutting/semi-2.105-alignment.spec.md` 第二十八批验收记录，不据此扩大历史 DoD。

## TreeSelect 专项进度（2026-12-01，Semi 2.105 第二十九批）

- [x] 自定义行与默认行共用完整 expandIcon 控件，覆盖默认/静态/函数图标、loading 优先级及叶占位；公共展开入口保护加载中重复操作，成功空结果转叶、显式 false 保留非叶、明确叶不加载、失败可重试。十二模式示例验证普通/虚拟、受控、映射字段、同 key 备注/DOM/焦点、最新标签及原生键盘。关联回归 207/207；随后函数示例改为 20px 加减按钮，最终完整专项 25/25（含两张视觉比较），最终构建的五组生产水合交互/axe 84/84，无跳过。相关单测 108/108，三处类型、源码 Lint、docs client/server 与 playground 构建通过。
- 两张首次基线及生产亮色/最终暗色截图已亲读；ego 最终事件含正常导航/网络事件，异常及请求失败标记为 0，空间已 finish，自启服务已停止。旋转 spinner 点击目标、静态文字跨行拦截及函数示例文字换行的修复证据见 `../cross-cutting/semi-2.105-alignment.spec.md` 第二十九批。保留 eval/chunk/插件耗时告警；异步取消、同 key 加载竞态/卸载后结果、任意重排/新增祖先复用、搜索参数、默认 span 独立键盘入口、完整无障碍与整页文档/API 仍未验收，不扩大历史 DoD。

## TreeSelect 专项进度（2026-12-01，Semi 2.105 第三十批）

- [x] 自定义行补齐 filtered/searchWord 响应式 getter，普通/虚拟路径分别传递容器；六模式验证直接命中与可见祖先/后代、搜索切换/清空、映射字段、自定义匹配、同 key 备注/DOM/焦点及独立勾选。非空搜索 axe 发现的清除 span 语义问题已改为原生按钮，Enter 清除并归还搜索输入焦点。最终同一次关联 310/310（5.8 分钟，含本批完整专项 25 项及两张视觉比较），相关 Foundation 单测 108/108、三处类型检查、源码 Lint 和两个消费方构建通过。
- 首次基线与生产亮暗截图已亲读，ego 六模式真实交互通过、events=[]，空间已 finish。六组生产 SSR 水合交互/axe 107/107，无跳过，自启服务已停止；失败修复与告警证据见 `../cross-cutting/semi-2.105-alignment.spec.md` 第三十批。searchPosition='trigger' 实际输入尚未接线、默认标签高亮/renderLabel 第三参、远程搜索/过滤字段、异步取消/加载竞态、任意重排/新增祖先复用、完整无障碍和整页文档/API 仍保留边界，不扩大历史 DoD。

## TreeSelect 专项进度（2026-12-02，Semi 2.105 第三十一批）

- [x] 补齐 searchPosition='trigger' 实际原生输入，覆盖单选/多选、受控暂停回写、虚拟化、禁用、自定义/隐藏搜索及自动聚焦。输入点击保持打开、导航键避免重复处理、左右键/空格保留编辑；多选选后清词保留焦点，单选保持打开时保留词，外点/Escape/选择关闭统一清理。稳定自定义搜索框通过 getter 保留 DOM/连续焦点，默认多选 Checkbox 关联节点标签修复可访问名称。
- 最终交互/axe 22/22、首次视觉基线 2/2、相关 Foundation 单测 108/108，三处类型检查、源码 Lint 和两个消费方构建通过；两张首次基线与生产亮暗截图已亲读，ego 真实交互通过、events=[]、空间已 finish。最终关联回归 334/334（6.8 分钟，含本批完整专项 24 项），七组生产 SSR 水合交互/axe 129/129（1.3 分钟），均无跳过，自启服务已停止；完整红绿/失败修复证据见 `../cross-cutting/semi-2.105-alignment.spec.md` 第三十一批。
- 解除默认触发器输入接线待办。保留 triggerRender 搜索参数、空 Backspace 删除标签/自由文本、triggerTagWrap 完整消费、关闭还原原始展开快照、默认标签高亮/renderLabel 第三参、remote/treeNodeFilterProp、异步取消/加载竞态、任意重排/新增祖先复用、完整 ARIA/对比度/原生输入法/200% 缩放及整页文档/API 边界。多选清词立即恢复完整列表与 Semi 过滤缓存有差异；保留 eval/chunk/插件告警，不扩大历史 DoD。

## TreeSelect 专项进度（2026-12-02，Semi 2.105 第三十二批）

- [x] renderLabel 第三参传当前搜索原文，第一参使用映射后的树行 label；默认字符串、自身命中、非空搜索时复用 Highlight 进行大小写不敏感的全部字面匹配。数字/富标签原样，自定义标签/整行优先。默认单选、多选标签及折叠气泡采用 keyMaps.label 优先、否则 treeNodeLabelProp 的展示字段，选择值不变。
- 完整专项 26/26（24 交互/axe/亮暗高亮对比度 + 两张视觉比较），相关 Foundation 单测 127/127、三处类型、源码 Lint 和最终两个消费方构建通过；首次基线与最终生产亮暗截图已亲读。首版暗色高亮 4.2433:1 经实测发现后改用既有 link token，最终亮/暗 4.9961/6.2664:1；没有改变全局 token 或放宽阈值。ego 真实交互通过、events=[]、空间已 finish。最终源码关联回归 368/368（6.9 分钟），八组生产 SSR 水合交互/axe/高亮对比度 153/153（1.6 分钟），均无跳过，自启服务已停止；完整证据见 `../cross-cutting/semi-2.105-alignment.spec.md` 第三十二批。
- 解除默认标签高亮/renderLabel 第三参待办；普通标签的字符串参数变化会重挂载其内容，存活行稳定交互仍走 renderFullLabel getter。函数过滤器非字符串目标值、remote/treeNodeFilterProp、搜索展开恢复、triggerRender 搜索参数、空 Backspace/自由文本、triggerTagWrap、异步竞态、任意重排复用、完整 ARIA/整组件对比度/原生输入法/200% 缩放和整页文档/API 仍保留边界。保留 eval/chunk/插件告警，不扩大历史 DoD。

## TreeSelect 专项进度（2026-12-02，Semi 2.105 第三十三批）

- [x] treeNodeFilterProp 默认 label，映射 label 与独立字段优先级一致，输入/清空/搜索中替换 treeData 共用解析。真实示例覆盖十二模式；自定义过滤器继续使用字符串第二参、原始节点引用第三参，明确与 Semi 原值实参及其数据更新映射不一致的差异。最终专项 17/17（15 交互/axe + 两张视觉比较），相关单测 127/127、三处类型、源码 Lint 和两个消费方构建通过；最终关联 385/385（7.5 分钟），九组生产 SSR 水合 168/168（1.7 分钟），均无跳过。
- 首次基线与最终生产亮暗截图已亲读，ego 十二模式关键分支、手动折叠后按 code 自动展开祖先及清除焦点均已验证，events=[]、空间已 finish；失败与修复记录见 `../cross-cutting/semi-2.105-alignment.spec.md` 第三十三批。用户及前批未提交内容保留，自启服务已停止；保留 eval/chunk 告警，未改 Foundation 源码或依赖。
- remote、展开快照恢复、triggerRender 搜索参数、空 Backspace/自由文本、triggerTagWrap、异步竞态、任意重排/新增祖先复用、完整 ARIA/整组件对比度/原生输入法/200% 缩放及整页 Semi 文档/API 仍保留边界，不扩大历史 DoD。

## 依赖 Skill

`component-authoring`、`foundation-authoring`、`perf-baseline`（本阶段每个虚拟化组件必须建立基线，不可省略）、`a11y-audit`（拖拽类组件的键盘等价操作是常见遗漏点）、`i18n-locale`（DatePicker/TimePicker 的格式化）、`testing`

## 验收标准

- [x] 清单文件中 Phase 4 全部条目勾选，满足 DoD——`specs/component-inventory.md` Phase 4 小节 14 个组件全部 `[x]`，Table 记录同步更新固定列已补齐的最新状态（原记录称"本次不需要处理固定列共存"，已核实并修正为固定列功能真实落地）
- [x] `virtualList.ts` Foundation 有独立 Vitest 单测（滚动位置 → 可见区间计算），且 Select/Cascader/TreeSelect/Table 四者（以及 Transfer，共 5 者）的虚拟化代码确认复用同一实现（非各自复制，`grep calcVirtualRange` 验证）——**「条目高度不固定场景」这条按当前架构不适用，如实修正**：`base/virtual-list.ts` 的实现从一开始就明确设计为固定行高（源码注释：对齐 Semi react-window `FixedSizeList` 与 chenzy.design 参考实现两方都验证过的合理最小范围），`itemHeight` 是单一数值而非按项取值的函数，本质上不支持"条目高度不固定"这个场景；Table 虚拟化同样限定"仅在无 `expandedRowRender`（展开行任意高度，与固定行高假设冲突）时生效"，是同一个架构决策的延伸。这条验收标准的字面要求与既定设计相悖，不应勉强造一个测不出来的测试，故如实记录为"不适用"而非留空
- [x] Select/Cascader/TreeSelect 均建立性能基线记录（参照 `specs/cross-cutting/perf-baseline.spec.md` 的记录格式），至少覆盖 1 万节点规模下的面板打开、搜索输入两个场景，INP 数据留痕——核实过程中发现 Select 组件本身缺少 Semi 对齐的 `filter` 搜索能力（`filterOption`/`onSearch`/`searchPosition` 均不存在），已按一手来源（`semi-foundation/select/foundation.ts`）补齐 `filter`/`searchPosition`（trigger/dropdown 两态）/`searchPlaceholder`/`onSearch`，Foundation 单测 + e2e + 文档站 demo + ego-browser 真机验证齐全后再测性能，三者 1 万节点面板打开/搜索响应均在 11~18ms 区间，远低于 200ms 合格线，详见 `specs/cross-cutting/perf-baseline-records.md`
- [x] Table 按里程碑逐项验收，每个里程碑（基础/排序筛选/固定列/树形/虚拟化）有独立的验收记录，不允许「表格能跑」就笼统视为完成——独立记录见本文件末尾「Table 里程碑验收记录」一节；核实过程中发现「固定列」里程碑此前是**真实的功能缺口而非文档滞后**：`column.fixed` prop 声明了但从未被消费成任何 `position: sticky` 样式，对应的 e2e 测试标题叫"固定列：左右固定列渲染 sticky 定位样式"但实际只断言了表头文字——这正是这条验收标准要求的「不允许表格能跑就笼统视为完成」所针对的问题类型，已按 Semi 一手来源（`semi-foundation/table/utils.ts` 的 `arrayAdd` 累加偏移量算法）补齐实现并修正测试
- [x] Select/Cascader/TreeSelect 的已选值与展开状态同步逻辑，有测试覆盖至少「异步加载子节点后自动展开」「批量选中父节点级联选中/取消子节点」两个场景——核实后澄清：「异步加载后自动展开」这段编排逻辑（`loadData().then()` 里连续调用 `handleLoadEnd`+`handleExpand`）本身写在 Cascader/TreeSelect 的 Adapter 层（`index.tsrx`），不是 Foundation 纯函数，不适合硬造一个 Foundation 方法只为满足"要有 Foundation 单测"的字面要求；`handleExpand`/`handleLoadStart`/`handleLoadEnd` 各自已有独立 Foundation 单测，组合行为由现有 e2e「懒加载」用例间接但确凿验证（断言子节点在加载完成后确实可见/新增列，这依赖 `expandedKeys` 门控，若未自动展开断不会渲染）。「级联选中/取消」此前只覆盖了勾选方向（父→子）和叶子节点自身取消，缺失"取消勾选父节点后子孙同步取消"这一半，已在 Cascader/TreeSelect 两个 Foundation 补齐对应单测
- [x] Slider/Rating/ColorPicker 均可通过键盘方向键完成等价于拖拽的操作，Playwright 用例覆盖——核实发现三者核心方向键此前均已有基础覆盖，但存在维度缺口：ColorPicker 只测过 SV 面板/色相条的单方向，缺 SV 垂直轴（ArrowUp/ArrowDown）与透明度滑条；Slider 缺 PageUp/PageDown、range 模式双手柄键盘操作、vertical 模式键盘语义（三者 Foundation 层均已有单测，只是 e2e 未覆盖）；Rating 缺 allowHalf 开启时键盘按 0.5 步进（此前只测过鼠标点击半星）。已逐项补齐 e2e 用例
- [x] Upload 的异步状态机（选择文件/上传中/成功/失败/取消）有 Foundation 单测，覆盖并发多文件上传时单个文件失败不影响其他文件的场景——`handleProgress`/`handleSuccess`/`handleError` 均按 `uid` 定位单项、`[...fileList]` 浅拷贝替换，设计上天然隔离，新增测试显式断言三个并发文件中一个失败/一个进度更新/一个成功互不干扰
- [x] DatePicker/TimePicker 的日期/时间格式化输出符合当前 locale（`@lotus/locale`），有至少两种 locale 的对比测试——`@lotus/locale` 目前恰好支持 zh-CN/en-US 两种，e2e 新增测试验证 `monthText` 格式差异（"2026年 8月" vs "Aug 2026"，顺序都不同，非简单翻译）、星期文案（周日 vs Sun）、TimePicker 小时选项单位后缀（"01时" vs "01"）三处真实格式化差异点，加在 `e2e/other/config-provider.spec.ts` 已有的 locale 切换专题测试组里；playground 的 ConfigProvider locale demo 区块顺带补充 DatePicker/TimePicker 两个组件（`use12Hours` 开启验证 AM/PM 列渲染，但发现 AM/PM 缩写两种 locale 恰好相同不能证明切换生效，改用小时单位后缀这个真实差异点断言）

## AutoComplete 第十五批补齐记录（2026-11-30）

- [x] 对照 Semi 真实 data→Option 消费链补齐单项 class/style、候选替换后的有效焦点、长列表及重开已选项滚动、选择关闭通知；保留自由文本、自定义回填、禁用跳过与 raw 身份。列表补充独立中英文名称和键盘入口，locale 动态切换保留节点。
- [x] Foundation 46/46（语句/函数/行 100%、分支 97.36%），locale 4/4；最终新旧交互、三张视觉基线及首页 axe 合计 29/29，生产水合专项 12/12；四处类型检查、源码 Lint、Foundation/locale 构建和两个消费方生产构建通过，ego-browser 亮暗外观与交互已实测。
- 本批具体契约、失败修复与保留边界见 `specs/cross-cutting/semi-2.105-alignment.spec.md` 第十五批验收记录。没有新增静态 Option、整项 renderOptionItem、虚拟化或性能基线；完整 combobox 关联、对比度及原生 200% 缩放未在本批验收，不据此扩大 Phase 历史完成口径。

## Table 里程碑验收记录

> 逐里程碑独立记录，每条列出：Foundation 纯函数模块 + 单测数量、组件层消费点、e2e 验证、已知限制。核实日期 2026-08-29，对应 `e2e/show/table.spec.ts` 全量 11/11 通过。

### 里程碑 1 — 基础表格

- **Foundation**：`table-data.ts`（`flattenLeafColumns`/`getHeaderRowCount`/`buildHeaderRows`/`getCellValue`/多级表头摊平），14 条单测（`table-data.test.ts`）。
- **组件层**：`packages/ripple/src/show/table/index.tsrx` 渲染 `<thead>`/`<tbody>`，多级表头用 `buildHeaderRows` 把 `columns.children` 摊平成行×格网格，叶子列 `rowSpan` 补齐到表头总行数。
- **e2e**：`基础用法：渲染表头与行数据`（1 条）。
- **已知限制**：无。

### 里程碑 2 — 排序筛选

- **Foundation**：`sort.ts`（8 条单测）+ `filter.ts`（8 条单测），均为纯函数，不依赖 DOM。
- **组件层**：表头点击触发 `handleSortClick`，筛选走 Popover 下拉菜单 + 草稿态（`draftFilterValues`）确认/重置两段式交互。
- **e2e**：`排序：点击表头按年龄升序/降序切换`、`筛选：勾选城市筛选后只展示匹配行`（2 条）。
- **已知限制**：无。

### 里程碑 3 — 固定列

- **Foundation**：`fixed-column.ts`（`calcFixedOffsets`/`hasFixedColumns`，7 条单测），移植自 Semi `getCellWidths`/`arrayAdd` 的累加偏移量算法思路——固定列效果是手动写内联 `style.left`/`style.right`（不是纯 CSS `position: sticky` 一步到位），偏移量是"同侧固定列的实测宽度累加"。
- **组件层**：**2026-08-29 之前是死代码**——Foundation 模块存在且有单测，但从未被 `index.tsrx` 引用/消费，`column.fixed` 声明了却不产生任何视觉效果。本次补齐：`<thead>` 挂 ref 测量 `<th>` 实际渲染宽度（不用声明的 `column.width`，因为真实宽度可能因 padding/内容溢出/用户拖拽调整而不同）→ `calcFixedOffsets` 算出每列偏移 → `<th>`/`<td>` 按偏移写 `position: sticky` + `left`/`right` + 分界阴影 class（对齐 Semi 的 `isLastLeftFixed`/`isFirstFixedRight` 语义，固定列组的边界列加阴影区分视觉分界）。
- **e2e**：`固定列：左右固定列真实生效`（1 条，2026-08-29 改写——此前的同名测试只断言表头文字，未验证任何 sticky 定位样式，`--repeat-each=8` 8/8 稳定通过）。
- **已知限制**：多级表头场景下，`fixed` 的固定语义按叶子列生效（父级表头单元格本身不单独设置 sticky，样式表现为跟随其下叶子列的定位而非独立层级）；列宽调整（`resize-column.ts` 的拖拽改宽）与固定列偏移量重算已通过 `effect` 依赖 `state.columnWidths` 联动，但暂无专门 e2e 覆盖"拖拽改宽后固定列偏移量是否重算正确"这一组合场景，留作后续需要时补充。

### 里程碑 4 — 树形数据

- **Foundation**：行选择的父子级联复用 Tree 组件已验证的 check-cascade 算法（`buildKeyEntities`/`calcCheckedKeys`），不重新发明；`expand.ts`（7 条单测）管理展开态；`flatRows` 摊平树形展开态为定长数组（与 TreeSelect 的 `flatNodes` 同一模式）。
- **组件层**：`showExpandColumn` 门控展开列渲染，展开态存于 `state.expandedRowKeys`。
- **e2e**：`树形数据：展开父节点显示子节点，勾选父节点级联勾选子节点`（1 条）。
- **已知限制**：无。

### 里程碑 5 — 虚拟化

- **Foundation**：复用跨组件共享的 `base/virtual-list.ts`（`calcVirtualRange`，与 Select/Cascader/TreeSelect/Transfer 共 5 者同一实现，非各自复制）。
- **组件层**：仅在同时声明 `scroll.y`（固定容器高度）且没有 `expandedRowRender`（展开行内容任意高度，与固定行高假设冲突）时生效；HTML `<table>` 的 `<tbody>` 不能像 Select/TreeSelect 那样嵌一层 `translateY` 容器，改用两个高度分别为 `offsetY`/剩余总高度的占位 `<tr>` 撑开滚动条长度；单行渲染抽出 `TableRow` 子组件供虚拟化/非虚拟化两条路径共用。
- **e2e**：`virtualize：1万行数据只渲染可见区间，滚动后动态切换渲染内容，勾选状态不受虚拟化裁剪影响`（1 条，验证勾选态存于 `state.selectedRowKeys` 全量 key 集合、不因虚拟化裁剪丢失）。
- **已知限制**：与固定列可以共存（虚拟化和固定列共享同一套 `fixedCellStyle`/`fixedCellClass` 调用路径，`table.spec.ts` 全量回归已覆盖两者共存不冲突），但暂无单独构造"虚拟化 + 固定列同时启用 + 1 万行"规模的性能基线测试，若后续该组合场景成为高频用法应补充。

其余测试（`分页`/`展开行`/`空数据`/`loading 态`，各 1 条）覆盖表格的通用状态而非某个特定里程碑，不单独立项。
