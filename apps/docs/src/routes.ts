import type { RenderRouteOptions } from '@ripple-ts/vite-plugin';

// 用 plain object 字面量代替 `new RenderRoute(...)`——不能从 @ripple-ts/vite-plugin
// 值 import RenderRoute 类。这个包的主入口 src/index.js 顶层混合了完整的服务端逻辑
// （import 了 ./server/router.js、./server/middleware.js 等），dev 模式下 Vite 用
// 原生 ESM 不做 tree-shaking，任何对这个包的值 import（哪怕只是从它的 re-export 里
// 拿一个简单的数据类）都会导致浏览器完整加载执行这整条服务端模块图。这条 import 链
// 通过 apps/docs/ripple.config.ts 被客户端 hydrate 入口脚本引用，实测会导致 Ripple
// 的事件委托系统（handle_root_events/delegate）没有被页面主运行时正确初始化——
// 所有 onClick 交互（Switch、Button、InputNumber 步进器等）完全失效，且没有任何
// 报错，非常隐蔽。这是继 defineConfig 值 import 触发 process.platform 崩溃（踩坑
// #9）之后，同一类"上游包主入口混合服务端代码"问题的第二个独立实例。
//
// RenderRoute 类本身只是把 options 字段原样赋值到实例上（含 type: 'render' 常量
// 字段和 before 的默认值 []），服务端渲染逻辑只读取 type/path/entry/layout/before
// 这几个字段，plain object 与真正的类实例在运行时完全等价。
export interface RenderRouteLike {
  readonly type: 'render';
  path: string;
  entry: RenderRouteOptions['entry'];
  layout?: string;
  before: never[];
  /** vite-plugin 0.4.7 起 RenderRoute 新增的字段，构造函数默认 false（不做构建期静态生成）。 */
  prerender: boolean;
  /** 是否从预渲染页面继续爬取同源链接；本路由表不做静态生成，保持 false。 */
  crawl: boolean;
}

function renderRoute(options: { path: string; entry: string; layout?: string }): RenderRouteLike {
  return { type: 'render', path: options.path, entry: options.entry, layout: options.layout, before: [], prerender: false, crawl: false };
}

