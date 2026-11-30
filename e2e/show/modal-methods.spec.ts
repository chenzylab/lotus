import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.MODAL_METHODS_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', (error) => messages.push(error.message));
});
test.afterEach(({ page }) => { expect(errors.get(page)).toEqual([]); });

async function visit(page: Page) {
  await page.goto(productionUrl ?? '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
  const demo = page.locator('[data-modal-methods]');
  await expect(demo).toBeVisible();
  await demo.scrollIntoViewIfNeeded();
  return demo;
}

for (const type of ['info', 'success', 'warning', 'error', 'confirm']) {
  test(`${type} 默认图标、按钮及同步返回 false 自动关闭`, async ({ page }) => {
    const demo = await visit(page);
    await demo.getByRole('button', { name: `命令式 ${type}`, exact: true }).click();
    const modal = page.getByRole('dialog', { name: `命令式 ${type}`, exact: true });
    await expect(modal).toBeVisible();
    await expect(modal).toHaveCSS('width', '448px');
    expect((await modal.boundingBox())!.width).toBe(448);
    await expect(modal.locator(`.lotus-modal-confirm-icon-${type} svg`)).toHaveCount(1);
    await expect(modal.getByRole('button', { name: '取消', exact: true })).toBeVisible();
    const ok = modal.getByRole('button', { name: '确定', exact: true });
    await expect(ok).toHaveClass(type === 'error' ? /lotus-button-danger/ : /lotus-button-primary/);
    await ok.click();
    await expect(modal).toHaveCount(0);
    await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
    await expect(demo.getByRole('status')).toHaveText('确认 1；取消 0；关闭 1');
    await expect(demo.getByRole('button', { name: `命令式 ${type}`, exact: true })).toBeFocused();
  });
}

test('update 保留输入节点，更新标题、尺寸、按钮和正文/footer', async ({ page }) => {
  const demo = await visit(page);
  await demo.getByRole('button', { name: '打开可更新实例', exact: true }).click();
  const input = page.getByRole('textbox', { name: '命令式输入' });
  await input.fill('保留用户输入');
  await input.evaluate((node) => node.setAttribute('data-retained', 'yes'));
  await page.getByRole('button', { name: '更新当前配置', exact: true }).click();
  const modal = page.getByRole('dialog', { name: '更新后的标题', exact: true });
  await expect(modal).toHaveCSS('width', '600px');
  await expect(input).toHaveValue('保留用户输入');
  await expect(input).toHaveAttribute('data-retained', 'yes');
  await expect(page.getByRole('button', { name: '更新当前配置', exact: true })).toBeFocused();
  await expect(modal.getByRole('button', { name: '保存更新', exact: true })).toHaveClass(/lotus-button-warning/);
  await modal.getByRole('button', { name: '替换正文与隐藏页脚', exact: true }).click();
  await expect(modal).toContainText('更新后的正文');
  await expect(modal).toHaveCSS('width', '480px');
  await expect(modal.getByRole('textbox')).toHaveCount(0);
  await expect(modal.getByRole('button', { name: '保存更新', exact: true })).toHaveCount(0);
  await modal.getByRole('button', { name: '关闭', exact: true }).click();
  await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
});

for (const kind of ['确认', '取消']) {
  test(`异步${kind}拒绝保留，重复操作受限，重试成功关闭`, async ({ page }) => {
    const demo = await visit(page);
    await demo.getByRole('button', { name: `打开异步${kind}实例`, exact: true }).click();
    const modal = page.getByRole('dialog', { name: '命令式 confirm', exact: true });
    const action = modal.getByRole('button', { name: kind === '确认' ? '确定' : '取消', exact: true });
    await action.click();
    await expect(action).toHaveClass(/lotus-button-loading/);
    await page.keyboard.press('Escape');
    await modal.getByRole('button', { name: '关闭', exact: true }).click();
    await expect(modal).toBeVisible();
    await modal.getByRole('button', { name: '拒绝异步操作', exact: true }).click();
    await expect(action).not.toHaveClass(/lotus-button-loading/);
    await expect(modal).toBeVisible();
    await expect(demo.getByRole('status')).toContainText(kind === '确认' ? '确认 1；取消 0' : '确认 0；取消 1');
    await action.click();
    await expect(action).toHaveClass(/lotus-button-loading/);
    await modal.getByRole('button', { name: '完成异步操作', exact: true }).click();
    await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
    await expect(demo.getByRole('status')).toContainText('关闭 1');
  });
}

test('destroy 绕过业务取消，motion=false 也通知一次并归还焦点', async ({ page }) => {
  const demo = await visit(page);
  const trigger = demo.getByRole('button', { name: '打开无动画实例', exact: true });
  await trigger.click();
  await page.getByRole('button', { name: '销毁当前实例', exact: true }).click();
  await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
  await expect(demo.getByRole('status')).toHaveText('确认 0；取消 0；关闭 1');
  await expect(trigger).toBeFocused();
});

test('重复 destroy 不重复 afterClose，关闭后允许新建', async ({ page }) => {
  const demo = await visit(page);
  await demo.getByRole('button', { name: '打开重复销毁实例', exact: true }).click();
  await page.getByRole('dialog').getByRole('button', { name: '确定', exact: true }).click();
  await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
  await expect(demo.getByRole('status')).toContainText('关闭 1');
  await demo.getByRole('button', { name: '命令式 info', exact: true }).click();
  await page.keyboard.press('Escape');
  await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
  await expect(demo.getByRole('status')).toHaveText('确认 0；取消 1；关闭 2');
});

test('自定义容器有真实 Portal，销毁清理 Portal 和根', async ({ page }) => {
  const demo = await visit(page);
  await demo.getByRole('button', { name: '打开自定义容器实例', exact: true }).click();
  const modal = demo.locator('[data-modal-container]').getByRole('dialog');
  await expect(modal).toBeVisible();
  await expect(modal.locator('..')).toHaveCSS('position', 'absolute');
  await modal.getByRole('button', { name: '销毁当前实例', exact: true }).click();
  await expect(demo.locator('[data-modal-container]').getByRole('dialog')).toHaveCount(0);
  await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
});

test('仅栈顶响应 Esc，剩余实例继续锁滚动，destroyAll 清理全部', async ({ page }) => {
  const demo = await visit(page);
  await demo.getByRole('button', { name: '打开可更新实例', exact: true }).click();
  await page.getByRole('button', { name: '再打开一个实例', exact: true }).click();
  await expect(page.getByRole('dialog')).toHaveCount(2);
  await page.keyboard.press('Escape');
  await expect(page.getByRole('dialog')).toHaveCount(1);
  await expect(page.getByRole('dialog', { name: '命令式 confirm', exact: true })).toBeVisible();
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).toBe('hidden');
  await page.getByRole('button', { name: '再打开一个实例', exact: true }).click();
  await page.getByRole('dialog', { name: '第二个命令式弹窗', exact: true }).getByRole('button', { name: '销毁全部命令式实例', exact: true }).click();
  await expect(page.getByRole('dialog')).toHaveCount(0);
  await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).not.toBe('hidden');
  await expect(demo.getByRole('status')).toHaveText('确认 0；取消 1；关闭 3');
});

