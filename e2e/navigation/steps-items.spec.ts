import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.STEPS_ITEMS_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', (error) => messages.push(error.message));
});
test.afterEach(({ page }) => { expect(errors.get(page)).toEqual([]); });

async function visit(page: Page, type: string) {
  await page.goto(productionUrl ?? '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
  const demo = page.locator(`[data-steps-variant="${type}"]`);
  await expect(demo).toBeVisible();
  await demo.scrollIntoViewIfNeeded();
  return demo;
}

for (const type of ['basic', 'fill', 'nav']) {
  test(`${type} 单项根属性、事件顺序及当前项不重复 change`, async ({ page }) => {
    const demo = await visit(page, type);
    const steps = demo.getByRole('group', { name: `${type} 单步配置示例`, exact: true });
    const first = steps.getByRole('button', { name: `${type} 准备`, exact: true });
    const review = steps.getByRole('link', { name: `${type} 审核`, exact: true });
    const output = demo.locator('output');
    await expect(first).toHaveAttribute('aria-current', 'step');
    await expect(steps.locator('[aria-current="step"]')).toHaveCount(1);
    await expect(review).toHaveClass(/demo-step-review/);
    const padding = await review.evaluate((node) => getComputedStyle(node).getPropertyValue('--lotus-spacing-tight').trim());
    await expect(review).toHaveCSS('padding-inline-start', padding);
    await review.click();
    await expect(output).toHaveText('click:11 → change:11');
    await expect(review).toHaveAttribute('aria-current', 'step');
    await expect(first).not.toHaveAttribute('aria-current');
    await review.click();
    await expect(output).toHaveText('click:11 → change:11 → click:11');
    await expect(steps.locator('[aria-current="step"]')).toHaveCount(1);
  });

  test(`${type} Enter/Space 使用键盘回调、焦点轮廓且不滚动`, async ({ page }) => {
    const demo = await visit(page, type);
    const first = demo.getByRole('button', { name: `${type} 准备`, exact: true });
    const review = demo.getByRole('link', { name: `${type} 审核`, exact: true });
    await first.focus();
    await page.keyboard.press('Tab');
    await expect(review).toBeFocused();
    await expect(review).toHaveCSS('outline-style', 'solid');
    await page.keyboard.press('Enter');
    await expect(demo.locator('output')).toHaveText('key:Enter:11 → change:11');
    await expect(review).toHaveAttribute('aria-current', 'step');
    await page.keyboard.press('Enter');
    await expect(demo.locator('output')).toHaveText('key:Enter:11 → change:11 → key:Enter:11');
    await first.focus();
    const scrollBefore = await page.evaluate(() => scrollY);
    await page.keyboard.press('Space');
    await expect(demo.locator('output')).toContainText('key:Space:10 → change:10');
    await expect(first).toHaveAttribute('aria-current', 'step');
    expect(await page.evaluate(() => scrollY)).toBe(scrollBefore);
  });

  test(`${type} 禁用阻止事件并跳过 Tab，动态恢复后可切步`, async ({ page }) => {
    const demo = await visit(page, type);
    const review = demo.getByRole('link', { name: `${type} 审核`, exact: true });
    const publish = demo.getByRole('button', { name: `${type} 发布`, exact: true });
    await expect(publish).toHaveAttribute('aria-disabled', 'true');
    await expect(publish).toHaveAttribute('tabindex', '-1');
    await publish.click({ force: true });
    await publish.focus();
    await page.keyboard.press('Enter');
    await expect(demo.locator('output')).toHaveText('暂无事件');
    await review.focus();
    await page.keyboard.press('Tab');
    await expect(demo.getByRole('button', { name: `更新 ${type} 配置`, exact: true })).toBeFocused();
    await demo.getByRole('button', { name: `切换 ${type} 发布禁用`, exact: true }).click();
    await expect(publish).not.toHaveAttribute('aria-disabled');
    await review.focus();
    await page.keyboard.press('Tab');
    await expect(publish).toBeFocused();
    await page.keyboard.press('Enter');
    await expect(publish).toHaveAttribute('aria-current', 'step');
    await expect(demo.locator('output')).toHaveText('key:Enter:12 → change:12');
  });

  test(`${type} 替换 items 更新根配置及最新鼠标/键盘回调`, async ({ page }) => {
    const demo = await visit(page, type);
    const review = demo.getByRole('link', { name: `${type} 审核`, exact: true });
    await review.evaluate((node) => node.setAttribute('data-retained', 'yes'));
    await demo.getByRole('button', { name: `更新 ${type} 配置`, exact: true }).click();
    const updated = demo.getByRole('link', { name: `${type} 审核新版`, exact: true });
    await expect(updated.locator('.lotus-steps-item-title')).toHaveText('审核新版');
    await expect(updated).toHaveClass(/demo-step-updated/);
    await expect(updated).not.toHaveClass(/demo-step-review/);
    await expect(updated).toHaveAttribute('data-retained', 'yes');
    const padding = await updated.evaluate((node) => getComputedStyle(node).getPropertyValue('--lotus-spacing-base').trim());
    await expect(updated).toHaveCSS('padding-inline-start', padding);
    await updated.click();
    await page.keyboard.press('Enter');
    await expect(demo.locator('output')).toHaveText('updated-click:11 → change:11 → updated-key:Enter:11');
  });
}

for (const type of ['basic', 'fill']) {
  test(`${type} 受控 current 不因内部点击越权更新`, async ({ page }) => {
    const demo = await visit(page, type);
    await demo.getByRole('button', { name: `切换 ${type} 回写`, exact: true }).click();
    const review = demo.getByRole('link', { name: `${type} 审核`, exact: true });
    await review.click();
    await expect(demo.locator('output')).toHaveText('click:11 → change:11');
    await expect(review).not.toHaveAttribute('aria-current');
    await expect(demo.getByRole('button', { name: `${type} 准备`, exact: true })).toHaveAttribute('aria-current', 'step');
    await demo.getByRole('button', { name: `切换 ${type} 回写`, exact: true }).click();
    await review.click();
    await expect(review).toHaveAttribute('aria-current', 'step');
  });
}

test('单步示例区域 axe', async ({ page }) => {
  await visit(page, 'basic');
  const results = await new AxeBuilder({ page }).include('[data-steps-item-interaction]').disableRules(['color-contrast']).analyze();
  expect(results.violations).toEqual([]);
});

test('单步配置默认视觉基线', async ({ page }) => {
  test.skip(!!productionUrl, '生产页只验证交互，不比较不同应用背景');
  await visit(page, 'basic');
  await page.addStyleTag({ content: '.lotus-back-top { display: none !important; }' });
  await expect(page.locator('[data-steps-item-interaction]')).toHaveScreenshot('steps-item-interaction-default.png');
});
