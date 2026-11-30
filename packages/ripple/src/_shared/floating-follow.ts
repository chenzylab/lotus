/** 可见浮层的 DOM 几何订阅；调用方在隐藏或卸载时清理。 */
export function followFloatingPosition(trigger: HTMLElement, measure: () => void): () => void {
  let frame: number | undefined;
  let active = true;
  const schedule = () => {
    if (!active || frame !== undefined) return;
    frame = requestAnimationFrame(() => {
      frame = undefined;
      if (active) measure();
    });
  };
  const onScroll = (event: Event) => {
    const target = event.target;
    if (
      target === window ||
      target === document ||
      (target instanceof Node && target.contains(trigger))
    )
      schedule();
  };
  window.addEventListener('resize', schedule);
  window.addEventListener('scroll', onScroll, true);
  // 首次挂载也在下一帧读取真实浮层节点，与事件补测共用取消机制。
  schedule();
  return () => {
    active = false;
    if (frame !== undefined) cancelAnimationFrame(frame);
    window.removeEventListener('resize', schedule);
    window.removeEventListener('scroll', onScroll, true);
  };
}
