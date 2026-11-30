import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const demo = (page: Page) => page.locator('[data-toast-factory]');
const control = (page: Page, name: string) => demo(page).getByRole('button', { name, exact: true });
const toast = (page: Page, content: string) => page.locator('.lotus-toast').filter({ has: page.locator('.lotus-toast-content', { hasText: new RegExp(`^${content}$`) }) });
const parent = (page: Page, name: string) => demo(page).locator(`[data-toast-container="${name}"]`);
const wrapper = (page: Page, content: string) => page.locator('.lotus-toast-wrapper').filter({ has: toast(page, content) });

async function visit(page: Page) {
  await page.clock.install({ time: new Date('2026-11-22T12:00:00Z') });
  await page.clock.pauseAt(new Date('2026-11-22T12:00:01Z'));
  await page.goto(process.env.TOAST_DOC_URL ?? '/');
  if (process.env.TOAST_DOC_URL) await page.waitForLoadState('networkidle');
  await expect(demo(page)).toBeVisible();
}

test('三个实例可用相同 ID；API close 与键盘关闭仅影响所属实例', async ({ page }) => {
  await visit(page);
  const trigger = control(page, '同时打开三个实例');
  await trigger.click();
  await expect(page.locator('.lotus-toast-root')).toHaveCount(3);
  await expect(trigger).toBeFocused();
  await control(page, '关闭 A').click();
  await expect(toast(page, '实例 A 消息')).toHaveCount(0);
  await expect(toast(page, '实例 B 消息')).toBeVisible();
  await expect(toast(page, '默认 Toast 消息')).toBeVisible();
  const close = toast(page, '实例 B 消息').getByRole('button', { name: '关闭', exact: true });
  await close.focus();
  await close.press('Enter');
  await expect(toast(page, '实例 B 消息')).toHaveCount(0);
  await expect(demo(page).getByRole('status')).toHaveText('关闭回调：A 1 / B 1');
  await expect(toast(page, '默认 Toast 消息')).toBeVisible();
  await control(page, '销毁默认实例').click();
  await expect(page.locator('.lotus-toast-root')).toHaveCount(2);
});

test('共享父容器仍分别挂载，config 和 destroyAll 不跨实例传播', async ({ page }) => {
  await visit(page);
  await control(page, '切换到共享容器').click();
  await control(page, '同时打开三个实例').click();
  await expect(parent(page, 'shared').locator('.lotus-toast-root')).toHaveCount(2);
  await control(page, '配置 A').click();
  await expect(wrapper(page, '实例 A 消息')).toHaveCSS('top', '160px');
  await expect(wrapper(page, '实例 A 消息')).toHaveCSS('z-index', '2222');
  await expect(wrapper(page, '实例 B 消息')).toHaveCSS('top', '80px');
  await expect(wrapper(page, '默认 Toast 消息')).toHaveCSS('top', '24px');
  await control(page, '销毁 A').click();
  await expect(parent(page, 'shared').locator('.lotus-toast-root')).toHaveCount(1);
  await expect(toast(page, '实例 B 消息')).toBeVisible();
  await expect(toast(page, '默认 Toast 消息')).toBeVisible();
  await expect(demo(page).getByRole('status')).toHaveText('关闭回调：A 0 / B 0');
  await control(page, '打开 A').click();
  await expect(parent(page, 'shared').locator('.lotus-toast-root')).toHaveCount(2);
  await expect(wrapper(page, '实例 A 消息')).toHaveCSS('top', '160px');
  await expect(toast(page, '实例 A 消息')).toHaveClass(/lotus-toast-theme-normal/);
});

test('保留单实例多容器；同 ID 更新留在原队列，销毁清理全部所属 roots', async ({ page }) => {
  await visit(page);
  await control(page, '同时打开三个实例').click();
  await control(page, 'A 单条指定容器').click();
  await expect(parent(page, 'b').locator('.lotus-toast-root')).toHaveCount(2);
  await control(page, 'A 更新同 ID').click();
  await expect(parent(page, 'a').locator('.lotus-toast-content')).toHaveText('A 同 ID 更新');
  await expect(toast(page, '实例 A 消息')).toHaveCount(0);
  await expect(toast(page, 'A 同 ID 更新')).toHaveCount(1);
  await control(page, '配置 A').click();
  await expect(wrapper(page, 'A 单条指定容器')).toHaveCSS('top', '160px');
  await expect(wrapper(page, '实例 B 消息')).toHaveCSS('top', '80px');
  await control(page, '销毁 A').click();
  await expect(parent(page, 'a').locator('.lotus-toast-root')).toHaveCount(0);
  await expect(parent(page, 'b').locator('.lotus-toast-root')).toHaveCount(1);
  await expect(toast(page, 'A 单条指定容器')).toHaveCount(0);
  await expect(toast(page, '实例 B 消息')).toBeVisible();
});