test('afterClose 重开实例不被旧实例清理', async ({ page }) => {
  const demo = await visit(page);
  await demo.getByRole('button', { name: '打开关闭后重开实例', exact: true }).click();
  await page.getByRole('button', { name: '销毁全部命令式实例', exact: true }).click();
  const next = page.getByRole('dialog', { name: '关闭后重新打开', exact: true });
  await expect(next).toBeVisible();
  await expect(page.locator('.lotus-modal-root')).toHaveCount(1);
  await next.getByRole('button', { name: '确定', exact: true }).click();
  await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
  await expect(demo.getByRole('status')).toContainText('关闭 2');
});

test('自定义空图标与零正文，键盘焦点陷阱及区域 axe', async ({ page }) => {
  const demo = await visit(page);
  await demo.getByRole('button', { name: '打开无图标零正文实例', exact: true }).click();
  const modal = page.getByRole('dialog', { name: '命令式 confirm', exact: true });
  await expect(modal.locator('.lotus-modal-icon')).toHaveCount(0);
  await expect(modal.locator('.lotus-modal-body')).toHaveText('0');
  for (let i = 0; i < 8; i++) await page.keyboard.press('Tab');
  expect(await modal.evaluate((node) => node.contains(document.activeElement))).toBe(true);
  const results = await new AxeBuilder({ page }).include('.lotus-modal-content').disableRules(['color-contrast']).analyze();
  expect(results.violations).toEqual([]);
  await page.keyboard.press('Escape');
  await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
});

