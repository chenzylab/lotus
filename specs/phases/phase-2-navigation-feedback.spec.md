# Phase 2 — 导航 + 反馈

> 依赖：Phase 1 已完成（Icon/Button/Typography 等基础组件可复用）。
> 组件清单见 `specs/component-inventory.md` 「Phase 2」小节。

## 目标

交付页面级导航组件（Tabs/Breadcrumb/Steps/Pagination/Anchor/BackTop/Navigation）与用户反馈组件（Banner/Notification/Toast/Popconfirm/Progress/Skeleton/Spin/Feedback）。这批组件的共同特点是**大量涉及焦点管理与瞬时状态（弹出/消失、进度变化）**，是 `a11y-audit` skill 中「焦点归还」「动画安全性」条款的主要落地对象。

## 范围

- **导航类**：Tabs/Breadcrumb/Steps/Pagination 是纯受控展示 + 简单状态；Anchor/BackTop 涉及滚动监听（Foundation 层需要抽象「滚动位置计算」为框架无关逻辑，Adapter 负责绑定真实 scroll 事件）；Navigation 是组合型容器（菜单 + 折叠 + 路由高亮），复杂度接近 Form。
- **Tree（导航基础版）**：本阶段只交付静态展示 + 基础展开/收起，不做拖拽排序、虚拟化、搜索高亮（这些留给 Phase 4 与 Table/Select 系列一起处理，因为都要复用同一套「大数据虚拟化」Foundation 能力，此处提前做等于返工）。
- **反馈类**：Toast/Notification 是全局单例式组件（需要一个类似 Semi `Toast.info()` 的命令式 API，同时保留声明式用法），这是本阶段唯一需要设计「非 Props 驱动」API 的组件，需要专门评估 Ripple 下如何实现命令式渲染（可能需要一个独立的挂载容器 + `RippleObject` 管理的队列状态）。
- **Feedback（2026-11-17 恢复遗漏）**：Semi 的用户反馈采集组件，支持文本、emoji、单选、多选及自定义内容，不是 Result 结果页。此前排期排除依据错误，现已完成新增交付：Foundation、五类内容、Popup/Modal、七类文档示例、locale、键盘/焦点、异步交互和两份视觉基线齐全；相关回归 75/75、最终样式专项 9/9、Foundation 1909/1909、locale 4/4、五处类型检查和两个生产构建通过。完整契约、验收与缩放/对比度限制见 `specs/cross-cutting/semi-2.105-alignment.spec.md`，进度见组件清单补齐小节。下方已勾选项仍保留原 15 项历史验收口径。
- **Popconfirm**：复用 Phase 3 才排期的 Popover 定位逻辑——**存在前向依赖**，实现时先抽取一个通用的「浮层定位」Foundation（`packages/foundation/base/popupPosition.ts`），本阶段和 Phase 3 共用，避免 Phase 3 重做。**自研实现，不依赖 Floating UI / Popper.js 等第三方定位库**（见 AGENTS.md「基础能力自研」条款）；可参考此类库公开的碰撞检测与自动翻转算法思路（可用空间计算、首选位置降级序列）重新实现。

