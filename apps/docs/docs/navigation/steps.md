---
title: Steps 步骤条
category: 导航类
---

引导用户按照流程完成任务的导航条，展示当前所在步骤及任务进度。

## 代码演示

### 如何引入

```tsrx
import { Steps } from '@lotus/ripple';
```

### 基本用法

```tsrx demo
../../src/demos/navigation/steps/basic.tsrx
```

### fill 类型

`type="fill"` 用填充色条代替默认的圆点+连线样式。

```tsrx demo
../../src/demos/navigation/steps/fill.tsrx
```

### 垂直方向与错误态

`direction="vertical"` 切换为垂直排列；`status="error"` 将当前步骤标记为错误态。

```tsrx demo
../../src/demos/navigation/steps/vertical-error.tsrx
```

### 自定义图标

通过 `items[].icon` 替换默认的序号/状态图标。

```tsrx demo
../../src/demos/navigation/steps/custom-icon.tsrx
```

### nav 类型

`type="nav"` 是极简的导航条形态（对齐 Semi NavStep）：只渲染 `title`，不支持 `icon`/`description`/`status`，项间用分隔图标区分（最后一项不显示）。适合用作页面顶部的分段导航，而非流程进度展示。

```tsrx demo
../../src/demos/navigation/steps/nav.tsrx
```

### onChange 回调

lotus 使用 `items` 表达单步配置。鼠标点击先调用该项 `onClick(event)`，再切换当前步并调用组级 `onChange(stepNumber)`；stepNumber 是 initial 加数组下标。再次操作当前项仍通知单项回调，但不重复触发组级 onChange。受控模式由调用方回写 current，非受控模式内部切换。

```tsrx demo
../../src/demos/navigation/steps/item-interaction.tsrx
```

三种类型均支持 Tab 聚焦与 Enter 激活：先调用单项 onKeyDown，再切步，不调用鼠标 onClick。lotus 额外支持 Space，并阻止页面滚动；键盘事件来自步骤内的其他交互元素时不触发切步。disabled 项退出 Tab 顺序，忽略鼠标及键盘操作。替换传入的 Tracked items 数组可更新标题、禁用态、样式和回调。

## API 参考

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| aria-label | 设置 aria-label 属性 | string | - |
| class | 类名 | string | - |
| current | 受控的当前步骤序号（从 0 开始） | number | - |
| defaultCurrent | 非受控模式下的默认步骤序号 | number | `0` |
| direction | 排列方向（`type="nav"` 时不生效） | `horizontal` \| `vertical` | `horizontal` |
| hasLine | 是否显示步骤间的连接线（`type="nav"` 时不生效） | boolean | `true` |
| initial | 起始步骤序号；当前项和回调均以 initial 加数组下标计算 | number | `0` |
| items | 步骤项数组；响应式更新时传入 Tracked 容器 | `MaybeTracked<StepItemInput[]>` | 必填 |
| size | 尺寸 | `default` \| `small` | `default` |
| status | 当前步骤的状态（`type="nav"` 时不生效，nav 不使用 status 概念） | `wait` \| `process` \| `finish` \| `error` \| `warning` | `process` |
| style | 自定义样式 | object | - |
| type | 视觉类型 | `basic` \| `fill` \| `nav` | `fill` |
| onChange | 步骤变化时的回调 | `(current: number) => void` | - |

### Steps.Step

lotus 对应入口为 `items: StepItemInput[]`，不提供 React 的声明式子组件语法。单项配置如下；`class` 对应 Semi 的 className。单项 status 覆盖自动计算，nav 只展示 title，忽略 description/icon/status；根节点配置和事件在三种类型均生效。

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| aria-label | 容器 aria-label | string | - |
| class | 类名 | string | - |
| description | 步骤的详情描述，可选 | any | - |
| disabled | 禁用单项交互并退出 Tab 顺序 | boolean | false |
| icon | 自定义步骤图标 | any | - |
| role | 容器 role | string | button |
| status | 指定状态；未指定时按 current 自动计算 | StepStatus | 自动计算 |
| style | 样式 | object | - |
| title | 标题 | any | - |
| onClick | 点击回调 | `(event: MouseEvent) => void` | - |
| onKeyDown | Enter / Space 激活回调 | `(event: KeyboardEvent) => void` | - |

## Accessibility

- 三种类型的单项默认 role=button，可通过单项 role 和 aria-label 自定义。只有当前项带 `aria-current="step"`；disabled 项带 `aria-disabled="true"`，且 tabIndex=-1。
- 支持 Tab 聚焦、Enter / Space 激活与可见焦点轮廓。配合有意义的 title/description，不要仅靠颜色传达状态。
- 本批补齐单步契约；整页与 Semi 的其他小节、示例组合及 API 差距尚未全量验收。

## 设计变量

- `--lotus-color-bg-1`（步骤圆点背景）
- `--lotus-color-border`（未激活态描边/连接线颜色）
- `--lotus-color-primary`（当前/已完成步骤颜色）
- `--lotus-color-danger`（错误态颜色）
- `--lotus-color-warning`（警告态颜色）
- `--lotus-color-text-0` / `-text-1`
- `--lotus-font-body-size` / `-label-size`
- `--lotus-font-weight-regular` / `-semibold`
- `--lotus-spacing-base` / `-tight`
- `--lotus-border-radius-full`
