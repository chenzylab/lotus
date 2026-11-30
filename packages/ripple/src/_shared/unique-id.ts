const counterKey = Symbol.for('lotus.unique-id');

/** 同一页面的多个模块实例共享计数，避免延迟挂载的表单控件关联到已有标签。 */
export function uniqueId(prefix: string): string {
  const counters = globalThis as unknown as Record<symbol, number | undefined>;
  const next = (counters[counterKey] ?? 0) + 1;
  counters[counterKey] = next;
  return `${prefix}-${next}`;
}
