import type { Tracked } from 'ripple';

/** 图标的 class/style 同时接受普通值与 track 容器（如 RTL 下运行时切换的镜像样式）。 */
export type IconMaybeTracked<T> = T | Tracked<T> | Tracked<T | undefined>;

/**
 * 读取 `IconMaybeTracked<T>`。判据与 @lotus/ripple 的 isTracked 一致（Ripple 运行时
 * 对象的数值型标志位 `f`），不依赖组件包，保持 icons 包零依赖。须在模板表达式内调用才会订阅变化。
 */
export function resolveIconProp<T>(v: IconMaybeTracked<T> | undefined): T | undefined {
    if (typeof v === 'object' && v !== null && typeof (v as { f?: unknown }).f === 'number' && 'value' in (v as object)) {
        return (v as unknown as Tracked<T>).value;
    }
    return v as T | undefined;
}
