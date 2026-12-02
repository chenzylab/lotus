import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_SELECT_FULL_LABEL_EXPAND_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(async ({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', error => messages.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});
test.afterEach(async ({ page }) => { expect(errors.get(page)).toEqual([]); });

for (const mode of ['normal', 'virtual', 'false', 'doubleClick']) {
  test(`${mode} 整行选择及 click 模式展开收起`, async ({ page }) => {
    const demo = page.locator(`[data-tree-select-full-label-expand="${mode}"]`);
    const trigger = page.getByLabel(`${mode} 自定义展开树选择`, { exact: true });
    await trigger.click();
    const panel = page.locator('.lotus-tree-select-panel');
    if (mode === 'doubleClick') {
      await page.clock.install();
      await page.clock.pauseAt(new Date(Date.now() + 1000));
    }
    await panel.getByRole('button', { name: '父节点整行操作', exact: true }).click();
    const expands = mode === 'normal' || mode === 'virtual';
    await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(expands ? 1 : 0);
    await expect(demo.locator('output')).toHaveText(`select:parent:true → change:"parent"${expands ? ' → expand:parent:true:parent' : ''}`);
    await expect(trigger).toHaveAttribute('aria-expanded', 'true');
    // 双击模式的两次独立操作须跨过静默窗口；快速连续点击另有专项。
    if (mode === 'doubleClick') await page.clock.runFor(500);
    await panel.getByRole('button', { name: '父节点整行操作', exact: true }).click();
    await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(0);
    await expect(demo.locator('output')).toHaveText(`select:parent:true → change:"parent"${expands ? ' → expand:parent:true:parent' : ''} → select:null:false → change:null${expands ? ' → expand::false:parent' : ''}`);
  });

  test(`${mode} 独立 onExpand 不触发选择`, async ({ page }) => {
    const demo = page.locator(`[data-tree-select-full-label-expand="${mode}"]`);
    await page.getByLabel(`${mode} 自定义展开树选择`, { exact: true }).click();
    const panel = page.locator('.lotus-tree-select-panel');
    await panel.getByRole('button', { name: '父节点独立展开', exact: true }).click();
    await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(1);
    await expect(demo.locator('output')).toHaveText('expand:parent:true:parent');
    await panel.getByRole('button', { name: '父节点独立展开', exact: true }).click();
    await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(0);
    await expect(demo.locator('output')).toHaveText('expand:parent:true:parent → expand::false:parent');
  });
}

for (const mode of ['normal', 'virtual']) {
  test(`${mode} 原生按钮 Enter 和 Space 走同一点击展开路径`, async ({ page }) => {
    const demo = page.locator(`[data-tree-select-full-label-expand="${mode}"]`);
    await page.getByLabel(`${mode} 自定义展开树选择`, { exact: true }).click();
    const panel = page.locator('.lotus-tree-select-panel');
    const row = panel.getByRole('button', { name: '父节点整行操作', exact: true });
    await row.focus();
    await page.keyboard.press('Enter');
    await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(1);
    // 本例聚焦点击展开；连续焦点由 full-label-stable 专项验证。
    await row.focus();
    await page.keyboard.press('Space');
    await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(0);
    await expect(demo.locator('output')).toHaveText('select:parent:true → change:"parent" → expand:parent:true:parent → select:null:false → change:null → expand::false:parent');
  });
}

test('叶节点不通知展开，禁用父节点仍可展开但不选择', async ({ page }) => {
  const demo = page.locator('[data-tree-select-full-label-expand="normal"]');
  await page.getByLabel('normal 自定义展开树选择', { exact: true }).click();
  const panel = page.locator('.lotus-tree-select-panel');
  await panel.getByRole('button', { name: '父节点独立展开', exact: true }).click();
  await panel.getByRole('button', { name: '叶节点整行操作', exact: true }).click();
  await expect(demo.locator('output')).toHaveText('expand:parent:true:parent → select:child:true → change:"child"');
  const disabledRow = panel.getByRole('button', { name: '禁用父节点整行操作', exact: true });
  await disabledRow.scrollIntoViewIfNeeded();
  const rect = await disabledRow.boundingBox();
  expect(rect).not.toBeNull();
  // aria-disabled 禁止选择，但上游仍允许展开；用真实指针验证，避免 locator 的禁用拦截。
  await page.mouse.click(rect!.x + rect!.width / 2, rect!.y + rect!.height / 2);
  await expect(panel.getByRole('treeitem', { name: '禁用分支子叶', exact: true })).toHaveCount(1);
  await expect(demo.locator('output')).toHaveText('expand:parent:true:parent → select:child:true → change:"child" → expand:parent,blocked:true:blocked');
});

test('多选整行先勾选后展开，独立勾选不展开', async ({ page }) => {
  const demo = page.locator('[data-tree-select-full-label-expand="multiple"]');
  await page.getByLabel('multiple 自定义展开树选择', { exact: true }).click();
  const panel = page.locator('.lotus-tree-select-panel');
  await panel.getByRole('checkbox', { name: '父节点勾选', exact: true }).click();
  await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(0);
  await expect(demo.locator('output')).toHaveText('change:["parent"]');
  await panel.getByRole('button', { name: '父节点整行操作', exact: true }).click();
  await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(1);
  await expect(demo.locator('output')).toHaveText('change:["parent"] → change:[] → expand:parent:true:parent');
});

test('受控展开暂停回写仅提交候选，应用后同步', async ({ page }) => {
  const demo = page.locator('[data-tree-select-full-label-expand="controlled"]');
  const trigger = page.getByLabel('controlled 自定义展开树选择', { exact: true });
  await trigger.click();
  const panel = page.locator('.lotus-tree-select-panel');
  await panel.getByRole('button', { name: '父节点整行操作', exact: true }).click();
  await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(0);
  await expect(demo.locator('output')).toHaveText('select:parent:true → change:"parent" → expand:parent:true:parent');
  await trigger.click();
  await expect(panel).toHaveCount(0);
  await demo.getByRole('button', { name: '应用展开候选' }).click();
  await trigger.click();
  await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(1);
  await panel.getByRole('button', { name: '父节点整行操作', exact: true }).click();
  await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(1);
  await expect(demo.locator('output')).toContainText('expand::false:parent');
});

test('懒加载行点击触发一次加载并展示子节点', async ({ page }) => {
  const demo = page.locator('[data-tree-select-full-label-expand="lazy"]');
  await page.getByLabel('lazy 自定义展开树选择', { exact: true }).click();
  const panel = page.locator('.lotus-tree-select-panel');
  await panel.getByRole('button', { name: '异步父节点整行操作', exact: true }).click();
  await expect(panel.getByRole('treeitem', { name: '异步子叶', exact: true })).toHaveCount(1);
  await expect(demo.locator('output')).toHaveText('select:lazy:true → change:"lazy" → load:lazy → loaded:lazy → expand:lazy:true:lazy');
});

test('单选关闭面板后仍保留本次行点击展开', async ({ page }) => {
  const demo = page.locator('[data-tree-select-full-label-expand="close"]');
  const trigger = page.getByLabel('close 自定义展开树选择', { exact: true });
  await trigger.click();
  await page.locator('.lotus-tree-select-panel').getByRole('button', { name: '父节点整行操作', exact: true }).click();
  await expect(trigger).toHaveAttribute('aria-expanded', 'false');
  await expect(demo.locator('output')).toHaveText('select:parent:true → change:"parent" → expand:parent:true:parent');
  await trigger.click();
  await expect(page.locator('.lotus-tree-select-panel').getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(1);
});

test('自定义点击展开面板 axe', async ({ page }) => {
  await page.getByLabel('normal 自定义展开树选择', { exact: true }).click();
  await page.locator('.lotus-tree-select-panel').getByRole('button', { name: '父节点整行操作', exact: true }).click();
  const result = await new AxeBuilder({ page }).include('.lotus-tree-select-panel').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

for (const state of ['default', 'expanded']) {
  test(`自定义展开 ${state} 面板视觉基线`, async ({ page }) => {
    await page.getByLabel('normal 自定义展开树选择', { exact: true }).click();
    const panel = page.locator('.lotus-tree-select-panel');
    if (state === 'expanded') await panel.getByRole('button', { name: '父节点整行操作', exact: true }).click();
    await expect(panel).toHaveScreenshot(`tree-select-full-label-expand-${state}.png`, { animations: 'disabled' });
  });
}