test('theme 和 duration 默认值属于实例，单次参数优先且不追改已有消息', async ({ page }) => {
  await visit(page);
  await control(page, '同时打开三个实例').click();
  await control(page, '配置 A').click();
  await expect(toast(page, '实例 A 消息')).toHaveClass(/lotus-toast-theme-light/);
  await control(page, 'A 使用新默认值').click();
  await expect(toast(page, 'A 配置后的消息')).toHaveClass(/lotus-toast-theme-normal/);
  await page.clock.fastForward(1000);
  await expect(toast(page, 'A 配置后的消息')).toHaveCount(0);
  await control(page, 'A 单次覆盖默认值').click();
  await expect(toast(page, 'A 单次覆盖消息')).toHaveClass(/lotus-toast-theme-light/);
  await expect(wrapper(page, '实例 A 消息')).toHaveCSS('top', '200px');
  await expect(wrapper(page, '实例 B 消息')).toHaveCSS('top', '80px');
  await expect(wrapper(page, '默认 Toast 消息')).toHaveCSS('top', '24px');
  await page.clock.fastForward(2000);
  await expect(toast(page, 'A 单次覆盖消息')).toBeVisible();
  await expect(toast(page, '实例 A 消息')).toBeVisible();
  await expect(toast(page, '实例 B 消息')).toBeVisible();
  await expect(toast(page, '默认 Toast 消息')).toBeVisible();
});

test('自动关闭独立计时；同 ID 更新重启计时且不会触发旧回调', async ({ page }) => {
  await visit(page);
  await control(page, '打开 A').click();
  await control(page, 'A 自动关闭').click();
  await control(page, 'B 自动关闭').click();
  await page.clock.fastForward(500);
  await expect(toast(page, 'A 自动关闭消息')).toHaveCount(0);
  await expect(toast(page, 'B 自动关闭消息')).toBeVisible();
  await expect(demo(page).getByRole('status')).toHaveText('关闭回调：A 1 / B 0');
  await page.clock.fastForward(1500);
  await expect(toast(page, 'B 自动关闭消息')).toHaveCount(0);
  await expect(demo(page).getByRole('status')).toHaveText('关闭回调：A 1 / B 1');
  await control(page, '配置 A').click();
  await control(page, 'A 使用新默认值').click();
  await page.clock.fastForward(600);
  await control(page, 'A 使用新默认值').click();
  await page.clock.fastForward(600);
  await expect(toast(page, 'A 配置后的消息')).toBeVisible();
  await page.clock.fastForward(400);
  await expect(toast(page, 'A 配置后的消息')).toHaveCount(0);
});

test('destroyAll 清定时器和订阅；重新挂载后旧计时不删除新消息', async ({ page }) => {
  await visit(page);
  await demo(page).evaluate((root) => {
    const pending = new Set<number>();
    const schedule = window.setTimeout.bind(window);
    const cancel = window.clearTimeout.bind(window);
    const sync = () => { (root as HTMLElement).dataset.pendingTimers = String(pending.size); };
    window.setTimeout = ((handler: TimerHandler, delay?: number, ...args: any[]) => {
      if ((root as HTMLElement).dataset.captureTimers !== 'true' || delay !== 500 || typeof handler !== 'function') return schedule(handler, delay, ...args);
      const id = schedule(() => { pending.delete(id); sync(); handler(...args); }, delay);
      pending.add(id);
      sync();
      return id;
    }) as typeof window.setTimeout;
    window.clearTimeout = (id) => { if (id !== undefined) pending.delete(id); sync(); cancel(id); };
    sync();
  });
  async function openTimed() {
    // 只记录这次真实点击期间创建的 500ms 业务计时器，排除页面其他示例。
    await demo(page).evaluate((root) => { (root as HTMLElement).dataset.captureTimers = 'true'; });
    await control(page, 'A 自动关闭').click();
    await demo(page).evaluate((root) => { (root as HTMLElement).dataset.captureTimers = 'false'; });
  }
  await openTimed();
  await expect(demo(page)).toHaveAttribute('data-pending-timers', '1');
  await page.clock.fastForward(300);
  await control(page, '销毁 A').click();
  await expect(parent(page, 'a').locator('.lotus-toast-root')).toHaveCount(0);
  await expect(demo(page)).toHaveAttribute('data-pending-timers', '0');
  await openTimed();
  await expect(demo(page)).toHaveAttribute('data-pending-timers', '1');
  await page.clock.fastForward(200);
  await expect(toast(page, 'A 自动关闭消息')).toBeVisible();
  await expect(demo(page).getByRole('status')).toHaveText('关闭回调：A 0 / B 0');
  await page.clock.fastForward(300);
  await expect(toast(page, 'A 自动关闭消息')).toHaveCount(0);
  await expect(demo(page)).toHaveAttribute('data-pending-timers', '0');
  await expect(demo(page).getByRole('status')).toHaveText('关闭回调：A 1 / B 0');
});

