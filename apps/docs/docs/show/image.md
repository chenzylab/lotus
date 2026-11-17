---
title: Image 图片
category: 展示类
---

带加载态、加载失败兜底、点击放大预览的图片容器；`ImagePreview` 支持多图分组预览与切换，也可以单独使用。

## 代码演示

### 如何引入

```tsrx
import { Image, ImagePreview } from '@lotus/ripple';
```

### 基本用法

默认 `preview={true}`，图片加载成功后点击弹出预览层。顶部显示标题与关闭按钮；底部可切换图片、拖动滑条或按钮缩放、在适应页面与原始尺寸间切换、旋转、下载。滚轮以鼠标位置为中心缩放，图片超出视口时可拖动。

```tsrx demo
../../src/demos/show/image/basic.tsrx
```

### 预览组

`ImagePreview` 包裹多张 `Image` 后，点击任意一张从对应位置打开，预览层支持上一张/下一张切换；组内图片默认懒加载。

```tsrx demo
../../src/demos/show/image/preview-group.tsrx
```

### 单独使用

不包 `Image` 时，通过 `src` 传入图片地址、用 `visible` 控制显隐。

```tsrx demo
../../src/demos/show/image/standalone.tsrx
```

## API 参考

### Image

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| alt | 图片替代文本 | string | - |
| aria-label | 设置 aria-label 属性 | string | - |
| class | 类名 | string | - |
| crossOrigin | 透传给原生 img 的 crossorigin | `'anonymous' \| 'use-credentials'` | - |
| fallback | 加载失败时的兜底展示（图片地址或自定义内容） | `string \| any` | - |
| height | 高度 | `string \| number` | - |
| imgCls | 内部 `<img>` 类名 | string | - |
| imgStyle | 内部 `<img>` 自定义样式 | object | - |
| placeholder | 加载中的占位内容（不传则默认展示骨架屏） | any | - |
| preview | 是否支持点击预览；传对象时为预览配置：支持下方 ImagePreview 的预览层参数，以及 `src`（预览大图地址）、`previewTitle`、`visible`、`onVisibleChange` | `boolean \| ImagePreviewOptions` | `true` |
| setDownloadName | 自定义下载文件名（在 ImagePreview 组内时以组的配置为准） | `(src: string) => string` | - |
| src | 图片地址 | string | - |
| style | 外层容器自定义样式 | object | - |
| width | 宽度 | `string \| number` | - |
| onClick | 点击图片时的回调 | `(event: MouseEvent) => void` | - |
| onError | 加载失败时的回调 | `(event: Event) => void` | - |
| onLoad | 加载成功时的回调 | `(event: Event) => void` | - |

