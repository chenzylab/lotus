import type { Tracked } from 'ripple';

/**
 * 全库 prop 约定（Ripple 0.4.0 起）：组件 props 是一次性求值的普通对象，子组件只在
 * 挂载时读取一次。凡是"会随父组件状态变化、且期望已挂载实例跟着更新"的 prop——
 * 受控值（value/checked/visible/open/activeKey…）、数据类（dataSource/optionList/
 * treeData/columns…）、状态类（disabled/loading/percent…）——一律声明为
 * `MaybeTracked<T>`：调用方传静态字面量照常可用，需要响应式时传 `track()` 容器本身
 * （或 `track(() => expr)` 派生），不能传 `.value` 解出的快照。
 *
 * 组件内部统一用 `resolveProp()` 在 track/effect/模板表达式内读取，才能建立响应式
 * 依赖。详见 memory: feedback_ripple_tracked_prop_must_pass_container。
 */
// 额外接受 `Tracked<T | undefined>`：可选 prop 的调用方常传 `track(() => obj?.x)` 这类可能为 undefined 的派生，
// 组件侧本就按可选处理（有默认值或判空）。
export type MaybeTracked<T> = T | Tracked<T> | Tracked<T | undefined>;

/**
 * 判定是否为 Ripple 的 track 容器（TrackedValue/DerivedValue）。采用与 Ripple 运行时
 * `track()` 内联的 `is_ripple_object` 相同的判据（数值型标志位 `f`），而不是
 * `'value' in x`——后者会把 `{ value, label }` 这类普通数据对象误判为 Tracked。
 */
export function isTracked<T = unknown>(v: unknown): v is Tracked<T> {
    return typeof v === 'object' && v !== null && typeof (v as { f?: unknown }).f === 'number' && 'value' in (v as object);
}

/** 读取 `MaybeTracked<T>` 的实际值。须在 track/effect/模板表达式内调用才会订阅变化。 */
export function resolveProp<T>(prop: MaybeTracked<T>): T {
    return (isTracked<T>(prop) ? prop.value : prop) as T;
}
