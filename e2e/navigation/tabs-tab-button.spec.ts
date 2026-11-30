import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const url = process.env.WIDGET_TABS_URL ?? '/';

test('独立标签按钮：方向键、动态文字、关闭阻止冒泡与禁用', async ({ page }) => {
  const errors: string[] = [];
  page.on('pageerror', (error) => errors.push(error.message));
  await page.goto(url);
  if (process.env.WIDGET_TABS_URL) await page.waitForLoadState('networkidle');
  const demo = page.locator('.demo-tabs-tab-button');
  const list = demo.getByRole('tablist');
  await list.scrollIntoViewIfNeeded();
  await expect(list).toHaveScreenshot('tabs-tab-button-default.png');
  const overview = list.getByRole('tab', { name: '概览', exact: true });
  await overview.focus();
  await overview.press('ArrowRight');
  const details = list.getByRole('tab', { name: '详情', exact: true });
  await expect(details).toBeFocused();
  await expect(details).toHaveAttribute('aria-selected', 'true');
  await details.press('ArrowRight');
  await expect(overview).toBeFocused();
  await demo.getByRole('button', { name: '更新标签文字' }).click();
  await expect(overview).toHaveCount(0);
  const updated = list.getByRole('tab', { name: '更新概览', exact: true });
  await expect(updated).toHaveAttribute('data-demo-tab', 'overview');
  await expect(updated).toHaveAttribute('data-ref-bound', 'true');
  await demo.getByRole('button', { name: '切换标签禁用' }).click();
  await expect(updated).toHaveAttribute('aria-disabled', 'true');
  await updated.click({ force: true });
  await expect(demo.locator('output')).toHaveText('激活：overview');
  await demo.getByRole('button', { name: '切换标签禁用' }).click();
  await details.locator('.lotus-tabs-tab-close').click();
  await expect(details).toHaveCount(0);
  await expect(demo.locator('output')).toHaveText('关闭：details');
  await expect(updated).toHaveAttribute('aria-selected', 'true');
  await updated.focus();
  await updated.press('Delete');
  await expect(updated).toHaveCount(0);
  await expect(demo.locator('output')).toHaveText('关闭：overview');
  expect(errors).toEqual([]);
});

test('独立标签按钮：自带样式与 axe 扫描', async ({ page }) => {
  await page.goto(url);
  if (process.env.WIDGET_TABS_URL) await page.waitForLoadState('networkidle');
  const demo = page.locator('.demo-tabs-tab-button');
  const first = demo.getByRole('tab').first();
  await expect(first).toHaveCSS('display', 'inline-flex');
  await expect(first).toHaveCSS('border-top-width', '1px');
  const results = await new AxeBuilder({ page })
    .include('.demo-tabs-tab-button')
    .disableRules(['color-contrast'])
    .analyze();
  expect(results.violations).toEqual([]);
});
