---
title: UserGuide 用户引导
category: 展示类
---

分步引导组件，支持高亮目标元素的 popup 模式，以及居中弹窗轮播式介绍的 modal 模式。

## 代码演示

### 如何引入

```tsrx
import { UserGuide } from '@lotus/ripple';
```

### popup 模式：依次高亮目标元素

支持"上一步/下一步/跳过"，键盘 Esc 跳过、方向键 ←/→ 切换上一步/下一步。

```tsrx demo
../../src/demos/show/user-guide/popup.tsrx
```

### modal 模式：居中弹窗轮播式介绍

无目标元素高亮，纯内容轮播介绍。

```tsrx demo
../../src/demos/show/user-guide/modal.tsrx
```

### 滚动跟随与挂载容器

打开或换步时，视口外的目标会滚入视口；滚动嵌套区域和调整窗口尺寸时，只更新高亮框与卡片的位置。此示例同时演示全局容器、显式容器优先、平移祖先以及步骤级遮罩。第一步关闭遮罩，第二步开启。

```tsrx demo
../../src/demos/show/user-guide/container.tsrx
```

### 自定义按钮与生命周期

自定义按钮的 onClick 接管默认点击行为，不会自动推进，最后一步也不会自动触发 onFinish；示例由业务回调主动关闭。键盘方向键仍使用内置步骤导航。steps 和全局 mask 接受 Tracked 容器，支持运行期替换；清空步骤、隐藏和卸载均释放引导自己的 body 滚动锁，叠加的 Modal 仍持有其锁。

```tsrx demo
../../src/demos/show/user-guide/lifecycle.tsrx
```

## API 参考

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| aria-label | 设置 aria-label 属性 | string | 无 |
| class | 类名 | string | 无 |
| current | 受控的当前步骤索引 | `MaybeTracked<number>` | `0` |
| finishText | 最后一步的按钮文案，优先于 nextButtonProps.children | string | locale 完成 |
| getPopupContainer | 挂载容器；优先于 ConfigProvider，最终回退 body | `() => HTMLElement` | 无 |
| mask | 是否显示遮罩 | `MaybeTracked<boolean>` | `true` |
| mode | 展示模式 | `'popup' \| 'modal'` | `'popup'` |
| nextButtonProps | 透传给"下一步"按钮的 Props；onClick 覆盖内置推进 | `ButtonProps` | 无 |
| position | 浮层相对高亮框的定位（popup 模式） | `FloatingPosition` | `bottom` |
| prevButtonProps | 透传给"上一步"按钮的 Props；onClick 覆盖内置回退 | `ButtonProps` | 无 |
| showPrevButton | 是否显示"上一步"按钮 | boolean | `true` |
| showSkipButton | 是否显示"跳过"按钮 | boolean | `true` |
| spotlightPadding | 高亮框相对目标元素的额外内边距（popup 模式），支持 0 | number | `5` |
| steps | 步骤数据数组，支持响应式替换；空数组不显示引导并释放其锁 | `MaybeTracked<UserGuideStep[]>` | `[]` |
| style | 自定义样式 | object | 无 |
| theme | 主题 | `'default' \| 'primary'` | `'default'` |
| visible | 是否显示 | `MaybeTracked<boolean>` | `false` |
| zIndex | 层级 | number | `1030` |
| onChange | 当前步骤变化时的回调 | `(current: number) => void` | 无 |
| onFinish | 完成引导时的回调 | `() => void` | 无 |
| onNext | 点击"下一步"时的回调 | `(current: number) => void` | 无 |
| onPrev | 点击"上一步"时的回调 | `(current: number) => void` | 无 |
| onSkip | 跳过引导时的回调 | `() => void` | 无 |

`UserGuideStep` 的属性：

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| target | popup 高亮目标，每次测量重新求值 | `Element \| null \| (() => Element \| null \| undefined)` | 无 |
| title | 步骤标题 | `unknown` | 无 |
| description | 步骤说明 | `unknown` | 无 |
| cover | 步骤封面内容 | `unknown` | 无 |
| position | 当前步骤浮层位置 | `FloatingPosition` | 继承全局 position |
| spotlightPadding | 当前步骤高亮边距，0 有效 | `number` | 继承全局 spotlightPadding |
| theme | 当前步骤主题；全局或步骤任一 primary 即采用主色 | `'default' \| 'primary'` | 继承全局 theme |
| class | 当前步骤类名 | `string` | 无 |
| showArrow | 是否显示箭头；Over 位置不生效 | `boolean` | `true` |
| mask | 当前步骤是否显示遮罩；false 覆盖全局 true，两种模式均生效 | `boolean` | 继承全局 mask |

## Accessibility

- 键盘支持：Esc 触发跳过，方向键 ←/→ 触发上一步/下一步（Semi 一手来源未提供此能力，是 lotus 主动新增）。
- 窗口 resize 和任意嵌套容器的 scroll 均重新定位高亮框与卡片。隐藏、卸载时清理监听与待执行动画帧。
- popup 模式用 SVG `<mask>` 实现镂空遮罩，镂空区域内部完全穿透，可正常与目标元素交互；镂空外的透明矩形精确拦截点击，不会误触到页面其他区域。

## 其它细节

- `steps.length > 1` 时，popup 卡片左下角显示步骤计数（如 `1/3`）。
- modal 模式的步骤圆点指示器仅在该步骤设置了 `cover` 时渲染（对齐 Semi：圆点与封面图配套出现，纯文字步骤不显示）。
- `theme="primary"`（或 step 级 `theme="primary"`）时，popup 卡片内的"跳过"/"上一步"/"下一步（完成）"按钮会切换为融入主题色卡片的样式（跳过/上一步用填充底色，下一步/完成用背景底色和主色文字），而非默认主题下的中性按钮样式。

- popup 卡片与遮罩共用 getPopupContainer 返回的容器，组件配置优先于 ConfigProvider。支持祖先的平移 transform；scale/rotate 容器尚不支持矩阵坐标换算，容器内容仍受祖先 overflow 裁剪。modal 沿用 Modal 的容器定位：非 body 容器使用 absolute，应由业务提供定位祖先。
- 目标暂不存在时不显示卡片和遮罩；打开、换步、steps 更新、scroll 或 resize 时会重新求值 target。暂不自动观察异步 DOM 挂载，业务可在目标就绪后更新 steps 或显示引导。
- popup 打开且有步骤时锁定 body，显式传入 getPopupContainer 时不加锁；仅配置全局容器仍锁定，和上游判断一致。modal 沿用 Modal 自身的滚动锁。共享锁与 Modal/SideSheet 使用引用计数，最后一个使用者关闭后恢复原样式。
- 定位类型沿用 lotus 共享 FloatingPosition，支持四个覆盖式角对齐 leftTopOver/rightTopOver/leftBottomOver/rightBottomOver；基于含 padding 的高亮框定位，两轴独立翻转。Over 不渲染箭头，步骤 showArrow 在这四个方向下不生效。可运行的三组件对照示例见 [Tooltip 的位置示例](/show/tooltip#位置)。保留 lotus 的状态机边界钳制与键盘导航。

## 设计变量

- `--lotus-color-bg-1`
- `--lotus-color-text-0` / `-text-1`
- `--lotus-color-overlay-bg`
- `--lotus-border-radius-medium`
- `--lotus-shadow-elevated`
