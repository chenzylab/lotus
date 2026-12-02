---
title: TreeSelect 树形选择器
category: 输入类
---

从树形结构数据中选择单个或多个值，弹出面板内交互与 `Tree` 一致（展开/收起、三态级联多选、搜索过滤、异步懒加载），但外观是选择器触发器 + 下拉面板。

## 代码演示

### 如何引入

```tsrx
import { TreeSelect } from '@lotus/ripple';
```

### 基本用法

```tsrx demo
../../src/demos/input/tree-select/basic.tsrx
```

### 多选（三态级联）

`multiple` 开启多选，父子节点三态级联；`maxTagCount` 超出后折叠为 "+N"。

```tsrx demo
../../src/demos/input/tree-select/multiple.tsrx
```

### 搜索

`filterTreeNode` 开启搜索：`true` 走内置包含匹配，传入函数则自定义匹配逻辑。`treeNodeFilterProp` 默认 `'label'`，此时使用 `keyMaps.label` 映射；指定其它字段（例如 `'code'`）时优先按该字段搜索，不改变树行标签或选中项展示。输入、清空及搜索中替换 `treeData` 均采用同一规则，lotus 不复刻 Semi 数据更新路径遗漏 label 映射的差异。

lotus 的函数过滤器接收 `(input, target, node)`：第二参始终为 `String(字段值 ?? '')`，第三参保留原始节点引用；数字和对象按字符串匹配，空值/缺失值转为空字符串，不提取 JSX 的渲染文字。内置匹配忽略大小写，不 trim；空词跳过过滤，不调用函数过滤器。Semi 运行时会向函数过滤器传入字段原值，lotus 当前保留已有字符串契约。下面示例在触发器按 F2 替换数据，可观察非空搜索下的命中变化。

```tsrx demo
../../src/demos/input/tree-select/filter-field.tsrx
```

```tsrx demo
../../src/demos/input/tree-select/search.tsrx
```

默认标签只在字符串标签自身命中且搜索词非空时高亮，忽略大小写并按字面词匹配所有出现位置；特殊字符不是正则表达式，不 trim 搜索原文。仅因祖先或后代关系可见的节点不自动高亮，数字和 JSX 标签保持原样；自定义过滤可以按 code 命中，此时标签中没有搜索词就不生成高亮片段。`renderLabel(label, node, searchWord)` 接收映射后的树行标签、原始节点及当前搜索原文（空搜索为 `''`），返回内容接管默认高亮。普通标签回调在 label、原始节点对象或搜索词变化时重新挂载内容，字符串参数不是 getter；未变化的标签在键盘高亮移动时保留 DOM，但不能据此保证搜索切换时保留标签内部备注或焦点。需要存活行内交互状态时使用 `renderFullLabel` 的动态 getter 接口，它仍完全接管整行。树行 label 由 `keyMaps.label` 映射；`treeNodeLabelProp` 只控制默认选中项展示，显式 `keyMaps.label` 优先。F2 更新示例时请在触发器上按键，浮层内容使用 portal 挂载。

```tsrx demo
../../src/demos/input/tree-select/label-search.tsrx
```

`searchPosition="trigger"` 将搜索输入放在默认触发器中，需同时开启 `filterTreeNode`。单选空词且面板关闭时通过输入占位显示当前已选标签；打开后显示 `searchPlaceholder`，搜索文本独立于选择值。多选保留已选标签并附加搜索输入，勾选后清词但保持面板打开；lotus 会随清词恢复完整可见列表，与 Semi 部分路径保留过滤缓存的细节不同。

```tsrx demo
../../src/demos/input/tree-select/trigger-search.tsrx
```

输入点击保持面板打开；上下键移动高亮、Enter 选择、Escape 关闭，左右键和空格保留给文本编辑，组合输入的 Enter 不用于选树节点。用户清空输入会通知 `onSearch('')`，选中/关闭导致的内部清词不额外通知。原生失焦本身不清词；外点、Escape、触发器关闭和单选选择关闭会清词，`clickToHide=false` 的单选保留搜索。搜索自动展开的祖先仍沿用 lotus 现有展开状态，不保证恢复 Semi 的关闭前展开快照。

