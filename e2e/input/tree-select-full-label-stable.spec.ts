import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_SELECT_FULL_LABEL_STABLE_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(async ({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', error => messages.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});
test.afterEach(async ({ page }) => { expect(errors.get(page)).toEqual([]); });

for (const mode of ['normal', 'virtual']) {
  test(`${mode} 选择更新保留行和备注，连续 Enter Space 保留焦点`, async ({ page }) => {
    const demo = page.locator(`[data-tree-select-full-label-stable="${mode}"]`);
    await page.getByLabel(`${mode} 稳定行树选择`, { exact: true }).click();
    const panel = page.locator('.lotus-tree-select-panel');
    const row = panel.getByRole('treeitem', { name: '父节点', exact: true });
    const original = await row.elementHandle();
    const note = panel.getByRole('textbox', { name: '父节点备注', exact: true });
    await note.fill('保留备注');
    const button = panel.getByRole('button', { name: '父节点选择', exact: true });
    await button.focus();
    await page.keyboard.press('Enter');
    await expect(row).toHaveAttribute('aria-selected', 'true');
    await expect(row).toHaveClass(/lotus-tree-select-node-selected/);
    expect(await original!.evaluate(element => element.isConnected)).toBe(true);
    await expect(note).toHaveValue('保留备注');
    await expect(button).toBeFocused();
    await page.keyboard.press('Space');
    await expect(row).toHaveAttribute('aria-selected', 'false');
    await expect(button).toBeFocused();
    await expect(note).toHaveValue('保留备注');
    await expect(demo.locator('output')).toHaveText('select:parent:true:父节点:latest=true → change:"parent" → select:null:false:父节点:latest=true → change:null');
  });

  test(`${mode} 同 key 替换数据保留输入和焦点，事件读取最新对象`, async ({ page }) => {
    const demo = page.locator(`[data-tree-select-full-label-stable="${mode}"]`);
    await page.getByLabel(`${mode} 稳定行树选择`, { exact: true }).click();
    const panel = page.locator('.lotus-tree-select-panel');
    const note = panel.getByRole('textbox', { name: '父节点备注', exact: true });
    const original = await note.elementHandle();
    await note.fill('数据替换也保留');
    await page.keyboard.press('F2');
    const updated = panel.getByRole('textbox', { name: '新父节点备注', exact: true });
    await expect(updated).toHaveValue('数据替换也保留');
    expect(await original!.evaluate(element => element.isConnected)).toBe(true);
    await expect(updated).toBeFocused();
    await expect(panel.getByRole('treeitem', { name: '新叶节点', exact: true })).toHaveAttribute('aria-level', '2');
    await panel.getByRole('button', { name: '新父节点选择', exact: true }).click();
    await expect(demo.locator('output')).toHaveText('select:parent:true:新父节点:latest=true → change:"parent"');
  });

  test(`${mode} 同 key 层级变化更新缩进并保留备注`, async ({ page }) => {
    await page.getByLabel(`${mode} 稳定行树选择`, { exact: true }).click();
    const panel = page.locator('.lotus-tree-select-panel');
    const note = panel.getByRole('textbox', { name: '父节点备注', exact: true });
    const original = await note.elementHandle();
    await note.fill('层级变化');
    await page.keyboard.press('F7');
    const row = panel.getByRole('treeitem', { name: '新父节点', exact: true });
    await expect(row).toHaveAttribute('aria-level', '2');
    await expect(row).toHaveCSS('padding-left', '20px');
    expect(await original!.evaluate(element => element.isConnected)).toBe(true);
    await expect(panel.getByRole('textbox', { name: '新父节点备注', exact: true })).toHaveValue('层级变化');
    await expect(panel.getByRole('textbox', { name: '新父节点备注', exact: true })).toBeFocused();
  });

  test(`${mode} key 替换卸载旧行，备注不会迁移到新节点`, async ({ page }) => {
    await page.getByLabel(`${mode} 稳定行树选择`, { exact: true }).click();
    const panel = page.locator('.lotus-tree-select-panel');
    const note = panel.getByRole('textbox', { name: '父节点备注', exact: true });
    const original = await note.elementHandle();
    await note.fill('旧 key 的备注');
    await page.keyboard.press('F6');
    await expect(panel.getByRole('textbox', { name: '替换节点备注', exact: true })).toHaveValue('');
    expect(await original!.evaluate(element => element.isConnected)).toBe(false);
    await expect(panel.getByRole('treeitem', { name: '父节点', exact: true })).toHaveCount(0);
  });

  test(`${mode} 折叠保留父行，已移除的子行重开不保留备注`, async ({ page }) => {
    await page.getByLabel(`${mode} 稳定行树选择`, { exact: true }).click();
    const panel = page.locator('.lotus-tree-select-panel');
    await panel.getByRole('textbox', { name: '父节点备注', exact: true }).fill('父备注');
    const child = panel.getByRole('textbox', { name: '叶节点备注', exact: true });
    const original = await child.elementHandle();
    await child.fill('子备注');
    const expand = panel.getByRole('button', { name: '父节点展开', exact: true });
    await expand.click();
    await expect(child).toHaveCount(0);
    expect(await original!.evaluate(element => element.isConnected)).toBe(false);
    await expect(panel.getByRole('textbox', { name: '父节点备注', exact: true })).toHaveValue('父备注');
    await expect(expand).toBeFocused();
    await page.keyboard.press('Enter');
    await expect(child).toHaveValue('');
    await expect(expand).toBeFocused();
  });
}


test('多选三态变化保留父行备注，独立勾选保留连续焦点', async ({ page }) => {
  const demo = page.locator('[data-tree-select-full-label-stable="multiple"]');
  await page.getByLabel('multiple 稳定行树选择', { exact: true }).click();
  const panel = page.locator('.lotus-tree-select-panel');
  const note = panel.getByRole('textbox', { name: '父节点备注', exact: true });
  const original = await note.elementHandle();
  await note.fill('三态备注');
  await panel.getByRole('checkbox', { name: '叶节点勾选', exact: true }).click();
  const parent = panel.getByRole('checkbox', { name: '父节点勾选', exact: true });
  await expect(parent).toHaveAttribute('aria-checked', 'mixed');
  await parent.focus();
  await page.keyboard.press('Enter');
  await expect(parent).toHaveAttribute('aria-checked', 'true');
  await expect(parent).toBeFocused();
  await page.keyboard.press('Space');
  await expect(parent).toHaveAttribute('aria-checked', 'false');
  await expect(parent).toBeFocused();
  expect(await original!.evaluate(element => element.isConnected)).toBe(true);
  await expect(note).toHaveValue('三态备注');
  await expect(demo.locator('output')).toHaveText('change:["child"] → change:["parent"] → change:[]');
});

test('受控外部三态与暂停回写保留行、输入及键盘焦点', async ({ page }) => {
  const demo = page.locator('[data-tree-select-full-label-stable="controlled"]');
  await page.getByLabel('controlled 稳定行树选择', { exact: true }).click();
  const panel = page.locator('.lotus-tree-select-panel');
  const note = panel.getByRole('textbox', { name: '父节点备注', exact: true });
  const original = await note.elementHandle();
  await note.fill('受控备注');
  await page.keyboard.press('F3');
  const parent = panel.getByRole('checkbox', { name: '父节点勾选', exact: true });
  await expect(parent).toHaveAttribute('aria-checked', 'mixed');
  await expect(note).toBeFocused();
  await parent.focus();
  await page.keyboard.press('Enter');
  await expect(demo.locator('output')).toHaveText('change:["parent"]');
  await expect(parent).toHaveAttribute('aria-checked', 'mixed');
  await expect(parent).toBeFocused();
  await note.focus();
  await page.keyboard.press('F4');
  await expect(parent).toHaveAttribute('aria-checked', 'true');
  await expect(note).toBeFocused();
  await expect(note).toHaveValue('受控备注');
  expect(await original!.evaluate(element => element.isConnected)).toBe(true);
});

test('同 key 禁用更新同步 class 和勾选控件，不替换备注', async ({ page }) => {
  await page.getByLabel('multiple 稳定行树选择', { exact: true }).click();
  const panel = page.locator('.lotus-tree-select-panel');
  const note = panel.getByRole('textbox', { name: '父节点备注', exact: true });
  const original = await note.elementHandle();
  await note.fill('禁用前备注');
  await page.keyboard.press('F8');
  await expect(panel.getByRole('treeitem', { name: '父节点', exact: true })).toHaveClass(/lotus-tree-select-node-disabled/);
  await expect(panel.getByRole('checkbox', { name: '父节点勾选', exact: true })).toBeDisabled();
  await expect(note).toBeFocused();
  await expect(note).toHaveValue('禁用前备注');
  expect(await original!.evaluate(element => element.isConnected)).toBe(true);
});

test('稳定行打开面板 axe', async ({ page }) => {
  await page.getByLabel('multiple 稳定行树选择', { exact: true }).click();
  const result = await new AxeBuilder({ page }).include('.lotus-tree-select-panel').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

for (const state of ['default', 'mixed']) {
  test(`稳定行 ${state} 面板视觉基线`, async ({ page }) => {
    await page.getByLabel('multiple 稳定行树选择', { exact: true }).click();
    const panel = page.locator('.lotus-tree-select-panel');
    if (state === 'mixed') await panel.getByRole('checkbox', { name: '叶节点勾选', exact: true }).click();
    await expect(panel).toHaveScreenshot(`tree-select-full-label-stable-${state}.png`, { animations: 'disabled' });
  });
}