test('关闭回调可同步在另一容器重开同 ID，后续 close 仍能找到新消息', async ({ page }) => {
  await visit(page);
  await control(page, 'A 关闭回调重开').click();
  await toast(page, 'A 关闭后重开').getByRole('button', { name: '关闭' }).click();
  await expect(parent(page, 'b').locator('.lotus-toast-content')).toHaveText('A 回调重新打开');
  await control(page, '关闭 A 重开消息').click();
  await expect(toast(page, 'A 回调重新打开')).toHaveCount(0);
  await expect(demo(page).getByRole('status')).toHaveText('关闭回调：A 1 / B 0');
});

test('默认容器变更不迁移已有消息；null 回退 body 且同父容器仍隔离', async ({ page }) => {
  await visit(page);
  await control(page, '同时打开三个实例').click();
  await control(page, 'A 使用 body 容器').click();
  await expect(parent(page, 'a').locator('.lotus-toast-content')).toHaveText('实例 A 消息');
  await control(page, '关闭 A').click();
  await control(page, '打开 A').click();
  await expect(parent(page, 'a').locator('.lotus-toast')).toHaveCount(0);
  await expect(page.locator('body > .lotus-toast-root')).toHaveCount(2);
  await control(page, '销毁默认实例').click();
  await expect(toast(page, '实例 A 消息')).toBeVisible();
  await expect(toast(page, '实例 B 消息')).toBeVisible();
});

test('100 次销毁重建不累积 roots，其他实例和默认实例持续可用', async ({ page }) => {
  await visit(page);
  await control(page, '同时打开三个实例').click();
  // 在真实示例按钮上派发同步点击，避免 200 次跨进程点击掩盖生命周期验证。
  await demo(page).evaluate((root) => {
    const buttons = Array.from(root.querySelectorAll('button'));
    const open = buttons.find((button) => button.textContent === 'A 自动关闭')!;
    const destroy = buttons.find((button) => button.textContent === '销毁 A')!;
    for (let i = 0; i < 100; i++) { open.click(); destroy.click(); }
  });
  await expect(page.locator('.lotus-toast-root')).toHaveCount(2);
  await page.clock.fastForward(3000);
  await expect(demo(page).getByRole('status')).toHaveText('关闭回调：A 0 / B 0');
  await expect(toast(page, '实例 B 消息')).toBeVisible();
  await expect(toast(page, '默认 Toast 消息')).toBeVisible();
  await control(page, '配置 A').click();
  await control(page, '打开 A').click();
  await expect(page.locator('.lotus-toast-root')).toHaveCount(3);
  await expect(wrapper(page, '实例 A 消息')).toHaveCSS('top', '160px');
});

test('默认视觉基线及示例/提示语义扫描', async ({ page }) => {
  await visit(page);
  await expect(demo(page)).toHaveScreenshot('toast-factory-default.png');
  await control(page, '同时打开三个实例').click();
  await expect(page.locator('.lotus-toast-root').getByRole('alert')).toHaveCount(3);
  // axe 自身使用定时调度，恢复时钟后再扫描；这三条通知均不自动关闭。
  await page.clock.resume();
  const results = await new AxeBuilder({ page }).include('[data-toast-factory]').include('.lotus-toast-root').disableRules(['color-contrast']).analyze();
  expect(results.violations).toEqual([]);
});
