import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test.describe('InputGroup', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/');
  });

  test('九类控件继承动态尺寸、禁用态，显式 disabled 优先', async ({ page }) => {
    const demo = page.locator('.demo-input-group');
    const sizes = [
      '.lotus-input-size-',
      '.lotus-input-number-size-',
      '.lotus-select-size-',
      '.lotus-cascader-size-',
      '.lotus-tree-select-size-',
      '.lotus-tag-input-',
    ];
    for (const prefix of sizes) await expect(demo.locator(`${prefix}small`).first()).toBeVisible();
    await expect(demo.locator('.lotus-input-size-small')).toHaveCount(6);
    await demo.getByRole('button', { name: '切换组合尺寸', exact: true }).click();
    for (const prefix of sizes) await expect(demo.locator(`${prefix}large`).first()).toBeVisible();
    await expect(demo.locator('.lotus-input-size-large')).toHaveCount(6);
    await expect(demo.locator('.lotus-tag-input .lotus-tag-default')).toHaveCount(1);
    await demo.getByRole('button', { name: '切换组合禁用', exact: true }).click();
    for (const name of [
      '组合文本',
      '组合数字',
      '组合自动完成',
      '组合日期',
      '组合时间',
      '标签输入框',
      '显式禁用',
    ])
      await expect(demo.getByRole('textbox', { name, exact: true })).toBeDisabled();
    for (const name of ['组合选择', '组合级联', '组合树选择'])
      await expect(demo.getByRole('combobox', { name, exact: true })).toHaveAttribute(
        'aria-disabled',
        'true',
      );
    await expect(demo.getByRole('textbox', { name: '显式启用', exact: true })).toBeEnabled();
    await demo.getByRole('textbox', { name: '显式启用', exact: true }).fill('仍可编辑');
    await demo.getByRole('button', { name: '切换组合禁用', exact: true }).click();
    await expect(demo.getByRole('textbox', { name: '组合文本', exact: true })).toBeEnabled();
    await expect(demo.getByRole('textbox', { name: '显式禁用', exact: true })).toBeDisabled();
  });

  test('标签关联、焦点回调优先级和语言切换', async ({ page }) => {
    const demo = page.locator('.demo-input-group');
    await expect(demo.locator('fieldset').first()).toHaveAccessibleName(/查询条件/);
    await demo.locator('label[for="combo-query"]').click();
    await expect(demo.getByRole('textbox', { name: '组合文本', exact: true })).toBeFocused();
    await expect(demo.getByTestId('combo-focus')).toHaveText('组聚焦 1 / 组失焦 0 / 子聚焦 0');
    await demo.getByRole('textbox', { name: '组合数字', exact: true }).focus();
    await expect(demo.getByTestId('combo-focus')).toHaveText('组聚焦 2 / 组失焦 1 / 子聚焦 0');
    await demo.getByRole('textbox', { name: '显式启用', exact: true }).focus();
    await expect(demo.getByTestId('combo-focus')).toHaveText('组聚焦 2 / 组失焦 2 / 子聚焦 1');
    await demo.getByRole('button', { name: '切换组合语言', exact: true }).click();
    await expect(demo.locator('.lotus-input-group-optional')).toHaveText(' (optional)');
  });

  test('共享边界、视觉基线和无障碍语义', async ({ page }) => {
    const demo = page.locator('.demo-input-group');
    const row = demo.locator('.lotus-input-group-container').first();
    await expect(row.locator('.lotus-input-wrapper')).toHaveCSS('border-top-right-radius', '0px');
    await expect(row.locator('.lotus-input-number')).toHaveCSS('border-top-left-radius', '0px');
    await expect(row.locator('.lotus-select-trigger')).toHaveCSS('border-top-left-radius', '0px');
    await expect(demo).toHaveScreenshot('input-group.png');
    const result = await new AxeBuilder({ page })
      .include('.demo-input-group')
      .disableRules(['color-contrast'])
      .analyze();
    expect(result.violations).toEqual([]);
    await page.evaluate(() => {
      document.documentElement.dir = 'rtl';
    });
    await expect(row.locator('.lotus-input-wrapper')).toHaveCSS('border-top-left-radius', '0px');
    await expect(row.locator('.lotus-input-wrapper')).toHaveCSS('border-top-right-radius', '3px');
    await expect(row.locator('.lotus-select-trigger')).toHaveCSS('border-top-right-radius', '0px');
  });
});