test('destroyAll 保留声明式实例及其滚动锁', async ({ page }) => {
  const demo = await visit(page);
  await demo.getByRole('button', { name: '打开可更新实例', exact: true }).click();
  await page.getByRole('button', { name: '打开声明式对照', exact: true }).click();
  const declarative = page.getByRole('dialog', { name: '声明式对照', exact: true });
  await declarative.getByRole('button', { name: '仅关闭命令式实例', exact: true }).click();
  await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
  await expect(declarative).toBeVisible();
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).toBe('hidden');
  await declarative.getByRole('button', { name: '确定', exact: true }).click();
  await expect(declarative).toHaveCount(0);
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).not.toBe('hidden');
});

test('100 次立即创建销毁不遗留根、Portal 或滚动锁', async ({ page }) => {
  const demo = await visit(page);
  const initialHosts = await page.locator('.lotus-modal-portal').count();
  await demo.getByRole('button', { name: '批量创建并立即销毁 100 次', exact: true }).click();
  await expect(demo.getByRole('status')).toHaveText('确认 0；取消 0；关闭 100');
  await expect(page.locator('.lotus-modal-portal')).toHaveCount(initialHosts);
  await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
  await expect(page.getByRole('dialog')).toHaveCount(0);
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).not.toBe('hidden');
});

test('update 迁移真实 Portal，保留内容节点并消费最新回调', async ({ page }) => {
  const demo = await visit(page);
  await demo.getByRole('button', { name: '打开可更新实例', exact: true }).click();
  const input = page.getByRole('textbox', { name: '命令式输入' });
  await input.fill('迁移后保留');
  await input.evaluate((node) => node.setAttribute('data-retained', 'yes'));
  await page.getByRole('button', { name: '迁移到自定义容器', exact: true }).click();
  const modal = demo.locator('[data-modal-container]').getByRole('dialog');
  await expect(modal).toBeVisible();
  await expect(modal.getByRole('textbox')).toHaveValue('迁移后保留');
  await expect(modal.getByRole('textbox')).toHaveAttribute('data-retained', 'yes');
  await modal.getByRole('button', { name: '替换确认与关闭回调', exact: true }).click();
  await modal.getByRole('button', { name: '确定', exact: true }).click();
  await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
  await expect(demo.getByRole('status')).toHaveText('确认 10；取消 0；关闭 10');
});

test('浏览器未派发 transitionend 时仍完成关闭和清理', async ({ page }) => {
  const demo = await visit(page);
  await page.addStyleTag({ content: '.lotus-modal-content, .lotus-modal-mask { transition: none !important; }' });
  await demo.getByRole('button', { name: '打开可更新实例', exact: true }).click();
  await page.getByRole('button', { name: '销毁当前实例', exact: true }).click();
  await expect(page.locator('.lotus-modal-root')).toHaveCount(0);
  await expect(demo.getByRole('status')).toHaveText('确认 0；取消 0；关闭 1');
});

test('命令式默认视觉基线', async ({ page }) => {
  test.skip(!!productionUrl, '生产页只验证交互，不比较不同应用背景');
  const demo = await visit(page);
  await demo.getByRole('button', { name: '命令式 confirm', exact: true }).click();
  await expect(page.getByRole('dialog', { name: '命令式 confirm', exact: true })).toHaveScreenshot('modal-method-default.png');
});