`searchAutoFocus` 在 trigger 搜索启用且未禁用时初始化打开并聚焦；示例通过“挂载自动聚焦树选择”按钮演示，避免多个实例同时抢焦点。单选 `searchRender` 可替换输入框，回调每次挂载执行一次，`value` 为 getter，`onChange` 沿用 lotus 的原生 Event 契约；内置自动聚焦只查找原生 input，自定义其它可编辑节点自行管理焦点。`searchRender=false` 隐藏单选输入，多选 trigger 不使用该参数。`triggerRender` 完全替换默认展示，本批不为它注入输入或增加 `inputValue/onSearch` 参数。多选空输入 Backspace 删除标签、自由文本标签、完整输入法实机与整组件 ARIA 仍未在本批验收。

### 自定义渲染

`triggerRender` 完全自定义触发器；`renderSelectedItem` 自定义多选标签；`renderFullLabel` 完全自定义整行节点渲染。

```tsrx demo
../../src/demos/input/tree-select/render-custom.tsrx
```

多选整行渲染可将 `props.onCheck` 直接接到勾选控件的 `onClick`。它接受 `MouseEvent | KeyboardEvent`，在允许操作时停止冒泡，避免再次触发整行 `props.onClick`；一次操作只提交一次 `onChange`，不会因此关闭多选面板。键盘 Enter/Space 转发时，调用方需 `preventDefault()` 阻止原生按钮再次合成点击；控件名称、禁用状态和 `aria-checked` 同样由调用方提供。单选模式不提供 `onCheck`，多选本批不增加 `onSelect` 通知。

```tsrx demo
../../src/demos/input/tree-select/full-label-check.tsrx
```

此处使用公开的 `TreeSelectProps['renderFullLabel']` 参数类型。普通/虚拟、级联/独立勾选和受控暂停回写均可对照；应用受控候选按钮位于面板外，点击会关闭浮层，重新打开即可检查回写状态。自定义行对每个存活行实例仅调用一次回调；`level`、`className`、`data` 与 `checkStatus.checked/halfChecked` 通过 getter 更新。请保留参数对象，在 JSX 或响应式派生值中读取这些字段；setup 中解构或复制为普通变量会留下静态快照。完整展开控件与搜索参数见后面的专项示例；完整自定义行无障碍仍需独立核查，整页文档/API 尚未完成全量对齐。

当 `expandAction='click'` 时，将自定义行的 `props.onClick` 接到行容器，即可沿用默认行的“先选择、再展开/收起”路径；`false` 和 `'doubleClick'` 模式的单击仅选择，本例不提供完整双击展开接线。独立展开按钮接 `props.onExpand`，会停止冒泡且不选择；独立 `props.onCheck` 仍只勾选，不展开。与默认行一致，禁用父节点不能选择但可展开，普通叶节点不通知展开。单选默认 `clickToHide=true` 会关闭面板，再打开可查看本次展开；受控 `expandedKeys` 暂停回写时只提交候选，应用候选后才显示子节点。

```tsrx demo
../../src/demos/input/tree-select/full-label-expand.tsrx
```

示例中的原生行按钮通过 Enter/Space 合成真实 click，无需构造 MouseEvent；存活行的状态更新可保留按钮和连续键盘焦点。加载中重复操作与异步空叶行为见后面的完整展开控件示例。

下例在普通/虚拟行中保留 DOM、未受控备注和连续键盘焦点；同 key 数据替换后，标签、class、层级及事件读取最新对象，多选三态与受控回写继续响应。备注内按 F2 替换数据；受控模式按 F3 外部勾选叶节点、F4 应用最近候选；F6 替换 key，F7 将父节点移入已展开的外层节点，F8 禁用父节点。F7 保持可见 key 顺序，只改变层级；若中间态让行退出可见列表，仍会卸载。新增祖先且改变可见 key 序列时的行复用尚未保证；key 更换、折叠/过滤移除、虚拟滚出及面板卸载不保留备注，任意重排的焦点行为未单独验收。此稳定行示例未绑定双击入口，完整双击接线见下例。

```tsrx demo
../../src/demos/input/tree-select/full-label-stable.tsrx
```

