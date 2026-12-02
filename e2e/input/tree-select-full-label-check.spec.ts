import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_SELECT_FULL_LABEL_CHECK_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(async ({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', error => messages.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});
test.afterEach(async ({ page }) => { expect(errors.get(page)).toEqual([]); });

for (const mode of ['normal', 'virtual', 'unRelated']) {
  test(`${mode} 嵌套勾选只通知一次且面板保持打开`, async ({ page }) => {
    const demo = page.locator(`[data-tree-select-full-label-check="${mode}"]`);
    const trigger = page.getByLabel(`${mode} 自定义勾选树选择`, { exact: true });
    await trigger.click();
    const panel = page.locator('.lotus-tree-select-panel');
    const checkbox = panel.getByRole('checkbox', { name: '父节点勾选', exact: true });
    await checkbox.click();
    await expect(checkbox).toHaveAttribute('aria-checked', 'true');
    await expect(demo.locator('output')).toHaveText('change:["parent"]');
    await expect(trigger).toHaveAttribute('aria-expanded', 'true');
    await expect(panel.getByRole('treeitem')).toHaveCount(4);
    await checkbox.click();
    await expect(checkbox).toHaveAttribute('aria-checked', 'false');
    await expect(demo.locator('output')).toHaveText('change:["parent"] → change:[]');
    await expect(trigger).toHaveAttribute('aria-expanded', 'true');
  });

  test(`${mode} Enter 和 Space 每次只通知一次`, async ({ page }) => {
    const demo = page.locator(`[data-tree-select-full-label-check="${mode}"]`);
    await page.getByLabel(`${mode} 自定义勾选树选择`, { exact: true }).click();
    const checkbox = page.locator('.lotus-tree-select-panel').getByRole('checkbox', { name: '父节点勾选', exact: true });
    await checkbox.focus();
    await page.keyboard.press('Enter');
    await expect(checkbox).toHaveAttribute('aria-checked', 'true');
    // 本例聚焦事件隔离；连续焦点由 full-label-stable 专项验证。
    await checkbox.focus();
    await page.keyboard.press('Space');
    await expect(checkbox).toHaveAttribute('aria-checked', 'false');
    await expect(demo.locator('output')).toHaveText('change:["parent"] → change:[]');
  });

  test(`${mode} 叶子勾选遵循级联关系且禁用叶不变`, async ({ page }) => {
    const demo = page.locator(`[data-tree-select-full-label-check="${mode}"]`);
    await page.getByLabel(`${mode} 自定义勾选树选择`, { exact: true }).click();
    const panel = page.locator('.lotus-tree-select-panel');
    await panel.getByRole('checkbox', { name: '叶节点勾选', exact: true }).click();
    await expect(panel.getByRole('checkbox', { name: '父节点勾选', exact: true })).toHaveAttribute('aria-checked', mode === 'unRelated' ? 'false' : 'mixed');
    await expect(demo.locator('output')).toHaveText('change:["child"]');
    const blocked = panel.getByRole('checkbox', { name: '禁用叶勾选', exact: true });
    await expect(blocked).toBeDisabled();
    await expect(blocked).toHaveAttribute('aria-checked', 'false');
  });
}

test('受控暂停回写每次只提交通知，应用候选后同步', async ({ page }) => {
  const demo = page.locator('[data-tree-select-full-label-check="controlled"]');
  const trigger = page.getByLabel('controlled 自定义勾选树选择', { exact: true });
  await trigger.click();
  const checkbox = page.locator('.lotus-tree-select-panel').getByRole('checkbox', { name: '父节点勾选', exact: true });
  await checkbox.click();
  await checkbox.click();
  await expect(checkbox).toHaveAttribute('aria-checked', 'false');
  await expect(demo.locator('output')).toHaveText('change:["parent"] → change:["parent"]');
  await demo.getByRole('button', { name: '应用勾选候选' }).click();
  await expect(trigger).toHaveAttribute('aria-expanded', 'false');
  await trigger.click();
  await expect(checkbox).toHaveAttribute('aria-checked', 'true');
  await checkbox.click();
  await expect(checkbox).toHaveAttribute('aria-checked', 'true');
  await expect(demo.locator('output')).toHaveText('change:["parent"] → change:["parent"] → change:[]');
  await demo.getByRole('button', { name: '应用勾选候选' }).click();
  await trigger.click();
  await expect(checkbox).toHaveAttribute('aria-checked', 'false');
});

test('整树禁用同步到触发器且不产生勾选通知', async ({ page }) => {
  const demo = page.locator('[data-tree-select-full-label-check="normal"]');
  const trigger = page.getByLabel('normal 自定义勾选树选择', { exact: true });
  await trigger.click();
  await expect(page.locator('.lotus-popover:has(.lotus-tree-select-panel)')).toHaveCSS('opacity', '1');
  await demo.getByRole('button', { name: '切换整树禁用' }).click();
  await expect(trigger).toHaveAttribute('aria-disabled', 'true');
  await expect(demo.locator('output')).toHaveText('暂无事件');
});

test('自定义勾选打开面板区域 axe', async ({ page }) => {
  await page.getByLabel('normal 自定义勾选树选择', { exact: true }).click();
  const result = await new AxeBuilder({ page }).include('.lotus-tree-select-panel').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

for (const state of ['default', 'checked']) {
  test(`自定义勾选 ${state} 面板视觉基线`, async ({ page }) => {
    await page.getByLabel('normal 自定义勾选树选择', { exact: true }).click();
    const panel = page.locator('.lotus-tree-select-panel');
    if (state === 'checked') await panel.getByRole('checkbox', { name: '父节点勾选', exact: true }).click();
    await expect(panel).toHaveScreenshot(`tree-select-full-label-check-${state}.png`, { animations: 'disabled' });
  });
}
