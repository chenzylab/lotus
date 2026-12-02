---
title: Tree 树形控件
category: 导航类
---

用于对树状结构的数据进行浏览、选择等操作。支持单选/多选三态级联（含 `checkRelation='unRelated'` 三态解除、`disableStrictly` 级联隔离 disabled 后代）、搜索过滤、异步懒加载、拖拽排序、大数据量虚拟滚动、directory 文件夹风格、完全自定义渲染。

## 代码演示

### 如何引入

```tsrx
import { Tree } from '@lotus/ripple';
```

### 基本用法

```tsrx demo
../../src/demos/navigation/tree/basic.tsrx
```

### 多选（三态级联）

`multiple` 开启多选，父子节点选中态自动三态级联（父节点部分子节点选中时显示 indeterminate）。

```tsrx demo
../../src/demos/navigation/tree/multiple.tsrx
```

### 搜索过滤

`filterTreeNode` 开启搜索：`true` 走内置的 label 包含匹配，传入函数 `(input, label, node) => boolean` 则完全自定义匹配逻辑。`showFilteredOnly` 只展示匹配到的节点（及其祖先路径），不匹配的节点整体隐藏而非置灰。

```tsrx demo
../../src/demos/navigation/tree/search.tsrx
```

### 异步懒加载

`loadData` 返回 `Promise<TreeNodeData[]>`，首次展开无 `children` 的节点时触发调用，`onLoad` 在数据加载完成后触发。`loadedKeys` 可受控传入，标记为已加载的节点展开时不再触发 `loadData`。

```tsrx demo
../../src/demos/navigation/tree/lazy.tsrx
```

### 三态解除 / 级联隔离 / directory 风格

`checkRelation='unRelated'` 让多选三态解除，父子选中状态互相独立；`disableStrictly` 让级联操作跳过 disabled 后代（disabled 节点选中状态独立，不受父节点批量操作影响）；`directory` 展示文件夹/文件风格图标，配合 `expandAction='click'` 可整行点击同时触发选中与展开。

```tsrx demo
../../src/demos/navigation/tree/advanced.tsrx
```

### 拖拽排序

`draggable` 开启拖拽，`onDrop` 等回调只提供拖拽信息（`dragNode`/`dropPosition`/`dropToGap`），实际的 `treeData` 重排由使用方在回调里自行完成（对齐 Semi 本身的设计）。

```tsrx demo
../../src/demos/navigation/tree/drag.tsrx
```

`draggable` 与 `renderFullLabel` 可组合使用：库在自定义内容外提供一个稳定的块级拖拽宿主，自动接入六个拖拽事件，调用方无需手工绑定。悬停位置按宿主的真实矩形计算，拖拽状态类仍通过 `props.className` 传入；`autoExpandWhenDragEnter`、`hideDraggingNode` 和禁用源沿用现有处理。示例记录回调和原始节点身份，不自行重排数据。

自定义内容应保持正常文档流，让宿主具有实际行高；虚拟模式仍要求内容符合 `itemSize` 的固定行高。宿主会增加一层 DOM，与 Semi 在返回根元素上注入属性的方式不同；未开启拖拽时宿主使用 `display: contents`。库尚未提供键盘拖拽排序，这次只补齐指针拖拽接线，不代表完整无障碍验收。

```tsrx demo
../../src/demos/navigation/tree/full-label-drag.tsrx
```

### 自定义字段名映射

数据源字段名不是标准的 `key`/`label`/`children` 时，用 `keyMaps` 声明映射关系，不需要预先转换数据结构。

```tsrx demo
../../src/demos/navigation/tree/key-maps.tsrx
```

节点 `icon` 优先于全树 `icon`，全树图标仍可通过函数读取原始节点；两者均未提供时使用 directory 默认图标。`expandIcon` 支持渲染内容或函数，函数参数为 `{ class, expanded, onClick }`；自定义内容不会自动旋转，展开状态由函数参数反映。加载时优先显示加载图标，叶节点保留展开占位。

```tsrx demo
../../src/demos/navigation/tree/icons.tsrx
```