将自定义行的 `props.onClick` 绑定到 `onClick`，将 `props.onDoubleClick` 绑定到原生 `onDblClick`，即可在 `expandAction='doubleClick'` 时双击展开。真实双击先产生两次 click：首击立即选择，后续点击延长逐行 500ms 静默窗口，不重复选择，也没有尾随通知；双击事件停止冒泡，仅在双击模式下展开。`false`、`click` 模式的双击仍包含两次单击，后者会先展开再收起，双击回调不额外展开。普通叶节点不展开，禁用父节点仍允许展开但不选择。

下例对照普通、虚拟、默认行、多选、受控和懒加载，统一设置 `clickToHide=false` 保持面板打开；单选默认会在首击选择后关闭面板，不能据此保证完整双击序列。受控 `value`/`expandedKeys` 暂停回写时只提交候选，应用后同步。同 key 数据替换保留窗口并读取最新对象，换 key 或面板重新挂载会建立新窗口。默认触发器的 Enter 键盘选择绕过行点击窗口；自定义原生按钮通过 Enter/Space 合成 click，遵循同一窗口并保留焦点。独立 `onCheck` 绕过且不占用、延长窗口，独立 `onExpand` 不选择。示例里的 `double:...:true` 标记真实浏览器事件的 `isTrusted`，不是新增整组件通知 API。

```tsrx demo
../../src/demos/input/tree-select/double-click.tsrx
```

下例将 `props.expandIcon` 直接放入自定义行，对照默认、静态和函数图标以及普通/虚拟、受控和懒加载。它是带独立交互的完整展开控件，点击不会选择整行；默认行和自定义行共用展开状态、加载态和叶占位。函数图标每个存活控件挂载时调用一次，请在 JSX 或派生值中读取 `props.expanded` getter，并使用 `props.className`、绑定 `props.onClick`；该回调停止冒泡，不会再触发外层控件而重复展开。静态图标由外层控件接管点击，本身不额外绑定展开处理器；lotus 不克隆静态节点覆盖其内部事件，带事件内容应改用函数形式。仅默认箭头自动旋转，自定义图标自行根据 expanded 展示状态。加载结果由备注中的 F4（子叶）、F6（空数组）、F5（失败）手动触发，默认行在触发器上操作相同按键；受控模式 F8 应用候选、F9 外部切换展开。

```tsrx demo
../../src/demos/input/tree-select/full-label-icon.tsrx
```

加载期间所有展开入口忽略重复操作，加载图标优先于静态/函数图标且点击不选择；整行仍可选择。失败清除加载态后可重试。`loadData` 沿用 lotus 的 `Promise<TreeNodeData[]>` 契约并写入子节点，与 Semi 由调用方更新数据的方式不同。空数组加载成功后，未声明 `isLeaf` 的节点变为叶占位，显式 `isLeaf=false` 保留展开控件；已成功加载的节点不重新请求，显式 `isLeaf=true` 不加载。字段映射同样参与判定。受控 `expandedKeys` 仅提交候选，回写或外部变化后控件同步；不保证加载过程中替换同 key 对象、卸载后异步结果或并发请求取消的行为。默认 span 展开控件的独立键盘入口及完整 ARIA 仍未验收；函数示例用原生按钮验证 Enter/Space 和连续焦点。

自定义行还可读取 `props.filtered` 与 `props.searchWord`：前者只表示节点自身满足过滤条件，后者始终为当前搜索输入原文，清空后分别为 `false` 与 `''`。仅因命中路径而可见的祖先、后代不自动视为命中；`showFilteredOnly` 只裁剪可见节点，不改变直接命中语义。自定义匹配函数可以按标签以外的字段命中，所以不保证标签中包含搜索词，高亮由整行渲染自行决定。

```tsrx demo
../../src/demos/input/tree-select/full-label-search.tsrx
```

搜索非空时的清除控件使用原生按钮，支持 Enter/Space；清除后输入与搜索参数复位，焦点回到搜索框。两个搜索字段同样通过 getter 更新，请在 JSX 或派生值中读取。示例覆盖普通/虚拟、仅匹配、映射字段、自定义匹配与多选；备注中按 F2 更新同 key 标签、F3 移除命中。搜索切换与同 key 数据更新保留仍存活的行和备注；过滤移除、虚拟滚出或关闭面板会卸载行，不保留行内状态。远程搜索及整页文档/API 全量对齐仍未完成；过滤字段、默认标签高亮及 `renderLabel` 第三参见上方搜索示例。

