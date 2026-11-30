# Phase 3 — 数据展示

> 依赖：Phase 2 已完成（复用 Popconfirm 阶段抽取的浮层定位 Foundation）。
> 组件清单见 `specs/component-inventory.md` 「Phase 3」小节，是 6 个阶段中组件数量最多的一批（23 项）。

## 目标

交付内容展示类组件。这批组件多数是纯展示/低状态复杂度（Avatar/Badge/Card/Tag/Empty/Descriptions/Highlight），但包含三个高复杂度组件——**Dropdown/Popover/Tooltip（浮层三兄弟）**、**Modal/SideSheet（模态容器二兄弟）**、**Carousel/Calendar（独立复杂交互）**——需要重点投入。

## 范围

- **浮层三兄弟（Dropdown/Popover/Tooltip）**：共用 Phase 2 抽取的 `popupPosition.ts` Foundation，本阶段只需在此基础上做 Adapter 层封装 + 各自的触发方式差异（hover/click/focus）。三者应共享同一个 `packages/foundation/base/trigger.ts`（参考 Semi 源码里 `trigger` 作为独立内部模块的设计，见 `semi-porting` skill 的参考对象）。
- **模态容器二兄弟（Modal/SideSheet）**：需要处理焦点陷阱（focus trap，Tab 循环不能跳出模态）、滚动锁定（body scroll lock）、Esc 关闭、遮罩点击关闭。这是本阶段 a11y 要求最高的组件，Foundation 层的焦点陷阱逻辑要能被 Modal 和 SideSheet 复用。
- **Carousel**：涉及手势/自动播放定时器，Foundation 层需要抽象「播放状态机」（playing/paused/hover-paused），定时器清理是重点测试对象。
- **Calendar**：日期计算逻辑（月份天数、闰年、周起始日国际化）适合完全下沉到 Foundation，是少数**不需要任何 DOM 概念、可以 100% 纯函数化**的 Foundation 实现，优先复用（如可行）成熟的日期库而非手写日期算法，但需确认所选日期库无框架依赖。
- **Table 排除在外**：Table 移到 Phase 4，因为它和 Select/Tree 系列共用虚拟化能力，此阶段不要提前做，避免与 Phase 4 的虚拟化 Foundation 重复实现。