export const routes = [
  renderRoute({ path: '/', entry: '/src/pages/index.tsrx' }),
  renderRoute({ path: '/basic/button', entry: '/src/pages/basic/button.tsrx' }),
  renderRoute({ path: '/basic/divider', entry: '/src/pages/basic/divider.tsrx' }),
  renderRoute({ path: '/basic/space', entry: '/src/pages/basic/space.tsrx' }),
  renderRoute({ path: '/basic/grid', entry: '/src/pages/basic/grid.tsrx' }),
  renderRoute({ path: '/basic/layout', entry: '/src/pages/basic/layout.tsrx' }),
  renderRoute({ path: '/basic/typography', entry: '/src/pages/basic/typography.tsrx' }),
  renderRoute({ path: '/basic/icon-button', entry: '/src/pages/basic/icon-button.tsrx' }),
  renderRoute({ path: '/basic/float-button', entry: '/src/pages/basic/float-button.tsrx' }),
  renderRoute({ path: '/basic/resizable', entry: '/src/pages/basic/resizable.tsrx' }),
  renderRoute({ path: '/basic/drag-move', entry: '/src/pages/basic/drag-move.tsrx' }),
  renderRoute({ path: '/basic/hotkeys', entry: '/src/pages/basic/hotkeys.tsrx' }),
  renderRoute({ path: '/input/input', entry: '/src/pages/input/input.tsrx' }),
  renderRoute({ path: '/input/switch', entry: '/src/pages/input/switch.tsrx' }),
  renderRoute({ path: '/input/checkbox', entry: '/src/pages/input/checkbox.tsrx' }),
  renderRoute({ path: '/input/radio', entry: '/src/pages/input/radio.tsrx' }),
  renderRoute({ path: '/input/input-number', entry: '/src/pages/input/input-number.tsrx' }),
  renderRoute({ path: '/input/select', entry: '/src/pages/input/select.tsrx' }),
  renderRoute({ path: '/input/auto-complete', entry: '/src/pages/input/auto-complete.tsrx' }),
  renderRoute({ path: '/input/cascader', entry: '/src/pages/input/cascader.tsrx' }),
  renderRoute({ path: '/input/color-picker', entry: '/src/pages/input/color-picker.tsrx' }),
  renderRoute({ path: '/input/date-picker', entry: '/src/pages/input/date-picker.tsrx' }),
  renderRoute({ path: '/input/pin-code', entry: '/src/pages/input/pin-code.tsrx' }),
  renderRoute({ path: '/input/rating', entry: '/src/pages/input/rating.tsrx' }),
  renderRoute({ path: '/input/slider', entry: '/src/pages/input/slider.tsrx' }),
  renderRoute({ path: '/input/form', entry: '/src/pages/input/form.tsrx' }),
  renderRoute({ path: '/navigation/breadcrumb', entry: '/src/pages/navigation/breadcrumb.tsrx' }),
  renderRoute({ path: '/navigation/anchor', entry: '/src/pages/navigation/anchor.tsrx' }),
  renderRoute({ path: '/navigation/back-top', entry: '/src/pages/navigation/back-top.tsrx' }),
  renderRoute({ path: '/navigation/pagination', entry: '/src/pages/navigation/pagination.tsrx' }),
  renderRoute({ path: '/navigation/steps', entry: '/src/pages/navigation/steps.tsrx' }),
  renderRoute({ path: '/navigation/tree', entry: '/src/pages/navigation/tree.tsrx' }),
  renderRoute({ path: '/show/tag', entry: '/src/pages/show/tag.tsrx' }),
  renderRoute({ path: '/show/avatar', entry: '/src/pages/show/avatar.tsrx' }),
  renderRoute({ path: '/show/tooltip', entry: '/src/pages/show/tooltip.tsrx' }),
  renderRoute({ path: '/show/popover', entry: '/src/pages/show/popover.tsrx' }),
  renderRoute({ path: '/show/dropdown', entry: '/src/pages/show/dropdown.tsrx' }),
  renderRoute({ path: '/feedback/skeleton', entry: '/src/pages/feedback/skeleton.tsrx' }),
  renderRoute({ path: '/feedback/banner', entry: '/src/pages/feedback/banner.tsrx' }),
  renderRoute({ path: '/feedback/feedback', entry: '/src/pages/feedback/feedback.tsrx' }),
  renderRoute({ path: '/feedback/notification', entry: '/src/pages/feedback/notification.tsrx' }),
  renderRoute({ path: '/feedback/popconfirm', entry: '/src/pages/feedback/popconfirm.tsrx' }),
  renderRoute({ path: '/feedback/progress', entry: '/src/pages/feedback/progress.tsrx' }),
  renderRoute({ path: '/feedback/spin', entry: '/src/pages/feedback/spin.tsrx' }),
  renderRoute({ path: '/feedback/toast', entry: '/src/pages/feedback/toast.tsrx' }),
  renderRoute({ path: '/navigation/navigation', entry: '/src/pages/navigation/navigation.tsrx' }),
  renderRoute({ path: '/navigation/tabs', entry: '/src/pages/navigation/tabs.tsrx' }),
  renderRoute({ path: '/input/tag-input', entry: '/src/pages/input/tag-input.tsrx' }),
  renderRoute({ path: '/input/text-area', entry: '/src/pages/input/text-area.tsrx' }),
  renderRoute({ path: '/input/time-picker', entry: '/src/pages/input/time-picker.tsrx' }),
  renderRoute({ path: '/input/transfer', entry: '/src/pages/input/transfer.tsrx' }),
  renderRoute({ path: '/input/tree-select', entry: '/src/pages/input/tree-select.tsrx' }),
  renderRoute({ path: '/input/upload', entry: '/src/pages/input/upload.tsrx' }),
  renderRoute({ path: '/other/config-provider', entry: '/src/pages/other/config-provider.tsrx' }),
  renderRoute({ path: '/show/audio-player', entry: '/src/pages/show/audio-player.tsrx' }),
  renderRoute({ path: '/show/badge', entry: '/src/pages/show/badge.tsrx' }),
  renderRoute({ path: '/show/calendar', entry: '/src/pages/show/calendar.tsrx' }),
  renderRoute({ path: '/show/card', entry: '/src/pages/show/card.tsrx' }),
  renderRoute({ path: '/show/carousel', entry: '/src/pages/show/carousel.tsrx' }),
  renderRoute({ path: '/show/collapse', entry: '/src/pages/show/collapse.tsrx' }),
  renderRoute({ path: '/show/collapsible', entry: '/src/pages/show/collapsible.tsrx' }),
  renderRoute({ path: '/show/cropper', entry: '/src/pages/show/cropper.tsrx' }),
  renderRoute({ path: '/show/descriptions', entry: '/src/pages/show/descriptions.tsrx' }),
  renderRoute({ path: '/show/empty', entry: '/src/pages/show/empty.tsrx' }),
  renderRoute({ path: '/show/highlight', entry: '/src/pages/show/highlight.tsrx' }),
  renderRoute({ path: '/show/image', entry: '/src/pages/show/image.tsrx' }),
  renderRoute({ path: '/show/list', entry: '/src/pages/show/list.tsrx' }),
  renderRoute({ path: '/show/timeline', entry: '/src/pages/show/timeline.tsrx' }),
  renderRoute({ path: '/show/code-highlight', entry: '/src/pages/show/code-highlight.tsrx' }),
  renderRoute({ path: '/show/markdown-render', entry: '/src/pages/show/markdown-render.tsrx' }),
  renderRoute({ path: '/show/json-viewer', entry: '/src/pages/show/json-viewer.tsrx' }),
  renderRoute({ path: '/show/overflow-list', entry: '/src/pages/show/overflow-list.tsrx' }),
  renderRoute({ path: '/show/scroll-list', entry: '/src/pages/show/scroll-list.tsrx' }),
  renderRoute({ path: '/show/user-guide', entry: '/src/pages/show/user-guide.tsrx' }),
  renderRoute({ path: '/show/lottie', entry: '/src/pages/show/lottie.tsrx' }),
  renderRoute({ path: '/show/video-player', entry: '/src/pages/show/video-player.tsrx' }),
  renderRoute({ path: '/show/modal', entry: '/src/pages/show/modal.tsrx' }),
  renderRoute({ path: '/show/side-sheet', entry: '/src/pages/show/side-sheet.tsrx' }),
  renderRoute({ path: '/show/table', entry: '/src/pages/show/table.tsrx' }),
  renderRoute({ path: '/show/chat', entry: '/src/pages/show/chat.tsrx' }),
  renderRoute({ path: '/show/sidebar', entry: '/src/pages/show/sidebar.tsrx' }),
  renderRoute({ path: '/show/chart', entry: '/src/pages/show/chart.tsrx' }),
  renderRoute({ path: '/show/ai-chat-input', entry: '/src/pages/show/ai-chat-input.tsrx' }),
  renderRoute({ path: '/show/ai-chat-dialogue', entry: '/src/pages/show/ai-chat-dialogue.tsrx' }),
];
