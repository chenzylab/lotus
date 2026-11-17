---
name: component-authoring
description: 从零实现或重写一个 lotus Ripple 组件（Adapter 层）时使用。定义 .tsrx 编码规范、目录结构、Token 消费方式与新组件的 Definition of Done 检查清单。
---

# component-authoring

## 何时使用

新增或重写 `packages/ripple/src/<component>/` 下的组件实现时。**先看该组件是否存在于 `specs/component-inventory.md` 及对应 Phase SPEC**，确认范围与验收标准，再动手。

## 前置阅读

- `specs/references/tsrx-llms.txt`、`specs/references/ripple-llms.txt`：语法与运行时 API 唯一权威来源。不要凭 React/Vue 经验猜测 tsrx 语法。
- `specs/cross-cutting/foundation-adapter-pattern.md`「已知踩坑」：实测踩过的坑，新组件/新包开工前必看，尤其是：
  - Fragment 包裹规则（#1）、`.tsrx` 类型检查必须用 `tsrx-tsc` 而非 `tsc`（#5）
  - **组件间共享响应式状态（Context、跨组件联动）时的响应式陷阱（#7）**——`.tsrx` 组件 setup 阶段的普通变量赋值只执行一次、不是响应式的；Context 必须传 `Tracked` 对象本身而非解构出的 plain object；计算值若要跟随源头响应式变化，必须用 `const x = track(() => ...)` 派生（读取用 `x.value`），不能用普通 `const` 直接保存计算结果；`effect()` 内部的一次性初始化副作用需要 `untrack()` 包裹避免依赖循环。这是 Phase 1 Grid 组件排查耗时最长的一类 bug，涉及父子组件协作的组件（Row/Col、Tabs、Form 等）大概率会重新踩到，务必先读完这条踩坑记录里的完整范式代码。
- 若组件需要 Foundation 层（非纯展示组件），先调用 `foundation-authoring` skill。

## 目录结构约定

组件目录按 Semi 官方分类组织在 `packages/ripple/src/<category>/<component>/` 下（分类为 `basic`/`navigation`/`input`/`show`/`feedback`/`other`/`plus`/`ai`，完整映射见 AGENTS.md 「组件分类目录」一节和 `specs/component-inventory.md`）。开工前先确认该组件属于哪个分类，不要新建分类或放错目录。

```
packages/ripple/src/<category>/<component>/
├── index.tsrx          # 主实现，导出组件函数
├── index.ts             # 类型 + re-export（若需要拆分 Props 类型定义）
└── <component>.scss     # 若样式复杂到不适合内联 <style>（罕见，优先用 scoped <style>）
```

例如 Select 属于 `input` 分类：`packages/ripple/src/input/select/index.tsrx`，对应 Foundation 在 `packages/foundation/src/input/select/foundation.ts`。两侧分类路径必须一一对应，import 路径可预测。

## 编码规范（tsrx / Ripple 专属）

- 组件文件用 `.tsrx` 扩展名，导出用 `export function ComponentName(props: Props) { ... }`。
- 单一根节点：直接 `return <div />`，不套多余 Fragment。
- 需要 setup 语句 + 渲染输出共享作用域时，用 `@{ ... }` 语句容器，setup 在前，最后一个节点必须是单个 JSX 元素/Fragment/控制流表达式。**几乎每个组件都同时渲染主内容 + `<style>` 块，这就是两个平级兄弟节点，必须用 `<>...</>` 包裹**，遗漏会在编译期报错 `A code block renders a single node; wrap multiple nodes or text in a fragment`（Phase 0 Button 组件实测踩过，详见 `specs/cross-cutting/foundation-adapter-pattern.md`「已知踩坑」）。
- 响应式状态用 `const x = track(initial)`，读写走 `x.value`（Ripple 0.4 已移除 `&[...]`/`&{...}` 懒解构），不要引入 Ripple 官方 API 之外的状态管理库。
  - `track(() => expr)` 是**只读** Derived，写入会被静默忽略；需要本地写入的用值形式 `track(value)`，需要"依赖变化时重算、本地也能写"的用 `track(fn, undefined, true)`。
  - **不要写无参的裸标识符可选调用 `onXxx?.()`**：@tsrx/ripple 0.2.4 会把它编译成无条件调用（回调未传时抛 `fn is not a function`）。写成 `if (onXxx) onXxx();`；带参数的 `onXxx?.(a)` 没问题。
  - **不要把 `await` 写在调用参数里**（如 `fn(await x())`）：@tsrx/ripple 0.2.4 会把参数包进非 async 箭头函数，产物直接语法错误、整页白屏。先 `const v = await x();` 再 `fn(v)`。
  - **props 只在挂载时求值一次**：受控值/数据类/状态类 prop 一律声明为 `MaybeTracked<T>`（`src/_shared/maybe-tracked.ts`），组件内 `const x = track(() => resolveProp(xProp))`；库内组件互相调用时传 track 容器或 `track(() => expr)`，不要传 `.value` 快照（`@for` 循环项、常驻面板、Popover content 内的子组件尤其如此）。原生 DOM 属性 `class={x.value}` 本身是响应式的，不受此限。
