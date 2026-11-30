---
title: Tooltip 文字提示
category: 展示类
---

简单的文字提示气泡框。

## 代码演示

### 如何引入

```tsrx
import { Tooltip } from '@lotus/ripple';
```

### 基本用法

```tsrx demo
../../src/demos/show/tooltip/basic.tsrx
```

### 位置

Tooltip 支持 16 个方向，包括四个覆盖式角对齐：`leftTopOver`、`rightTopOver`、`leftBottomOver`、`rightBottomOver`。Over 将浮层对应角点贴近目标对应角点，spacing 同时作用于两轴；溢出时水平、垂直分别翻转到能放下的角点。Over 不渲染默认或自定义箭头，`showArrow` 在这四个方向下不生效。

以下示例同时展示共享该定位能力的 Tooltip、Popover 和 UserGuide；UserGuide 的定位目标是包含 spotlightPadding 的高亮框。

```tsrx demo
../../src/demos/show/tooltip/over.tsrx
```

```tsrx demo
../../src/demos/show/tooltip/position.tsrx
```

浮层打开后会随窗口 resize 与包含触发器的祖先 scroll 重新定位。事件在同一动画帧合并，关闭（包括 keepDOM）或卸载时停止跟随。以下示例可滚动内外两层区域，比较普通方向和 Over；Popover 也复用同一跟随机制。

```tsrx demo
../../src/demos/show/tooltip/follow.tsrx
```

### 触发时机

支持 `hover`（默认）、`click`、`focus`、`custom`、`contextMenu` 五种触发方式。

```tsrx demo
../../src/demos/show/tooltip/trigger.tsrx
```

### condition 条件触发

通过 `condition` 属性可以控制是否允许 Tooltip 触发显示。

```tsrx demo
../../src/demos/show/tooltip/condition.tsrx
```

### 受控显示

将 `trigger` 设置为 `custom` 后，`visible` 属性生效，可以完全接管显隐。

```tsrx demo
../../src/demos/show/tooltip/custom.tsrx
```

### 不显示箭头

```tsrx demo
../../src/demos/show/tooltip/no-arrow.tsrx
```

## API 参考

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| afterClose | 弹出层完全关闭（离场动画结束）后的回调 | `() => void` | - |
| arrowPointAtCenter | 箭头是否指向触发元素中心，仅 top/bottom/left/right 时有意义 | boolean | true |
| autoAdjustOverflow | 弹出层被遮挡时是否自动调整方向 | boolean | true |
| block | 触发元素是块级元素时设为 true，包裹层撑满宽度 | boolean | false |
| children | 触发元素 | any | - |
| class | 弹出层的样式名 | string | - |
| clickToHide | 点击弹出层内任意位置时关闭 | boolean | false |
| clickTriggerToHide | 弹出层打开时再次点击触发元素是否关闭 | boolean | false |
| closeOnEsc | 按 Esc 是否关闭弹出层 | boolean | false |
| condition | 是否允许 Tooltip 触发显示 | boolean | true |
| content | 弹出层内容 | any | - |
| disableArrowKeyDown | 关闭触发元素上 ArrowUp/ArrowDown 把焦点移入弹出层的行为 | boolean | false |
| disableFocusListener | trigger 为 hover 时不响应键盘聚焦 | boolean | false |
| getPopupContainer | 指定父级 DOM | `() => HTMLElement \| null` | `() => document.body` |
| guardFocus | 焦点在弹出层内时，Tab 是否在弹出层内循环 | boolean | false |
| keepDOM | 关闭后是否保留弹出层 DOM | boolean | false |
| margin | 溢出判断时视口四边预留的距离，只影响是否翻转方向 | `number \| { marginLeft, marginTop, marginRight, marginBottom }` | 0 |
| motion | 展开/收起是否带 fade+scale 过渡动画 | boolean | `true` |
| mouseEnterDelay | 鼠标移入后延迟显示时间(ms) | number | 50 |
| mouseLeaveDelay | 鼠标移出后延迟消失时间(ms) | number | 50 |
| position | 弹出层展示位置，共 16 个值，含四个覆盖式 Over 角对齐 | `FloatingPosition` | "top" |
| preventScroll | 移动焦点时是否阻止滚动 | boolean | - |
| rePosKey | 更新该值可手动触发重新定位 | string \| number | - |
| returnFocusOnClose | 关闭后焦点是否回到触发元素（trigger 为 custom 时不生效） | boolean | false |
| role | 弹出层的 role；为 tooltip 时触发元素挂 aria-describedby | string | "tooltip" |
| showArrow | 是否显示箭头三角形，传入节点时替换默认箭头；Over 位置不生效 | boolean \| any | true |
| spacing | 弹出层与 children 元素的距离(px) | number | 8 |
| stopPropagation | 是否阻止弹出层上的点击事件冒泡 | boolean | false |
| style | 弹出层的内联样式 | object | - |
| transformFromCenter | 缩放动画是否从触发元素中心展开 | boolean | true |
| trigger | 触发展示的时机，可选 hover、focus、click、custom、contextMenu。click 时点击触发元素只打开，点外部关闭 | string | "hover" |
| visible | 是否展示弹出层，需配合 trigger="custom" | boolean | - |
| wrapperClassName | 包裹触发元素的 span 的样式名 | string | - |
| wrapperId | 弹出层的 id，默认自动生成 | string | - |
| wrapWhenSpecial | 触发元素 disabled/loading 时关闭其指针事件，由包裹层响应鼠标 | boolean | true |
| zIndex | 弹层层级 | number | 1060 |
| onClickOutSide | 点击触发元素与弹出层以外区域时的回调（click/contextMenu/custom） | `(e: MouseEvent) => void` | - |
| onEscKeyDown | 按 Esc 时的回调，不受 closeOnEsc 影响 | `(e: KeyboardEvent) => void` | - |
| onVisibleChange | 弹出层展示/隐藏时触发的回调 | `(visible: boolean) => void` | - |

> 注意事项：lotus 的 `autoAdjustOverflow` 使用简化算法：基础位置在主轴空间不足且对侧能放下时翻转，交叉轴选择可用对齐；四个 Over 位置按实际浮层边界独立翻转两轴。margin 只收缩可用视口，不平移锚点。两侧都放不下或对应轴尺寸未知时保留首选方向，不做半空间像素级吸附。Over 的缩放原点始终取对应角点，transformFromCenter 不改写该原点。
>
> `motion` 数值对齐 Semi tooltip 动画规格：100ms、`cubic-bezier(0.215, 0.61, 0.355, 1)`、opacity 0↔1、scale 0.8↔1。关闭时 DOM 不会立即卸载，而是先带 `lotus-tooltip-leave` class 播完离场动画（100ms）再卸载；`motion=false` 时立即卸载，无过渡。

## Accessibility

### ARIA

- Tooltip 内容容器渲染 `role="tooltip"`。

## 设计变量

- `--lotus-color-bg-3`（Tooltip 深色背景）
- `--lotus-color-text-0`（对应文字色）
