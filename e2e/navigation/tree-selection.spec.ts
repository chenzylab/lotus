import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_SELECTION_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(async ({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', error => messages.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});
test.afterEach(async ({ page }) => { expect(errors.get(page)).toEqual([]); });

for (const mode of ['single', 'controlled', 'object']) {
  test(`${mode} 单选保留重复选择，通知顺序及原始对象正确`, async ({ page }) => {
    const demo = page.locator(`[data-tree-selection="${mode}"]`);
    if (mode !== 'single') await demo.getByRole('button', { name: '回写：暂停' }).click();
    const a = demo.getByRole('treeitem', { name: '节点 A', exact: true });
    await a.locator('.lotus-tree-node-content').click();
    await expect(a).toHaveAttribute('aria-selected', 'true');
    await expect(demo.locator('output')).toHaveText('select:a:true:true → change:a');
    await a.locator('.lotus-tree-node-content').click();
    await expect(a).toHaveAttribute('aria-selected', 'true');
    await expect(demo.locator('output')).toHaveText('select:a:true:true → change:a → select:a:true:true');
    const b = demo.getByRole('treeitem', { name: '节点 B', exact: true });
    await b.locator('.lotus-tree-node-content').click();
    await expect(a).toHaveAttribute('aria-selected', 'false');
    await expect(b).toHaveAttribute('aria-selected', 'true');
    await expect(demo.locator('output')).toHaveText('select:a:true:true → change:a → select:a:true:true → select:b:true:true → change:b');
  });
}

for (const mode of ['controlled', 'object']) {
  test(`${mode} 暂停回写时连续点击按外部值计算，应用与清空后同步`, async ({ page }) => {
    const demo = page.locator(`[data-tree-selection="${mode}"]`);
    const a = demo.getByRole('treeitem', { name: '节点 A', exact: true });
    await a.locator('.lotus-tree-node-content').click();
    await a.locator('.lotus-tree-node-content').click();
    await expect(a).toHaveAttribute('aria-selected', 'false');
    await expect(demo.locator('output')).toHaveText('select:a:true:true → change:a → select:a:true:true → change:a');
    await demo.getByRole('button', { name: '应用候选值' }).click();
    await expect(a).toHaveAttribute('aria-selected', 'true');
    await a.locator('.lotus-tree-node-content').click();
    await expect(demo.locator('output')).toHaveText('select:a:true:true → change:a → select:a:true:true → change:a → select:a:true:true');
    await demo.getByRole('button', { name: '清空外部值' }).click();
    await expect(a).toHaveAttribute('aria-selected', 'false');
  });
}

for (const mode of ['related', 'unRelated']) {
  test(`${mode} 多选暂停回写、级联归并与取消的事件正确`, async ({ page }) => {
    const demo = page.locator(`[data-tree-selection="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
    const a = demo.getByRole('treeitem', { name: '节点 A', exact: true });
    await parent.locator('label.lotus-checkbox').click();
    await expect(parent).toHaveAttribute('aria-selected', 'false');
    await expect(parent.locator('input')).not.toBeChecked();
    await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent');
    await demo.getByRole('button', { name: '应用候选值' }).click();
    await expect(parent.locator('input')).toBeChecked();
    await expect(a).toHaveAttribute('aria-selected', mode === 'related' ? 'true' : 'false');
    await demo.getByRole('button', { name: '回写：暂停' }).click();
    await parent.locator('label.lotus-checkbox').click();
    await expect(parent.locator('input')).not.toBeChecked();
    await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → select:parent:false:true → change:');
  });

  test(`${mode} Space 勾选触发一次通知，禁用节点无响应`, async ({ page }) => {
    const demo = page.locator(`[data-tree-selection="${mode}"]`);
    await demo.getByRole('button', { name: '回写：暂停' }).click();
    const a = demo.getByRole('treeitem', { name: '节点 A', exact: true });
    await a.focus();
    await a.press('Space');
    await expect(a).toBeFocused();
    await expect(a).toHaveAttribute('aria-selected', 'true');
    await expect(demo.locator('output')).toHaveText('select:a:true:true → change:a');
    const disabled = demo.getByRole('treeitem', { name: '禁用节点', exact: true });
    await disabled.locator('.lotus-tree-node-content').click();
    await expect(demo.locator('output')).toHaveText('select:a:true:true → change:a');
  });
}

for (const mode of ['multi-object', 'leaf']) {
  test(`${mode} 归并结果与操作节点通知分离`, async ({ page }) => {
    const demo = page.locator(`[data-tree-selection="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
    await demo.getByRole('button', { name: '回写：暂停' }).click();
    await parent.locator('label.lotus-checkbox').click();
    await expect(parent).toHaveAttribute('aria-selected', 'true');
    await expect(demo.locator('output')).toHaveText(`select:parent:true:true → change:${mode === 'leaf' ? 'a,b' : 'parent'}`);
    await parent.locator('label.lotus-checkbox').click();
    await expect(parent).toHaveAttribute('aria-selected', 'false');
    await expect(demo.locator('output')).toContainText('select:parent:false:true → change:');
  });
}

test('单选 Enter 重复选择保持焦点及选中', async ({ page }) => {
  const demo = page.locator('[data-tree-selection="single"]');
  const a = demo.getByRole('treeitem', { name: '节点 A', exact: true });
  await a.focus();
  await a.press('Enter');
  await a.press('Enter');
  await expect(a).toBeFocused();
  await expect(a).toHaveAttribute('aria-selected', 'true');
  await expect(demo.locator('output')).toHaveText('select:a:true:true → change:a → select:a:true:true');
});

test('选择示例区域 axe', async ({ page }) => {
  const result = await new AxeBuilder({ page }).include('[data-tree-selection-demo]').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});