`renderFullLabel` 参数中的 `expandIcon` 现在是与默认行共用的完整展开控件，可直接写 `{props.expandIcon}`，包含点击接线、默认箭头方向、函数图标参数、加载图标和叶节点占位。不要再把它当作原始函数调用，也不必再包一层 `props.onExpand`。加载态会停止冒泡，不重复触发加载或行选择；显式 `isLeaf=true` 不显示展开入口，未指定 isLeaf 的异步节点加载为空后也显示占位，显式 `isLeaf=false` 则继续保留入口。

```tsrx demo
../../src/demos/navigation/tree/full-label-icon.tsrx
```

函数图标继续使用 lotus 的 `{ class, expanded, onClick }` 参数；静态内容保留自身事件处理，并通过外层控件接入展开，不复制 Semi 的 React 元素克隆。自定义整行的 ARIA 和键盘接线仍由调用方负责。整页文档/API 的全量对齐仍需独立评估；整行拖拽见上方示例，没有增加 `TreeNode` 静态入口。

单选重复点击已选节点会保留选中，并再次通知 `onSelect(key, true, node)`，不重复触发 `onChange`；这替换了原先再次点击取消的行为。多选勾选/取消均先通知操作节点的 `onSelect`，再通知 `onChange`，后者仍遵循级联与值归并规则。受控 `value` 暂不回写时界面保留外部值，可通过示例中的“应用候选值”检查回写结果；`onChangeWithObject` 不改变 `onSelect` 的 key/原始节点口径。

```tsrx demo
../../src/demos/navigation/tree/selection-events.tsrx
```

`renderFullLabel` 的 `onClick` 与默认行共用选择/展开处理：`expandAction="click"` 时先选择再展开，`"doubleClick"` 时由 `onDoubleClick` 展开，`false` 时只由 `onExpand` 展开。`"doubleClick"` 模式的行点击采用 500ms 静默窗口：首次立即选择，窗口内每次点击都延长等待、但不重复选择，也没有尾随通知；双击回调先于展开。因此双击多选行只勾选一次。每行独立计时，同 key 数据更新保留窗口，节点卸载后重新挂载则重新计时。默认行的键盘选择与 checkbox 独立操作仍即时执行；自定义行转发到 `props.onClick` 的键盘操作遵循同一窗口，可用 `props.onCheck` 单独接线勾选。独立开关调用 `onExpand` 会停止冒泡，避免同时触发行点击。禁用节点不能选择，但仍允许展开浏览后代。受控 `expandedKeys` 暂不回写时保留外部展开状态。

```tsrx demo
../../src/demos/navigation/tree/full-label-expand.tsrx
```

默认、虚拟与多选双击示例：

```tsrx demo
../../src/demos/navigation/tree/double-click.tsrx
```

多选自定义行通过 `props.onCheck` 接线独立勾选控件。它接受 `MouseEvent | KeyboardEvent`，会停止可操作勾选事件的冒泡，避免同时触发整行 `onClick`；每次勾选只通知一次 `onSelect`→`onChange`，不展开节点，也不进入或占用双击模式的行选择窗口。单选模式不提供 `onCheck`。键盘转发时由调用方 `preventDefault()` 阻止原生按钮再次合成点击，禁用状态、控件名称及 `aria-checked` 同样由调用方提供。受控 `value` 暂不回写时仍保持外部勾选值。

```tsrx demo
../../src/demos/navigation/tree/full-label-check.tsrx
```

示例使用公开的 `TreeRenderFullLabelProps`，显式提供整行 ARIA 和 Enter/Space 转发；库不会自动向自定义内容注入这些属性。自定义行在同一次挂载内保留 DOM，选择、展开及同 key 数据替换不会重置行内未受控输入或键盘焦点。

`renderFullLabel` 在行挂载时调用一次，参数中的 `data`、`level`、`className`、`style`、`checkStatus`、`expandStatus`、`filtered` 和 `searchWord` 通过 getter 提供最新值。在 JSX 属性/插值中直接读取，或用 `track(() => ...)` 派生；在回调 setup 中解构字段、展开对象或保存普通局部变量会得到当时的快照。示例中的 `hasChildren` 使用派生状态，更新同 key 节点后标签和事件数据仍读取最新节点。普通对象原地修改仍需通过响应式数据源通知更新。