### ImagePreview

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| adaptiveTip | “适应页面”按钮的提示文案 | string | 跟随 locale |
| children | 组内的 `Image` | any | - |
| class | 包裹组内图片的容器类名 | string | - |
| closable | 是否显示右上角关闭按钮 | boolean | `true` |
| closeOnEsc | 是否支持 Esc 关闭 | boolean | `true` |
| crossOrigin | 预览图的 crossorigin | `'anonymous' \| 'use-credentials'` | - |
| currentIndex | 受控的当前图片下标 | number | - |
| defaultCurrentIndex | 默认图片下标 | number | `0` |
| defaultVisible | 默认是否显示 | boolean | `false` |
| disableDownload | 禁用下载：下载按钮置灰，图片右键菜单被阻止 | boolean | `false` |
| downloadTip | 下载按钮的提示文案 | string | 跟随 locale |
| getPopupContainer | 预览层挂载容器；指定后不锁定 body 滚动 | `() => HTMLElement` | `document.body` |
| infinite | 是否首尾循环切换 | boolean | `false` |
| initialZoom | 每张图首次打开时的缩放比例 | number | - |
| lazyLoad | 组内图片是否懒加载 | boolean | `true` |
| lazyLoadMargin | 懒加载的 IntersectionObserver rootMargin | string | `'0px 100px 100px 0px'` |
| maskClosable | 点击遮罩（未拖动）是否关闭 | boolean | `true` |
| maxZoom | 最大缩放比例 | number | `5` |
| minZoom | 最小缩放比例 | number | `0.1` |
| nextTip | 下一张按钮的提示文案 | string | 跟随 locale |
| originTip | “原始尺寸”按钮的提示文案 | string | 跟随 locale |
| preLoad | 是否预加载相邻图片 | boolean | `true` |
| preLoadGap | 预加载当前图片前后各几张 | number | `2` |
| prevTip | 上一张按钮的提示文案 | string | 跟随 locale |
| previewCls | 预览层类名 | string | - |
| previewStyle | 预览层样式 | object | - |
| previewTitle | `src` 传入的图片在预览层顶部显示的标题 | any | - |
| renderCloseIcon | 自定义关闭图标 | `any \| () => any` | - |
| renderHeader | 自定义顶部标题区 | `(title: any) => any` | - |
| renderLeftIcon | 自定义左侧切换按钮内容 | `any \| (index: number) => any` | - |
| renderPreviewMenu | 自定义底部操作区 | `(props: PreviewMenuProps) => any` | - |
| renderRightIcon | 自定义右侧切换按钮内容 | `any \| (index: number) => any` | - |
| rotateTip | 旋转按钮的提示文案 | string | 跟随 locale |
| setDownloadName | 自定义下载文件名 | `(src: string) => string` | - |
| showTooltip | 底部操作按钮是否显示 Tooltip | boolean | `false` |
| src | 图片地址；与组内 `Image` 合并，`src` 在前 | `string \| string[]` | - |
| style | 包裹组内图片的容器样式 | object | - |
| viewerVisibleDelay | 鼠标在图片区域静止多久（ms）后隐藏操作区 | number | `10000` |
| visible | 受控显隐 | boolean | - |
| zIndex | 预览层层级 | number | `1070` |
| zoomInTip | 放大按钮的提示文案 | string | 跟随 locale |
| zoomOutTip | 缩小按钮的提示文案 | string | 跟随 locale |
| zoomStep | 缩放步长，0.1 表示 10% | number | `0.1` |
| onChange | 切换图片的回调 | `(index: number) => void` | - |
| onClose | 点击关闭按钮或按 Esc 关闭时的回调 | `() => void` | - |
| onDownload | 点击下载的回调 | `(src: string, index: number) => void` | - |
| onDownloadError | 下载失败的回调 | `(src: string) => void` | - |
| onNext | 切到下一张的回调 | `(index: number) => void` | - |
| onPrev | 切到上一张的回调 | `(index: number) => void` | - |
| onRatioChange | 切换适应/原始尺寸的回调 | `(type: 'adaptation' \| 'realSize') => void` | - |
| onRotateLeft | 旋转的回调，参数为当前角度 | `(angle: number) => void` | - |
| onVisibleChange | 显隐变化的回调 | `(visible: boolean) => void` | - |
| onZoomIn | 放大的回调 | `(zoom: number) => void` | - |
| onZoomOut | 缩小的回调 | `(zoom: number) => void` | - |

`PreviewMenuProps` 包含 `min/max/step/zoom`（百分比）、`curPage/totalNum`、`ratio`、`disabledPrev/disabledNext/disabledZoomIn/disabledZoomOut/disableDownload`，以及 `onPrev/onNext/onZoomIn/onZoomOut/onRatioClick/onRotateLeft/onRotateRight/onDownload`。

## Accessibility

- 预览层容器携带 `role="dialog"`。
- 预览层容器携带 `aria-modal`，名称取当前图片标题。
- 底部操作区与左右切换都是原生 `button`，可用 Tab 聚焦、Enter/空格触发（Semi 为不可聚焦的图标）；文案来自 `@lotus/locale` 或对应的 `*Tip` prop。
- 缩放滑条带“缩放比例”读屏名称。
- `closeOnEsc` 开启时支持键盘 Esc 关闭预览层。

## 设计变量

- `--lotus-color-overlay-bg`（预览遮罩背景）
- `--lotus-color-bg-1`
- `--lotus-border-radius-medium`
