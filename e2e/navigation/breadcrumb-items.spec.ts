import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.BREADCRUMB_ITEMS_DOC_URL;
const pageErrors = new WeakMap<object, string[]>();

test.afterEach(async ({ page }) => {
  expect(pageErrors.get(page) ?? []).toEqual([]);
});

test.beforeEach(async ({ page }) => {
  const errors: string[] = [];
  pageErrors.set(page, errors);
  page.on('pageerror', error => errors.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});

for (const mode of ['default', 'custom']) {
  test(`${mode} 保留导航外壳、单项配置及回调顺序`, async ({ page }) => {
    const demo = page.locator(`[data-breadcrumb-variant="${mode}"]`);
    const items = demo.locator('.lotus-breadcrumb-item');
    await expect(items).toHaveCount(4);
    await expect(items.nth(0)).toHaveAttribute('href', `#breadcrumb-${mode}-0`);
    await expect(items.nth(0)).not.toHaveClass(/lotus-breadcrumb-item-link/);
    await expect(items.nth(0).locator('.lotus-breadcrumb-icon')).toHaveText('⌂');
    await expect(items.nth(1)).toHaveAttribute('aria-current', 'page');
    expect(await items.nth(1).evaluate(el => el.tagName)).toBe('SPAN');
    await expect(items.nth(2)).toHaveAttribute('href', '');
    await expect(demo.locator('.lotus-breadcrumb-separator')).toHaveText(['>', '/', '/']);
    await expect(demo.locator('.demo-breadcrumb-home')).toHaveCount(1);
    await items.nth(0).click();
    await expect(demo.locator('output')).toHaveText('item:首页:true → group:首页:true');
    await items.nth(1).click();
    await expect(demo.locator('output')).toContainText('item:组件:true → group:组件:true');
  });

  test(`${mode} 动态配置与当前页更新`, async ({ page }) => {
    const demo = page.locator(`[data-breadcrumb-variant="${mode}"]`);
    await demo.getByRole('button', { name: `更新 ${mode} 配置` }).click();
    await expect(demo.locator('.demo-breadcrumb-updated')).toHaveCount(1);
    await expect(demo.locator('.lotus-breadcrumb-item').nth(1)).toContainText('组件新版');
    await expect(demo.locator('.lotus-breadcrumb-separator')).toHaveText(['→', '/', '/']);
    await demo.locator('.lotus-breadcrumb-item').first().click();
    await expect(demo.locator('output')).toHaveText('updated-item:首页:true → group:首页:true');
    await demo.getByRole('button', { name: `切换 ${mode} 当前页` }).click();
    await expect(demo.locator('[aria-current="page"]')).toContainText('详情');
    await expect(demo.locator('.lotus-breadcrumb-item').nth(1)).toHaveAttribute('href', `#breadcrumb-${mode}-1`);
    await expect(demo.locator('.lotus-breadcrumb-separator')).toHaveCount(3);
  });

  test(`${mode} 原生链接 Enter 激活、Space 不模拟点击`, async ({ page }) => {
    const demo = page.locator(`[data-breadcrumb-variant="${mode}"]`);
    const link = demo.locator('a').first();
    await link.focus();
    await expect(link).toBeFocused();
    await page.keyboard.press('Space');
    await expect(demo.locator('output')).toHaveText('暂无事件');
    await page.keyboard.press('Enter');
    await expect(demo.locator('output')).toHaveText('item:首页:true → group:首页:true');
    await page.keyboard.press('Tab');
    await expect(demo.locator('a').nth(1)).toBeFocused();
  });
}

test('默认标签 Tooltip 展示文字并消费最新 routes', async ({ page }) => {
  const demo = page.locator('[data-breadcrumb-variant="default"]');
  await demo.locator('.lotus-breadcrumb-item').nth(1).hover();
  await expect(page.getByRole('tooltip')).toHaveText('组件');
  await demo.getByRole('button', { name: '更新 default 配置' }).click();
  await demo.locator('.lotus-breadcrumb-item').nth(1).hover();
  await expect(page.getByRole('tooltip')).toHaveText('组件新版');
});

test('折叠的当前页展开后恢复，末项始终无分隔符', async ({ page }) => {
  const nav = page.getByRole('navigation', { name: '单项配置折叠示例', exact: true });
  await expect(nav.locator('[aria-current="page"]')).toHaveCount(0);
  await nav.getByRole('button').focus();
  await page.keyboard.press('Enter');
  await expect(nav.locator('.lotus-breadcrumb-item-wrap')).toHaveCount(6);
  await expect(nav.locator('[aria-current="page"]')).toHaveText('二级');
  await expect(nav.locator('.lotus-breadcrumb-separator')).toHaveCount(5);
  await expect(nav.locator('li').last().locator('.lotus-breadcrumb-separator')).toHaveCount(0);
});

test('单项配置区域 axe', async ({ page }) => {
  const results = await new AxeBuilder({ page }).include('[data-breadcrumb-item-config]').disableRules(['color-contrast']).analyze();
  expect(results.violations).toEqual([]);
});

test('单项配置默认视觉基线', async ({ page }) => {
  test.skip(!!productionUrl, '生产专项不比较不同应用背景');
  await page.locator('[data-breadcrumb-item-config]').scrollIntoViewIfNeeded();
  await page.addStyleTag({ content: '.lotus-back-top { display: none !important; }' });
  await expect(page.locator('[data-breadcrumb-item-config]')).toHaveScreenshot('breadcrumb-item-config-default.png');
});