`filtered` 表示节点自身命中，搜索结果里保留的祖先或后代不因此自动变为命中；`searchWord` 是当前搜索输入。清空后分别为 `false` 和空字符串，支持自定义筛选与 keyMaps。数据更新会重新计算匹配，存活的自定义行仍保留 DOM 与未受控输入。

```tsrx demo
../../src/demos/navigation/tree/full-label-search.tsrx
```

单项样式的源码核对：Semi 的数据 `className` 未参与节点行类名计算，数据 `style` 也被布局样式覆盖，lotus 不把这两个字段声明为已对齐的单项 API。需要自定义外观时，通过 `renderFullLabel` 的 JSX 在调用方显式消费数据，并保留库提供的状态类与缩进样式。

节点被过滤、随祖先收起而移除、滚出虚拟窗口或改变 key 时会卸载，不保证跨卸载保留输入。自定义内容自身的条件分支也可卸载局部 DOM，受控输入仍由外部 value 决定。自动拖拽接线、完整 `expandIcon` 控件和双击选择防抖已补齐，见上方示例；键盘拖拽与完整自定义行无障碍仍需独立验收。

## API 参考

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| aria-label | 设置 aria-label 属性 | string | - |
| autoExpandParent | 搜索/受控展开时是否自动展开匹配节点的祖先路径 | boolean | `true` |
| autoExpandWhenDragEnter | 拖拽悬停在节点上时是否自动展开该节点 | boolean | `false` |
| autoMergeValue | 多选：父节点全部子孙都选中时，value 只保留父 key | boolean | `true` |
| blockNode | 节点内容是否占满一行（增大点击区域） | boolean | `true` |
| checkRelation | 多选三态级联开关，`'unRelated'` 时选中态互相独立 | `'related' \| 'unRelated'` | `'related'` |
| class | 类名 | string | - |
| defaultExpandAll | 是否默认展开全部节点 | boolean | `false` |
| defaultExpandedKeys | 非受控模式下的默认展开节点 key 数组 | string[] | - |
| defaultValue | 非受控模式下的默认选中值（多选时为数组） | `string \| string[]` | - |
| directory | 文件夹风格：无自定义 icon 时自动展示文件夹/文件图标 | boolean | `false` |
| disableStrictly | 多选级联是否严格隔离 disabled 后代 | boolean | `false` |
| disabled | 是否整体禁用 | boolean | `false` |
| draggable | 是否支持拖拽节点 | boolean | `false` |
| emptyContent | 无数据/搜索无结果时的自定义展示内容 | any | - |
| expandAction | 触发展开/收起的方式：`'click'` 整行可点（同时触发选中），`'doubleClick'` 双击展开，`false` 只能点展开图标 | `'click' \| 'doubleClick' \| false` | `false` |
| expandIcon | 自定义展开图标；函数接收 `{ class, expanded, onClick }`，自定义内容不自动旋转，加载态优先 | `any \| ((props: TreeExpandIconProps) => any)` | - |
| expandedKeys | 受控的展开节点 key 数组 | string[] | - |
| filterTreeNode | 开启搜索过滤：`true` 走内置包含匹配，函数则自定义匹配逻辑 | `boolean \| ((input: string, label: string, node: TreeNodeData) => boolean)` | - |
| hideDraggingNode | 拖拽时是否隐藏原节点的拖拽镜像 | boolean | `false` |
| icon | 全树默认节点图标，支持函数形式接收 `(node: TreeNodeData)`；单项 icon 优先 | `any \| ((node) => any)` | - |
| keyMaps | 自定义字段名映射，适配字段名不是 `key`/`label`/`value`/`children`/`disabled`/`isLeaf`/`icon` 的数据源 | `{ key?, label?, value?, disabled?, children?, isLeaf?, icon? }` | - |
| leafOnly | 多选：value 只保留叶子节点 key，优先级高于 `autoMergeValue` | boolean | `false` |
| loadData | 异步加载子节点，返回 `Promise<TreeNodeData[]>` | `(node: TreeNodeData) => Promise<TreeNodeData[]>` | - |
| loadedKeys | 受控的已加载节点 key 数组，标记的节点展开不再触发 `loadData` | string[] | - |
| multiple | 是否多选（三态级联） | boolean | `false` |
| onChangeWithObject | `onChange` 回调传节点数据（对象/对象数组）而非 key | boolean | `false` |
| renderFullLabel | 完全自定义整行节点渲染，替换默认的展开开关+checkbox+label 结构；onClick 遵循 expandAction | `(props: TreeRenderFullLabelProps) => any` | - |
| renderLabel | 自定义节点文案渲染 | `(label: any, node: TreeNodeData) => any` | - |
| searchRender | 自定义搜索框渲染，传 `false` 完全隐藏搜索框 | `boolean \| ((props) => any)` | - |
| searchPlaceholder | 搜索框占位文字（`filterTreeNode` 开启时生效） | string | 本地化默认值 |
| showFilteredOnly | 只展示搜索匹配的节点及其祖先路径 | boolean | `false` |
| showLine | 是否用连线展示层级关系 | boolean | `false` |
| style | 自定义样式 | object | - |
| treeData | 树形数据 | `TreeNodeData[]` | 必填 |
| treeNodeFilterProp | 搜索匹配的节点字段名 | string | `'label'` |
| value | 受控的选中值（多选时为数组） | `string \| string[]` | - |
| virtualize | 大数据量场景下开启固定行高虚拟滚动 | `{ height?: number; itemSize: number }` | - |
| onChange | 选中值变化时的回调 | `(value) => void` | - |
| onContextMenu | 右键节点时的回调 | `(event: MouseEvent, node: TreeNodeData) => void` | - |
| onDoubleClick | 双击节点时的回调 | `(event: MouseEvent, node: TreeNodeData) => void` | - |
| onDragEnd / onDragEnter / onDragLeave / onDragOver / onDragStart / onDrop | 拖拽生命周期回调，均携带 `{ event, node, dragNode?, dragNodesKeys?, dropPosition?, dropToGap? }` | `(info) => void` | - |
| onExpand | 展开/收起节点时的回调 | `(expandedKeys: string[], info: { expanded: boolean; node: TreeNodeData }) => void` | - |
| onLoad | 异步子节点加载完成后的回调 | `(loadedKeys: string[], node: TreeNodeData) => void` | - |
| onSearch | 搜索框输入变化时的回调，第二个参数是搜索匹配节点的祖先展开 key 列表 | `(input: string, filteredExpandedKeys: string[]) => void` | - |
| onSelect | 单选选择及多选勾选/取消的回调，先于 onChange；单选重复选择仅通知本回调 | `(selectedKey: string, selected: boolean, node: TreeNodeData) => void` | - |