2026-11-17 UserGuide 对齐补齐：capture scroll/resize 跟随、组件/全局挂载容器及平移原点补偿、共享滚动锁、两种模式的步骤 mask、动态 steps/global mask 和步骤类名齐全。修复 SVG 镂空区域吞点击；打开/换步同时校正被嵌套滚动区裁剪的目标。相关回归 61/61、生产交互 6/6、Foundation 与共享锁 33/33、三处类型检查、消费方生产构建及源码 ESLint 通过。边界与真实验证详见 [Semi 2.105 对齐 SPEC 第七批](../cross-cutting/semi-2.105-alignment.spec.md#第七批验收记录2026-11-17)。

2026-11-22 共享浮层定位补齐四个 Over 覆盖式角对齐，支持两轴独立翻转、margin/spacing 与角点动画原点；Tooltip/Popover/UserGuide 的 Over 箭头契约与真实示例同步。新旧定位单测 51/51、关联回归 81/81、生产交互 15/15 通过，详见 [Semi 2.105 对齐 SPEC 第八批](../cross-cutting/semi-2.105-alignment.spec.md#第八批验收记录2026-11-22)。

2026-11-22 Tooltip/Popover 定位跟随补齐：可见期间跟随相关 scroll/窗口 resize，同帧合并测量，隐藏/卸载清理监听与待执行帧；普通及 Over 方向均有真实双层滚动示例。关联回归 90/90、生产交互 8/8、三处类型检查、两个消费方构建与源码 Lint 通过，见 [Semi 2.105 对齐 SPEC 第九批](../cross-cutting/semi-2.105-alignment.spec.md#第九批验收记录2026-11-22)。

2026-11-23 Calendar 缺失端点同日补全：只缺 start/end 时默认减/加实际一小时，越日裁剪至已有端点当天，保留显式跨日和输入对象；一并修复 day/week/range 定位列与 24 小时刻度高度不一致。真实文档示例、动态切换、键盘滚动及视觉基线齐全。本机与纽约时区单测各 51/51、语句覆盖率 97.01%、关联回归 30/30、生产交互 3/3、三处类型检查、Foundation 与两个消费方构建及源码 Lint 通过；双端点缺失回退、文档与 a11y 边界见 [Semi 2.105 对齐 SPEC 第十一批](../cross-cutting/semi-2.105-alignment.spec.md#第十一批验收记录2026-11-23)。

2026-11-26 Modal 命令式方法补齐：info/success/warning/error/confirm/destroyAll、配置与句柄类型、同实例更新、异步操作和关闭卸载齐全。修复无动画焦点归还、首次 effect 前立即关闭漏通知、Portal 迁移重建正文及带图标实际总宽偏大；真实示例和 API 同步。单测 24/24、新 Foundation 四项覆盖率均 100%，最终关联回归 56/56、生产交互 18/18、三处类型检查、Foundation 与消费方构建和源码 Lint 通过。独立根 Context、SSR 空操作、useModal/contextHolder、视觉及 a11y 保留边界见 [Semi 2.105 对齐 SPEC 第十二批](../cross-cutting/semi-2.105-alignment.spec.md#第十二批验收记录2026-11-26)。

## 依赖 Skill

`component-authoring`、`foundation-authoring`、`a11y-audit`（焦点陷阱是本阶段重点，务必调用此 skill 的 checklist 而非自行发挥）、`i18n-locale`（Calendar 的周起始日、月份名称）、`testing`

## 验收标准

- [x] 清单文件中 Phase 3 全部条目勾选，满足 DoD——`specs/component-inventory.md` Phase 3 小节 24 个组件全部 `[x]`
- [x] Dropdown/Popover/Tooltip 三者共享同一个浮层定位 Foundation，代码搜索确认无重复实现（`grep` 三个组件目录，定位逻辑只应该 import 而非复制）——核实：Popover/Tooltip 各自 `import { calcFloatingStyle } from '@lotus/foundation/base/floating-position'`，共享同一份定位算法；Dropdown 不直接 import 这个计算函数，而是内部组合复用 `Popover` 组件本身（`import { Popover } from '../popover/index.tsrx'`），间接共享同一套定位逻辑，无任何重复实现，纯文档滞后未勾选
- [x] Modal/SideSheet 的焦点陷阱有 Playwright 用例：打开后连续按 Tab N 次（N = 内部可聚焦元素数 + 2），验证焦点在模态内循环、不跳到背景内容——核实 `e2e/show/modal.spec.ts`/`side-sheet.spec.ts` 均有对应测试，连续按 6 次 Tab（超过一个循环圈）验证焦点全程保持在容器内、关闭后归还触发按钮，纯文档滞后未勾选
- [x] Modal/SideSheet 打开时 body 滚动被锁定，关闭后恢复，且多个模态嵌套打开/关闭时锁定状态计数正确（不会一个模态关闭就误解锁另一个还开着的）——核实发现真实缺陷：Modal 完全没有接入 body 滚动锁定（背景内容在 Modal 打开期间仍可滚动），SideSheet 有一套正确的引用计数实现（`scrollLockCount`）但是模块私有、未导出，与 Modal 各自为政、无法感知对方状态。已提取成共享模块 `packages/foundation/src/base/scroll-lock.ts`（`lockBodyScroll`/`unlockBodyScroll`，引用计数），Modal 和 SideSheet 都接入同一个计数器；核对 Semi 一手来源（`semi-ui/modal/Modal.tsx` 的 `disabledBodyScroll`/`enabledBodyScroll`）确认 Modal 本身不需要像 SideSheet 那样暴露 `disableScroll` 开关 prop（Semi Modal 打开必锁、不可配置，SideSheet 才有这个开关，两者本来就有 API 差异，不是遗漏）。新增 Foundation 单测（引用计数/滚动条宽度补偿等 6 条）+ e2e 验证 Modal 独立锁定与"Modal+SideSheet 跨组件嵌套时其中一个关闭不误解锁另一个"两个场景，`--repeat-each=5` 全部稳定通过
- [x] Carousel 自动播放定时器在组件卸载、hover 暂停、手动切换时正确清理/重置，Playwright 验证长时间停留在页面不产生多余定时器堆积——核实发现真实缺陷：驱动 `foundation.play()` 的 `effect` 此前没有返回清理函数，组件卸载后 `setInterval` 永不清理，是与此前 Upload/Table 死代码同一种"Foundation 做对了、Adapter 没接上"的模式（`foundation.destroy()`/`stop()` 早就实现好，只是从未被组件层调用）。已补上 `return () => foundation.stop()`。诊断过程中的教训：最初用"全局拦截 `setInterval`"的方式写验证测试，误把 Vite HMR 客户端的 30s 心跳定时器和 Lottie demo 自己的内部定时器也当成"泄漏"，改用"只拦截调用栈包含 `carousel/foundation` 的定时器"后测试才准确反映真实情况，`--repeat-each=5` 5/5 稳定通过；hover 暂停/手动切换此前已有测试覆盖
- [x] Calendar 的月份/星期文案来自 `@lotus/locale`，周起始日（周日 vs 周一）可配置且符合对应 locale 默认值——核实后如实修正两处与实际不符的字面要求：（1）「月份文案」这半句不适用于 Calendar 的实际设计范围，核对 Semi 一手来源（`semi-ui/calendar/index.tsx`）确认 Semi Calendar 本身完全没有内置月份标题渲染（消费方需要自己在外部拼装年月标题+导航按钮），lotus 实现与此一致，Calendar 只有星期表头文案（`locale.Calendar.weekdays`），这部分已确认来自 `@lotus/locale`；（2）「周起始日符合对应 locale 默认值」这个要求与 Semi 一手来源设计不符——核对 `semi-foundation/calendar/eventUtil.ts`/`semi-ui/calendar/index.tsx` 确认 Semi 官方的 `weekStartsOn` 本身也是硬编码默认 `0`（周日），不做任何 locale 联动，是一个完全独立于 locale、由用户显式传值决定的 prop，lotus 的实现（`weekStartsOn?: number` 默认 `0`）与一手来源行为完全对齐，不是遗漏
- [x] Table 确认未在本阶段被提前实现（作为反向检查项，防止范围蔓延）——核实 git 提交历史：Phase 3 的 Calendar 组件于 2026-08-19 提交，Table 组件首次提交（`dc72229`）在 2026-08-21，晚于 Phase 3 全部组件，确认未被提前实现，检查通过，纯文档滞后未勾选