- 列表渲染用 `@for (... of ...; index i; key ...)`，必须提供 `key`；条件渲染用 `@if/@else if/@else`；不要用裸 JS `if`/`for` 充当模板控制流（tsrx 中这是语法错误，不是风格问题）。
- Ripple/tsrx 目标下 class 用 `class`（不是 React 的 `className`）。
- 样式默认写在组件内的 scoped `<style>` 块中，纯静态 CSS；运行时变化的值通过 CSS 自定义属性（`style={{ '--foo': value }}` + `var(--foo)`）传递，不在 `<style>` 块内写 `{expr}` 或任何 JS 表达式（tsrx 语法不允许）。
- 类名/CSS 变量禁止出现 `semi` 字样，前缀统一 `lotus-`（对应 `theme-tokens` skill 的变量命名规范）。

## ARIA 写法约定（2026-10 axe 扫描清理总结）

- **`aria-label` 不要挂在无 role 的 div/span 上**（axe aria-prohibited-attr，读屏会忽略）：容器类组件透传 `aria-label` 时同时给 `role={ariaLabel ? 'group' : undefined}`。
- **Popover/Tooltip 的 aria 属性挂在真实触发元素上**，不挂包裹 span（对齐 Semi cloneElement），且只挂可交互元素（原生 button/a/input 或带 role 的元素）；子元素自己声明的同名属性优先。
- **复合角色的子角色必须完整**：`tablist` 只能含 `tab`、`tree` 只能含 `treeitem/group`、`menu` 的 `menuitem` 中间层要 `role="none"`、`listitem` 必须在 `list` 里、`<ul role="log">` 里不能放 `<li>`。箭头/搜索框/空状态等附属元素放到角色容器外。
- **声明了 role 就要有对应结构**：没有 row/gridcell 就不要写 `role="grid"`；行上用 `aria-expanded` 时表格须是 `treegrid`。
- **可交互元素必须有名称**：图标按钮、展开按钮、星级 radio、listbox、contenteditable textbox 都要 `aria-label`（文案走 locale）；`<img>` 默认 `alt=""`。
- **不要嵌套交互元素**：role=button 内不再放 `<button>`（Tag 关闭图标改为 aria-hidden span + `aria-keyshortcuts`）。
- **可滚动区域要能被键盘滚动**：自身 `tabIndex={0}` 或内部有可聚焦元素。
- 改完跑 `e2e/other/a11y-scan.spec.ts`（axe，color-contrast 暂关，例外清单见文件头）。

## Token 消费检查清单

- [ ] 颜色、圆角、间距、阴影、字体全部通过 `var(--lotus-*)` 引用，无硬编码数值（十六进制色值、裸 px 数字）
- [ ] 若组件需要新的语义变量，先调用 `theme-tokens` skill 评估是否已有可复用变量，避免变量膨胀

## 基础交互能力自研原则

浮层定位、拖拽手势、虚拟滚动等交互行为类基础能力，一律在 `packages/foundation/base/` 下自研（不依赖 Floating UI / react-window / interact.js 等第三方运行时库），组件只是消费这些 Foundation 模块。日期计算、Markdown/代码高亮解析等"内容处理"类可以正常使用成熟第三方库。详见 AGENTS.md「基础能力自研」条款。新增此类基础模块前，先 `grep packages/foundation/base` 确认是否已有可复用实现。

## Definition of Done（对照 AGENTS.md 第 3 节，逐项自检）

- [ ] Foundation（若需要）+ 单测已完成
- [ ] Adapter `.tsrx` 实现完成，通过 `pnpm --filter @lotus/playground build`（或 `typecheck`）编译无错——`@lotus/ripple` 本身不做独立构建，是被 Vite/tsrx 插件链在消费方（playground/docs）编译时处理的源码包
- [ ] Props 类型完整导出
- [ ] Token 消费检查清单通过
- [ ] `apps/docs` 至少一个可运行示例
- [ ] Foundation 单测 + 至少一条 Playwright 交互测试（调用 `testing` skill）
- [ ] 过 `a11y-audit` skill 检查清单
- [ ] 文案走 `@lotus/locale`（调用 `i18n-locale` skill）
- [ ] 若为大数据组件，建立性能基线（调用 `perf-baseline` skill）
- [ ] 对应 Phase SPEC 的清单条目已打勾
