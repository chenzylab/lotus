import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test.describe('SplitButtonGroup 与 FloatButtonGroup', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/');
  });

  test('分裂按钮支持包装、动态首尾和下拉键盘操作', async ({ page }) => {
    const demo = page.locator('.demo-split-button-group');
    const group = demo.getByRole('group', { name: '发布操作', exact: true });
    await expect(group.getByRole('button', { name: '发布', exact: true })).toHaveClass(
      /lotus-split-button-first/,
    );
    const more = group.getByRole('button', { name: '更多发布操作', exact: true });
    await expect(more).toHaveClass(/lotus-split-button-last/);
    await expect(demo).toHaveScreenshot('split-button-group.png');
    await demo.getByRole('button', { name: '切换预览按钮', exact: true }).click();
    await expect(more).not.toHaveClass(/lotus-split-button-last/);
    await expect(group.getByRole('button', { name: '预览', exact: true })).toHaveClass(
      /lotus-split-button-last/,
    );
    await group.getByRole('button', { name: '预览', exact: true }).press('Enter');
    await expect(demo.getByTestId('split-action')).toHaveText('预览');
    await demo.getByRole('button', { name: '切换预览按钮', exact: true }).click();
    await expect(more).toHaveClass(/lotus-split-button-last/);
    await more.press('Enter');
    await page.getByRole('menuitem', { name: '保存草稿', exact: true }).click();
    await expect(demo.getByTestId('split-action')).toHaveText('保存草稿');
    await page.evaluate(() => {
      document.documentElement.dir = 'rtl';
    });
    await expect(group.getByRole('button', { name: '发布', exact: true })).toHaveCSS(
      'border-top-right-radius',
      '3px',
    );
    await expect(group.getByRole('button', { name: '发布', exact: true })).toHaveCSS(
      'border-top-left-radius',
      '0px',
    );
    await expect(more).toHaveCSS('border-top-left-radius', '3px');
  });

  test('浮动项支持键盘、回调顺序、取消冒泡与链接顺序', async ({ page }) => {
    const demo = page.locator('.demo-float-button-group');
    const group = demo.getByRole('group', { name: '文档浮动操作', exact: true });
    await group.getByRole('button', { name: '固定', exact: true }).press('Enter');
    await expect(demo.getByTestId('float-events')).toHaveText('item:pin / group:pin');
    await group.getByRole('button', { name: '独立设置', exact: true }).press('Space');
    await expect(demo.getByTestId('float-events')).toHaveText(
      'item:pin / group:pin / item:setting',
    );
    await group.getByRole('button', { name: '页内链接', exact: true }).click();
    await expect(page).toHaveURL(/#float-group-target$/);
    await expect(demo.getByTestId('float-events')).toContainText(
      'hash:#float-group-target / group:link',
    );
    await expect(group.getByRole('button', { name: '不可操作', exact: true })).toBeDisabled();
    await demo.getByRole('button', { name: '切换浮动组禁用', exact: true }).click();
    for (const button of await group.getByRole('button').all()) await expect(button).toBeDisabled();
    await demo.getByRole('button', { name: '切换浮动组禁用', exact: true }).click();
    await expect(group.getByRole('button', { name: '固定', exact: true })).toBeEnabled();
    await expect(group.getByRole('button', { name: '不可操作', exact: true })).toBeDisabled();
  });

  test('浮动角标和数据更新、视觉基线及两组 axe', async ({ page }) => {
    const demo = page.locator('.demo-float-button-group');
    await expect(demo.getByRole('status', { name: '2', exact: true })).toBeVisible();
    await expect(demo).toHaveScreenshot('float-button-group.png');
    await demo.getByRole('button', { name: '增加浮动角标', exact: true }).click();
    await expect(demo.getByRole('status', { name: '3', exact: true })).toBeVisible();
    await demo.getByRole('button', { name: '添加浮动操作', exact: true }).click();
    await demo.getByRole('button', { name: '新增操作', exact: true }).click();
    await expect(demo.getByTestId('float-events')).toHaveText('group:extra-4');
    await demo.getByRole('button', { name: '添加无值操作', exact: true }).click();
    await demo.getByRole('button', { name: '添加无值操作', exact: true }).click();
    await expect(demo.getByRole('button', { name: '无值操作', exact: true })).toHaveCount(2);
    await demo.getByRole('button', { name: '无值操作', exact: true }).nth(1).click();
    await expect(demo.getByTestId('float-events')).toHaveText('group:extra-4 / group:undefined');
    const result = await new AxeBuilder({ page })
      .include('.demo-float-button-group')
      .include('.demo-split-button-group')
      .disableRules(['color-contrast'])
      .analyze();
    expect(result.violations).toEqual([]);
  });
});
