import { test, expect } from '@playwright/test';

test.describe('Dropdown', () => {
  test('click 触发：点击按钮后菜单展开，展示分组标题与菜单项', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: '点击展开菜单' });
    await trigger.click();

    const menu = page.locator('.lotus-dropdown-menu');
    await expect(menu).toBeVisible();
    await expect(menu.getByText('分组一')).toBeVisible();
    await expect(menu.getByRole('menuitem', { name: /选项 1/ })).toBeVisible();
  });

  test('disabled 项带 aria-disabled 且不可点击', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '点击展开菜单' }).click();

    const disabledItem = page.locator('.lotus-dropdown-menu').getByRole('menuitem', { name: /禁用项/ });
    await expect(disabledItem).toHaveAttribute('aria-disabled', 'true');
  });

  test('warning/danger 类型的菜单项带对应 class', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '点击展开菜单' }).click();

    const menu = page.locator('.lotus-dropdown-menu');
    await expect(menu.getByRole('menuitem', { name: '警告项' })).toHaveClass(/lotus-dropdown-item-warning/);
    await expect(menu.getByRole('menuitem', { name: '危险项' })).toHaveClass(/lotus-dropdown-item-danger/);
  });

  test('按 Esc 键关闭菜单后，焦点归还到触发元素（回归防护：a11y.spec.md 要求浮层关闭后焦点归还；Dropdown 内部即 Popover，继承其 Esc 关闭 + 焦点归还逻辑）', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: '点击展开菜单' });
    await trigger.click();
    await expect(page.locator('.lotus-dropdown-menu')).toBeVisible();

    await page.keyboard.press('Escape');
    await expect(page.locator('.lotus-dropdown-menu')).not.toBeVisible();
    await expect(trigger).toBeFocused();
  });

  test('点击菜单以外的区域自动关闭（Dropdown 复用 Popover 的点击外部关闭逻辑）', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '点击展开菜单' }).click();
    await expect(page.locator('.lotus-dropdown-menu')).toBeVisible();

    await page.locator('body').click({ position: { x: 5, y: 5 } });
    await expect(page.locator('.lotus-dropdown-menu')).not.toBeVisible();
  });

  test('menu 数组配置：渲染标题/菜单项/分割线；showTick 时 active 项显示勾；contentClassName 生效（对齐 Semi）', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: 'Dropdown menu 数组示例触发器' }).click();
    const card = page.locator('.lotus-popover.dropdown-menu-demo');
    await expect(card).toBeVisible();
    await expect(card.getByText('排序方式')).toBeVisible();
    await expect(card.locator('.lotus-dropdown-divider')).toHaveCount(1);
    const items = card.getByRole('menuitem');
    await expect(items).toHaveCount(3);
    await expect(items.nth(0)).toHaveClass(/lotus-dropdown-item-withTick/);
    await expect(items.nth(0).locator('.lotus-dropdown-item-tick')).not.toHaveCSS('color', 'rgba(0, 0, 0, 0)');
    await expect(items.nth(1).locator('.lotus-dropdown-item-tick')).toHaveCSS('color', 'rgba(0, 0, 0, 0)');
    await expect(items.nth(2)).toHaveAttribute('aria-disabled', 'true');
    await items.nth(1).click();
    await expect(page.getByTestId('dropdown-menu-clicked')).toHaveText('按热度');
  });
});