### 自定义字段名映射

数据源字段名不是标准的 `key`/`label`/`children` 时，用 `keyMaps` 声明映射关系。

```tsrx demo
../../src/demos/input/tree-select/key-maps.tsrx
```

## API 参考

| 属性 | 说明 | 类型 | 默认值 |
| --- | --- | --- | --- |
| aria-label | 设置 aria-label 属性 | string | - |
| autoAdjustOverflow | 浮层超出视口时是否自动调整弹出方向 | boolean | `true` |
| autoExpandParent | 搜索/受控展开时是否自动展开匹配节点的祖先路径 | boolean | `true` |
| autoMergeValue | 多选：父全选时 value 只保留父 key，不逐一列出子孙 | boolean | `true` |
| borderless | 无边框模式 | boolean | `false` |
| checkRelation | 多选三态级联开关，`'unRelated'` 时选中态互相独立 | `'related' \| 'unRelated'` | `'related'` |
| class | 类名 | string | - |
| clearIcon | 自定义清除按钮图标 | any | - |
| clickToHide | 单选场景选中一个节点后是否自动关闭面板 | boolean | `true` |
| defaultExpandAll | 是否默认展开全部节点 | boolean | `false` |
| defaultExpandedKeys | 非受控模式下的默认展开节点 key 数组 | string[] | - |
| defaultOpen | 挂载时默认展开面板 | boolean | `false` |
| defaultValue | 非受控模式下的默认值（多选时为数组） | `string \| string[]` | - |
| disableStrictly | 多选场景勾选是否严格按 disabled 节点隔离级联（true 时 disabled 节点选中状态独立，不受父节点批量操作影响） | boolean | `false` |
| disabled | 是否禁用 | boolean | `false` |
| dropdownMargin | 浮层与触发器的间距微调 | number | - |
| expandAction | 触发展开/收起的方式：`'click'` 整行可点（同时触发选中），`'doubleClick'` 双击展开（首击选择一次），`false` 只能点展开图标 | `'click' \| 'doubleClick' \| false` | `false` |
| expandIcon | 自定义展开图标，支持函数形式接收 `(onClick, className, expanded)` | any | - |
| expandedKeys | 受控的展开节点 key 数组 | string[] | - |
| filterTreeNode | 开启搜索过滤：`true` 走内置包含匹配；函数第二参为过滤字段的字符串值，第三参为原始节点 | `boolean \| ((input: string, target: string, node: TreeNodeData) => boolean)` | `false` |
| getPopupContainer | 浮层挂载的目标容器 | `() => HTMLElement \| null` | - |
| insetLabel | 内嵌标签文案，渲染在触发器内部 | any | - |
| keyMaps | 自定义字段名映射，适配字段名不是 `key`/`label`/`value`/`children`/`disabled`/`isLeaf` 的数据源 | `{ key?, label?, value?, disabled?, children?, isLeaf? }` | - |
| leafOnly | 多选：value 只保留叶子节点 key，优先级高于 `autoMergeValue` | boolean | `false` |
| loadData | 异步加载子节点 | `(node: TreeNodeData) => Promise<TreeNodeData[]>` | - |
| maxTagCount | 多选标签超出该数量后折叠为 "+N" | number | - |
| multiple | 是否多选（三态级联） | boolean | `false` |
| outerTopSlot / outerBottomSlot | 面板上方/下方插槽 | any | - |
| placeholder | 占位提示文字 | any | - |
| position | 下拉浮层弹出方向 | `FloatingPosition` | - |
| preventScroll | 聚焦时是否阻止浏览器自动滚动到视口 | boolean | - |
| prefix / suffix | 触发器前缀/后缀内容 | any | - |
| renderFullLabel | 比 `renderLabel` 更完整的自定义渲染，替换整行内容 | `(props) => any` | - |
| renderLabel | 自定义节点文案渲染，接收映射后的树行 label、原始节点及当前搜索原文；空词为 `''`，接管默认高亮 | `(label: any, node: TreeNodeData, searchWord: string) => any` | - |
| renderSelectedItem | 多选标签自定义渲染，接收 `(node, { index, onClose })` | `(node, meta) => any` | - |
| restTagsPopoverProps | 折叠气泡 Popover 的透传配置 | object | - |
| searchAutoFocus | 仅 `filterTreeNode` 开启时生效；trigger 搜索初始化打开并聚焦，dropdown 搜索在面板打开后聚焦 | boolean | `false` |
| searchPlaceholder | 搜索框占位文字 | any | - |
| searchPosition | 搜索框位置，`'trigger'` 允许直接在触发器上输入过滤 | `'dropdown' \| 'trigger'` | `'dropdown'` |
| searchRender | 自定义 dropdown 或单选 trigger 搜索框，传 `false` 隐藏；多选 trigger 沿用内置输入。单选 trigger 的 value 为 getter，onChange 接收原生 Event | `boolean \| ((inputProps) => any)` | - |
| showClear | 有选中值时展示清除按钮 | boolean | `false` |
| showFilteredOnly | 只展示搜索匹配的节点及其祖先路径 | boolean | `false` |
| showRestTagsPopover | 折叠时 "+N" 是否 hover 弹出展示被折叠的标签 | boolean | `false` |
| showSearchClear | 搜索框内容非空时是否展示清除按钮 | boolean | `true` |
| size | 尺寸 | string | - |
| stopPropagation | 浮层内容点击是否阻止事件冒泡到 document | boolean | `true` |
| style | 自定义样式 | object | - |
| treeData | 树形数据 | `TreeNodeData[]` | - |
| treeNodeFilterProp | 搜索时输入项过滤对应的 `TreeNodeData` 属性；默认 label 使用 `keyMaps.label` 映射，指定其它字段时优先按该字段搜索 | string | `'label'` |
| treeNodeLabelProp | 默认选中项展示字段，`keyMaps.label` 优先；不改变树行 label | string | `'label'` |
| triggerRender | 完全自定义触发器渲染，替换默认展示区域 | `(props) => any` | - |
| validateStatus | 校验状态，仅影响展示样式 | string | - |
| value | 受控值（多选时为数组） | `string \| string[]` | - |
| virtualize | 大数据量场景下开启固定行高虚拟滚动 | `{ height?: number; itemSize: number }` | - |
| zIndex | 浮层层级 | number | - |
| onBlur | 触发器失焦时的回调 | `(event: FocusEvent) => void` | - |
| onChange | 值变化时的回调 | `(value: string \| string[] \| undefined) => void` | - |
| onClear | 点击清除按钮时的回调 | `() => void` | - |
| onExpand | 展开/收起节点时的回调 | `(expandedKeys: string[], info) => void` | - |
| onFocus | 触发器聚焦时的回调 | `(event: FocusEvent) => void` | - |
| onLoad | 异步子节点加载完成后的回调 | `(loadedKeys: string[], node: TreeNodeData) => void` | - |
| onLoadError | 异步加载失败时的回调 | `(node: TreeNodeData, error: unknown) => void` | - |
| onSearch | 搜索框输入变化时的回调 | `(input: string) => void` | - |
| onSelect | 选中/取消选中节点时的回调（单选场景） | `(selectedKey, selected, node) => void` | - |

> 实现说明：TreeSelect 的下拉面板是独立实现，不直接复用 `Tree` 组件（避免双重搜索框/容器样式冲突，状态也更容易和触发器同步），但节点交互逻辑与 `Tree` 共享同一套 Foundation 纯函数。

## Accessibility

- 触发器携带 `role="combobox"` 与 `aria-expanded`。
- 下拉面板容器携带 `role="tree"`，多选时携带 `aria-multiselectable`。
- 节点携带 `role="treeitem"`、`aria-selected`（单选态）、`aria-expanded`（有子节点的节点）。当前未携带 `aria-level`，如实记录为待补齐项（对照 `Tree` 组件已补齐的完整树形 ARIA 语义）。

## 设计变量

- `--lotus-color-border`
- `--lotus-color-primary`（聚焦态/选中态）
- `--lotus-color-fill-0` / `-fill-1`（hover/选中背景）
- `--lotus-color-text-0` / `-text-2` / `-disabled-text`
- `--lotus-height-control-large` / `-default` / `-small`
