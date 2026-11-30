import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_DOUBLE_CLICK_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(async ({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', error => messages.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});
test.afterEach(async ({ page }) => { expect(errors.get(page)).toEqual([]); });

for (const mode of ['doubleClick', 'default-double', 'virtual-double']) {
  test(`${mode} 真实双击仅选择一次，先双击回调后展开，逐行隔离`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
    const target = mode === 'doubleClick' ? parent.locator('span').last() : parent.locator('.lotus-tree-node-label');
    await parent.evaluate(element => { element.setAttribute('data-retained', 'true'); });
    await target.dblclick();
    await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → double:parent → expand:true:parent:true');
    await expect(parent).toHaveAttribute('data-retained', 'true');
    await expect(parent).toHaveAttribute('aria-selected', 'true');
    const child = demo.getByRole('treeitem', { name: '叶节点', exact: true });
    await child.locator('span').last().click();
    await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → double:parent → expand:true:parent:true → select:child:true:true → change:child');
  });

  test(`${mode} 首次立即选择，静默窗口由每次点击延长且没有尾随通知`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
    const target = mode === 'doubleClick' ? parent.locator('span').last() : parent.locator('.lotus-tree-node-label');
    await page.clock.install();
    await page.clock.pauseAt(new Date(Date.now() + 1000));
    await target.click();
    await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent');
    await page.clock.runFor(400);
    await target.click();
    await page.clock.runFor(400);
    await target.click();
    await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent');
    await page.clock.runFor(500);
    await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent');
    await target.click();
    await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → select:parent:true:true');
    await expect(parent).toHaveAttribute('aria-expanded', 'false');
  });

  test(`${mode} 同 key 更新保留窗口，恢复后选择最新原始对象`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
    await page.clock.install();
    await page.clock.pauseAt(new Date(Date.now() + 1000));
    await parent.locator('span').last().click();
    await demo.getByRole('button', { name: '更新同 key 节点' }).click();
    const updated = demo.getByRole('treeitem', { name: '父节点新版', exact: true });
    await updated.locator('span').last().click();
    await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent');
    await page.clock.runFor(500);
    await updated.locator('span').last().click();
    await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → select:parent:true:true');
  });
}

test('多选自定义行双击只勾选一次，不被第二次 click 取消', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label="multiple-double"]');
  const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
  await parent.locator('span').last().dblclick();
  await expect(parent).toHaveAttribute('aria-checked', 'true');
  await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → double:parent → expand:true:parent:true');
});

test('更换 key 后新挂载节点可以立即选择', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label="default-double"]');
  await page.clock.install();
  await page.clock.pauseAt(new Date(Date.now() + 1000));
  const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
  await parent.locator('.lotus-tree-node-label').click();
  await demo.getByRole('button', { name: '更换节点 key' }).click();
  await parent.locator('.lotus-tree-node-label').click();
  await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → select:parent-new:true:true → change:parent-new');
});

test('默认行连续键盘选择即时执行且保留焦点', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label="default-double"]');
  const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
  await parent.focus();
  await parent.press('Enter');
  await parent.press('Space');
  await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → select:parent:true:true');
  await expect(parent).toBeFocused();
  await expect(parent).toHaveAttribute('aria-expanded', 'false');
});

test('自定义行转发键盘点击遵循相同窗口且保留焦点', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label="doubleClick"]');
  const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
  await page.clock.install();
  await page.clock.pauseAt(new Date(Date.now() + 1000));
  await parent.focus();
  await parent.press('Enter');
  await parent.press('Space');
  await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent');
  await page.clock.runFor(500);
  await parent.press('Space');
  await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → select:parent:true:true');
  await expect(parent).toBeFocused();
});

test('双击示例区域 axe', async ({ page }) => {
  const result = await new AxeBuilder({ page }).include('[data-tree-full-label="default-double"]').include('[data-tree-full-label="multiple-double"]').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

test('默认双击示例视觉基线', async ({ page }) => {
  await page.addStyleTag({ content: '.lotus-back-top { display: none !important; }' });
  await expect(page.locator('[data-tree-full-label="default-double"]')).toHaveScreenshot('tree-double-click-default.png', { animations: 'disabled' });
});
