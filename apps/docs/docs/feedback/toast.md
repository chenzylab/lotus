---
title: Toast 提示
category: 反馈类
---

顶部居中的轻量级反馈提示，通过命令式 API 调用触发，由用户操作触发，用于展示操作结果状态。

## 代码演示

### 如何引入

```tsrx
import { Toast } from '@lotus/ripple';
```

### 基本用法

`Toast` 是默认的命令式 API：调用 `Toast.info()`/`Toast.success()`/`Toast.warning()`/`Toast.error()` 即可弹出提示，首次调用时懒挂载，之后按父容器复用 root，无需在组件树中放置 `<Toast>` 标签。参数可以是纯字符串，也可以是 `ToastOptions` 对象；需要独立配置和生命周期时使用 `ToastFactory.create()`。

```tsrx demo
../../src/demos/feedback/toast/basic.tsrx
```

### 堆叠展示

`stack: true` 时同屏多条 Toast 会折叠堆叠，鼠标悬停展开，避免同时弹出多条时互相遮挡或过度打扰。

```tsrx demo
../../src/demos/feedback/toast/stack.tsrx
```

### 填充样式与最大宽度

`theme` 支持 `normal`（默认）与 `light`；`textMaxWidth` 控制内容最大宽度。

```tsrx demo
../../src/demos/feedback/toast/theme.tsrx
```

### 创建不同配置 Toast

如果应用中需要使用不同配置的 Toast，可以通过 `ToastFactory.create(config)` 创建独立 API。每个实例都支持 `info`、`success`、`warning`、`error`、`close`、`config`、`destroyAll`；创建时不挂载 DOM，首次展示才挂载。

```tsrx demo
../../src/demos/feedback/toast/factory.tsrx
```

示例中 A、B 与默认 Toast 使用相同 ID，配置、关闭及销毁互不影响。同一父容器下的不同实例仍各自挂载；同一实例可向多个父容器展示，`destroyAll()` 会清理它自己的全部队列、计时器及 roots，并保留实例配置供下次使用。批量销毁沿用现有行为，不逐条调用 `onClose`。

`getPopupContainer` 改变 DOM 挂载位置，Toast wrapper 仍使用 fixed 定位。实例配置改变默认容器只影响后续新消息，不迁移已有消息。同实例重复 ID 会更新原队列、重启计时；即使传入另一容器，也不会复制该消息。自动关闭、关闭按钮及 `close(id)` 后，ID 立即释放，关闭回调可以同步重新打开同 ID。

lotus 当前未提供 Semi 的 React `useToast/contextHolder`；工厂隔离不表示继承调用位置的 Context。

## API 参考

### Toast 静态方法

| 方法 | 说明 | 类型 |
| --- | --- | --- |
| Toast.info | 展示 info 类型提示 | `(opts: ToastOptions \| string) => string` |
| Toast.success | 展示 success 类型提示 | `(opts: ToastOptions \| string) => string` |
| Toast.warning | 展示 warning 类型提示 | `(opts: ToastOptions \| string) => string` |
| Toast.error | 展示 error 类型提示 | `(opts: ToastOptions \| string) => string` |
| Toast.close | 关闭指定 id 的提示 | `(id: string) => void` |
| Toast.config | 设置所属实例默认配置；位置与 zIndex 实时更新该实例已挂载 roots，theme/duration 仅用于之后的消息，getPopupContainer 仅用于之后的新消息 | `(config: ToastConfig) => void` |
| Toast.destroyAll | 清空所属实例全部提示和计时器并卸载其 roots，保留配置；不逐条调用 onClose | `() => void` |
| ToastFactory.create | 创建独立配置和生命周期的 Toast API；返回值具备上述全部方法 | `(config?: ToastConfig) => ToastApi` |

所有 `open` 类方法返回该条提示的 `id`，可用于后续 `Toast.close(id)`。

### ToastOptions

Semi 文档："Toast Options 支持以下 API 及 Config 中的 API"。`top`/`bottom`/`left`/`right`/`zIndex` 可以在单次调用中传入，并更新所属实例所有已挂载 roots 的位置配置；同一 root 内的消息共享位置。该更新保留至后续配置覆盖，不影响其他实例。

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| bottom | 更新所属实例的 bottom 配置，保留至后续覆盖 | number \| string | 无 |
| content | 提示内容（必填） | any | 必填 |
| duration | 自动关闭时长（秒），传 `0` 时不自动关闭 | number | `3` |
| getPopupContainer | 指定父级 DOM，优先于实例默认；返回 null 时回退 body。已有 ID 更新时保留原队列 | `() => HTMLElement \| null` | 实例默认或 `document.body` |
| icon | 自定义图标 | any | - |
| id | 自定义 id，用于后续手动 `close` | string | 自动生成 |
| left | 覆盖弹出位置 left | number \| string | 无 |
| right | 覆盖弹出位置 right | number \| string | 无 |
| showClose | 是否展示关闭按钮 | boolean | `false` |
| stack | 是否加入堆叠折叠展示 | boolean | `false` |
| textMaxWidth | 内容的最大宽度 | number \| string | `450` |
| theme | 填充样式 | `'normal'` \| `'light'` | `'normal'` |
| top | 覆盖弹出位置 top | number \| string | 无 |
| zIndex | 弹层 z-index | number | 无 |
| onClose | 提示关闭时的回调（主动点击关闭、`duration` 到时自动关闭都会触发） | `() => void` | - |

### ToastConfig

`Toast.config()`、工厂初始配置及工厂实例的 `config()` 接受的对象，字段均可选。公开的 `ToastGlobalConfig` 是不含 DOM 回调的基础类型；`ToastConfig` 在其上追加 `getPopupContainer`。`ToastTheme`、`ToastOptions` 和 `ToastApi` 也从包根入口公开。

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| bottom | 弹出位置 bottom 默认值 | number \| string | 无 |
| duration | 自动关闭时长（秒）默认值 | number | 无 |
| getPopupContainer | 指定默认父级 DOM，返回 null 时回退 body；修改后不迁移已有消息 | `() => HTMLElement \| null` | `() => document.body` |
| left | 弹出位置 left 默认值 | number \| string | 无 |
| right | 弹出位置 right 默认值 | number \| string | 无 |
| theme | 填充样式默认值 | `'normal'` \| `'light'` | 无 |
| top | 弹出位置 top 默认值 | number \| string | 无 |
| zIndex | 弹层 z-index 默认值 | number | 无 |

## Accessibility

- 每条提示携带 `role="alert"`，屏幕阅读器会在提示出现时主动播报。
- 关闭按钮的可访问名称来自 `@lotus/locale` 的 `Toast.close`，独立挂载时默认回退 `zhCN`。当前未提供消费调用位置 Context 的 holder API。

## 设计变量

- `--lotus-color-bg-1`
- `--lotus-shadow-elevated`
- `--lotus-color-success` / `-warning` / `-danger` / `-primary`（各类型图标颜色）
- `--lotus-color-text-0` / `-text-1`
- `--lotus-z-toast`
- `--lotus-border-radius-medium`