2026-11-22 ToastFactory 多实例补齐：默认 Toast 与工厂实例独立管理配置、同 ID 消息、按父容器划分的 roots、计时器和销毁；保留单实例多容器扩展。真实双实例/默认实例示例及公开 API/类型同步，关联回归 29/29、生产交互 9/9、原队列单测 15/15、三处类型检查、两个消费方构建及源码 ESLint 通过。计时器真实计数、100 次重建、视觉及 Context/a11y 边界见 [Semi 2.105 对齐 SPEC 第十批](../cross-cutting/semi-2.105-alignment.spec.md#第十批验收记录2026-11-22)。下方单例容器描述保留原验收时的历史口径，当前工厂契约以上述补齐记录为准。

2026-11-27 Steps 单步配置与交互补齐：通过 items 提供单项 class/style、role/aria-label、鼠标/键盘回调和动态配置；三种变体均支持 Tab/Enter/Space、禁用语义及仅当前步 aria-current。单项回调先于组级，当前项不重复 change，受控暂停回写和非受控切换均实测。既有单测 9/9、最终关联回归 22/22、生产专项 15/15、三处类型检查、Foundation 与消费方构建和源码 Lint 通过。首次视觉、亮暗焦点对比度、声明式入口和其他保留边界见 [Semi 2.105 对齐 SPEC 第十三批](../cross-cutting/semi-2.105-alignment.spec.md#第十三批验收记录2026-11-27)。

2026-11-30 Breadcrumb 单项配置与导航外壳补齐：routes 支持单项 class/style、separator、noLink、onClick，renderItem 保留图标、链接、点击与当前页语义；独立计算当前页和物理末项，动态数据、回调顺序、origin 引用、原生键盘链接及 Tooltip 更新已实测。单测 20/20、定向四项覆盖率均 100%，最终关联回归 17/17、生产专项 9/9、三处类型检查、Foundation 与消费方构建和源码 Lint 通过。首次视觉、生产亮暗外观及声明式入口/a11y/缩放边界见 [Semi 2.105 对齐 SPEC 第十四批](../cross-cutting/semi-2.105-alignment.spec.md#第十四批验收记录2026-11-30)。

2026-11-30 Tree 第十六批图标补齐：默认节点实际消费 expandIcon 普通/函数内容，单项 icon 优先于全树默认图标；同 key 节点更新持续刷新图标/名称/回调数据，显式叶节点保留占位。新旧交互、视觉与首页 axe 最终 33/33，生产水合专项 12/12，既有单测 77/77，三处类型检查、消费方构建和源码 Lint 通过。定向语句覆盖率仅 81.81%，覆盖率命令因 85% 门槛失败，已明确记录；历史勾选不代表当前覆盖率或全部 DoD 达标。完整证据及整行自定义/选择事件/对比度/缩放等边界见 [Semi 2.105 对齐 SPEC 第十六批](../cross-cutting/semi-2.105-alignment.spec.md#第十六批验收记录2026-11-30)。

2026-11-30 Tree 第十七批选择事件补齐：单选重复点击保留选中、仅重发 onSelect；多选两关系先 onSelect 后 onChange。受控暂停回写保持外部值，初始化/同步遵循严格禁用隔离，多选 aria-selected 反映勾选态。Tree 81/81、定向语句覆盖率 86.59% 超过 85% 门槛，共享算法 Foundation 全量 1981/1981；最终关联回归 63/63、生产水合 13/13、三处类型检查、Foundation 与消费方构建及源码 Lint 通过。第十六批的覆盖率门槛债务已解除，其余未覆盖分支与整行自定义/a11y/缩放边界见 [Semi 2.105 对齐 SPEC 第十七批](../cross-cutting/semi-2.105-alignment.spec.md#第十七批验收记录2026-11-30)。

2026-11-30 Tree 第十八批整行点击展开接线：renderFullLabel 与默认行共用点击处理，click 模式先选择再展开；三种模式、独立开关、叶节点、禁用、受控与虚拟路径已验证。关联回归 74/74，最终生产专项 11 通过/1 跳过，Tree 既有单测 81/81、三处类型检查、消费方构建与源码 Lint 通过。自定义行更新重建 DOM 导致焦点丢失，已真实复现，失败断言保留为 test.fixme；只完成接线专项，不据此宣称完整自定义行/无障碍 DoD。证据与待办见 [Semi 2.105 对齐 SPEC 第十八批](../cross-cutting/semi-2.105-alignment.spec.md#第十八批验收记录2026-11-30)。

2026-11-30 Tree 第十九批稳定自定义行：静态组件边界和 getter 参数保留同次挂载内的 DOM、连续键盘焦点与未受控输入，同时更新节点数据和选择/勾选/展开状态；原焦点 fixme 已恢复为活动测试。关联 78/78、最终生产水合 15/15 无跳过、既有 Tree 单测 81/81，三处类型检查、消费方构建与源码 Lint 通过。生产亮/暗/窄屏外观已亲读；渲染回调单次挂载、JSX/track 内读取约定和卸载边界见 [Semi 2.105 对齐 SPEC 第十九批](../cross-cutting/semi-2.105-alignment.spec.md#第十九批验收记录2026-11-30)。本条解除第十八批焦点待办，不覆盖全量 a11y/整页对齐。

2026-11-30 Tree 第二十批自定义行自动拖拽接线：由库提供稳定布局宿主并复用默认行六个事件处理器，普通/虚拟路径真实鼠标拖拽、三个几何落点、悬停展开、禁用源、最新对象及结束清理已验证，消费方无需手工绑定拖拽事件。关联 93/93，最终生产水合 13/13、既有 Tree 单测 81/81，三处类型检查、消费方构建和源码 Lint 通过；两张首次视觉基线及生产亮暗外观已亲读。宿主 DOM/固定行高要求、键盘拖拽与其余边界见 [Semi 2.105 对齐 SPEC 第二十批](../cross-cutting/semi-2.105-alignment.spec.md#第二十批验收记录2026-11-30)。

2026-11-30 Tree 第二十一批完整展开控件：renderFullLabel.expandIcon 可直接渲染，与默认行共用默认/静态/函数图标、加载保护和叶占位；异步空结果转为叶，显式 isLeaf=false 保留展开入口。普通/虚拟、外部更新、DOM/焦点和默认行空加载对照通过，最终关联 108/108、生产水合 14/14 无跳过，既有 Tree 单测 81/81、三处类型检查、消费方客户端/服务端构建及源码 Lint 通过。首次基线与生产亮暗外观已亲读；静态图标事件、自定义行 ARIA/键盘及其余边界见 [Semi 2.105 对齐 SPEC 第二十一批](../cross-cutting/semi-2.105-alignment.spec.md#第二十一批验收记录2026-11-30)。

2026-11-30 Tree 第二十二批双击选择防抖：默认/自定义/虚拟行共用逐行 500ms 静默窗口，首次立即选择，后续点击延长窗口但不重复选择，无尾随调用；多选双击不再反向取消，双击回调先于展开。窗口恢复、同 key 更新、key 更换和两类键盘路径已验证，最终关联 123/123、生产水合 29/29 无跳过、既有 Tree 单测 81/81，三处类型检查、消费方构建与源码 Lint 通过。首次基线和生产亮暗外观已亲读；旧拖拽截图的 1px 裁剪差异通过独立 demo 挂载修复，未更新旧快照。完整验证、生产水合与边界见 [Semi 2.105 对齐 SPEC 第二十二批](../cross-cutting/semi-2.105-alignment.spec.md#第二十二批验收记录2026-11-30)。

2026-12-01 Tree 第二十三批自定义行搜索参数：renderFullLabel 的 filtered 表示节点自身命中、searchWord 表示当前输入，普通/虚拟路径通过 Tracked 与稳定 getter 持续更新。五模式的切词/清空、同 key 更新/失去命中、存活 DOM/备注及最新节点选择已验证，最终关联 141/141、生产水合 16/16 无跳过、既有 Tree 单测 81/81，三处类型检查、消费方构建及源码 Lint 通过。两张首次基线与生产亮暗外观已亲读；源码核对关闭单项 class/style 消费链误判，未新增对应 API。响应式读取、卸载及 a11y 等边界见 [Semi 2.105 对齐 SPEC 第二十三批](../cross-cutting/semi-2.105-alignment.spec.md#第二十三批验收记录2026-12-01)，不据专项宣称 Tree 全部 DoD。

2026-12-01 Tree 第二十四批自定义行独立勾选：onCheck 在允许操作时停止冒泡，避免嵌套勾选再次触发行 onClick；支持 MouseEvent | KeyboardEvent，独立勾选不展开节点、不进入或占用双击选择窗口。普通/虚拟的点击/键盘、焦点/备注、同 key 最新对象、受控回写和禁用均已验证，最终关联 159/159、生产水合 16/16 无跳过、既有 Tree 单测 81/81，三处类型检查、消费方构建及源码 Lint 通过。两张首次基线和生产亮暗外观已亲读；调用方键盘 preventDefault、完整自定义行 a11y 与 TreeSelect 独立实现的同类待办见 [Semi 2.105 对齐 SPEC 第二十四批](../cross-cutting/semi-2.105-alignment.spec.md#第二十四批验收记录2026-12-01)，不据专项宣称全部 DoD。

## 依赖 Skill

`component-authoring`、`foundation-authoring`、`a11y-audit`（焦点管理、动画闪烁频率）、`perf-baseline`（Toast/Notification 高频调用场景下的内存泄漏，参照 Semi Performance 文章中 WeakRef 事件委托的思路）、`testing`

## 验收标准

- [x] 清单文件中 Phase 2 全部条目勾选，满足 DoD——核实 `specs/component-inventory.md` Phase 2 小节全部 15 个组件均已勾选（Tabs/Breadcrumb/Steps/Pagination/Anchor/BackTop/Navigation/Tree/Banner/Notification/Toast/Popconfirm/Progress/Skeleton/Spin）
- [x] Toast/Notification 同时支持命令式 API（`toast.success('message')`）与组件卸载后自动清理定时器（无内存泄漏，需要 Playwright 测试重复挂载/卸载 100 次后无残留 DOM 节点或监听器）——核实两者采用单例懒挂载容器设计（`ensureMounted()` 只在首次调用时创建 div，后续 `open()` 复用同一容器），"挂载/卸载"的真实含义是 `destroyAll()` 卸载单例容器+下次 `open()` 重新走 `ensureMounted` 创建新容器，不是每次调用都新建/销毁一个容器；新增测试循环 100 次"触发+destroyAll"验证每次循环后 DOM 干净、挂载容器不累积，且循环后再次调用仍能正常工作（排除"表面 count 为 0 但底层状态已损坏"的假阳性）
- [x] Anchor/BackTop 的滚动监听逻辑在 Foundation 层可单测（mock 一个满足 `Adapter` 接口的假宿主，不依赖真实 DOM `scroll` 事件）——核实两者均有独立 `foundation.test.ts`：Anchor 的 `flattenLinks`/`resolveActiveLink` 是纯数据结构测试；BackTop 的 `handleScroll`/`handleClick` 接收数值做判断，不依赖真实 `scroll` 事件，纯文档滞后未勾选
- [x] 所有可关闭的浮层类组件（Popconfirm/Notification 等）关闭后焦点归还到触发元素，Playwright 用例验证 `document.activeElement`——Popconfirm 已有对应 e2e 测试（`toBeFocused` 验证）；核对 Semi 一手来源确认 Notification 完全不做任何焦点操作（`grep focus()` 零命中），这类非模态通知本就不该抢焦点（ARIA `role="alert"`/`role="status"` 的既定语义），"焦点归还"这个概念对它不适用，不是遗漏
- [x] 进度类动画（Progress/Skeleton loading 态）使用 CSS 动画实现，不使用 JS `requestAnimationFrame` 手动计算（除非有精确到帧的交互需求），并且闪烁频率 < 3 次/秒——核实 Skeleton loading 态本就用 `@keyframes` 纯 CSS 实现，符合要求；但 Progress 组件曾用自研 `animateValue`（内部基于 `requestAnimationFrame`）逐帧计算 `displayPercent` 中间态，是真实违反本条要求的缺陷。核对 Semi 一手来源（`progress.scss` 只有 `transition: width`/`transition: stroke-dashoffset`，没有任何 JS 帧驱动逻辑）确认纯 CSS 方案是标准做法，已重构：`displayPercent` 直接等于 `percent` 本身（不再是可变插值中间态），数值变化的视觉过渡改由 `.lotus-progress-track-inner` 的 `width`/`height` transition 与 `.lotus-progress-circle-ring-inner` 的 `stroke-dashoffset` transition 驱动；新增 `motion={false}` 时通过 `.lotus-progress-no-motion` 类将上述 transition 的 `transition-duration` 置零来禁用动画。新增 e2e 用例验证 transition 属性真实生效（真机验证：`motion=true` 时宽度从旧值渐进过渡到新值，`motion=false` 时 50ms 内已到达目标值无渐变过程）
- [x] 抽取的通用浮层定位 Foundation（`popupPosition.ts`）有独立 Vitest 单测，覆盖视口边缘碰撞检测（弹层超出视口时自动翻转方向）——核实实际文件名是 `packages/foundation/src/base/floating-position.ts`（spec 范围章节记录过改名为 `floating-position.ts`，这条验收标准本身遗留了旧文件名，纯文档滞后未同步），`floating-position.test.ts` 的 `autoAdjustOverflow 溢出翻转` 测试块 5 条用例覆盖上/下/左/右四个方向的溢出翻转、双向空间都不足时保留首选方向、`autoAdjustOverflow=false` 时不翻转，共 9 条测试全部通过