`TreeNodeData` 结构：`{ key, label, value?, icon?, disabled?, isLeaf?, children? }`（传 `keyMaps` 时对应字段名可以不同）。

> 明确不做：`treeDataSimpleJson`（简化 JSON 转 treeData）——这是 Semi 为兼容历史数据格式提供的便捷层，lotus 直接要求标准 `TreeNodeData`/`keyMaps` 结构，不需要额外的格式转换。

## Accessibility

- 根容器携带 `role="tree"`，多选模式下额外携带 `aria-multiselectable={true}`。
- 每个节点携带 `role="treeitem"`、`aria-level`（从 1 开始）、`aria-expanded`（仅有子节点或配置了 `loadData` 的节点才设置）、`aria-selected`（单选态反映 `selectedKey`，多选态反映 `checkedKeys`）、`aria-disabled`（节点或整树 `disabled` 时设置）、`aria-label`（取自节点 `label`）。
- 多选模式下每个节点的 `Checkbox` 携带来自节点 `label` 的 `aria-label`。
- 搜索框的清除按钮携带来自 `@lotus/locale` 的 `Tree.clearSearch` 本地化 `aria-label`。
- `renderFullLabel` 完全自定义渲染时，无障碍语义需调用方自行保证。

## 设计变量

- `--lotus-color-bg-1`（面板背景）
- `--lotus-color-fill-0` / `-fill-1`（节点 hover/选中态背景）
- `--lotus-color-text-0` / `-text-2`
- `--lotus-color-disabled-text`
- `--lotus-color-border`
- `--lotus-height-control-default`
- `--lotus-spacing-base` / `-tight`
- `--lotus-border-radius-small`
- `--lotus-border-width-control`
