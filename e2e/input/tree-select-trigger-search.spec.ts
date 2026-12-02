import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_SELECT_TRIGGER_SEARCH_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(async ({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', error => messages.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});
test.afterEach(async ({ page }) => { expect(errors.get(page)).toEqual([]); });

function nodeRow(page: Page, label: string) {
  return page.locator('.lotus-tree-select-panel').getByRole('treeitem').filter({ has: page.getByText(label, { exact: true }) });
}
async function openMode(page: Page, mode: string) {
  const demo = page.locator(`[data-tree-select-trigger-search="${mode}"]`);
  const trigger = demo.getByRole('combobox', { name: `${mode} 触发器树选择`, exact: true });
  await trigger.click();
  const input = demo.locator('input');
  await expect(input).toBeVisible();
  await expect(page.locator('.lotus-popover:has(.lotus-tree-select-panel)')).toHaveCSS('opacity', '1');
  return { demo, trigger, input, panel: page.locator('.lotus-tree-select-panel') };
}

for (const mode of ['single', 'multiple', 'virtual', 'custom-search', 'multiple-hidden']) {
  test(`${mode} 触发器中存在可编辑搜索输入并过滤`, async ({ page }) => {
    const { input, panel, demo } = await openMode(page, mode);
    await input.fill('目标');
    await expect(nodeRow(page, '目标叶')).toBeVisible();
    await expect(nodeRow(page, '普通叶')).toHaveCount(0);
    await expect(demo.locator('output')).toContainText('search:目标');
    await expect(panel.locator('.lotus-tree-select-search-input')).toHaveCount(0);
  });
}

for (const mode of ['single', 'multiple', 'custom-search']) {
  test(`${mode} 输入点击保持打开，左右键和空格留给文本编辑`, async ({ page }) => {
    const { input, trigger } = await openMode(page, mode);
    await input.click();
    await input.click();
    await expect(trigger).toHaveAttribute('aria-expanded', 'true');
    await input.fill('目标');
    await input.press('ArrowLeft');
    await input.press('Space');
    await expect(input).toHaveValue('目 标');
    await expect(trigger).toHaveAttribute('aria-expanded', 'true');
  });
}

for (const mode of ['single', 'virtual', 'custom-search']) {
  test(`${mode} 方向键只前进一次，Enter 选择并关闭清词`, async ({ page }) => {
    const { input, trigger, demo } = await openMode(page, mode);
    await input.fill('目标');
    await input.press('ArrowDown');
    await input.press('ArrowDown');
    await input.press('Enter');
    await expect(trigger).toHaveAttribute('aria-expanded', 'false');
    await expect(input).toHaveValue('');
    await expect(demo.locator('output')).toContainText('select:目标叶 → change:"target" → visible:false');
    await expect(demo.locator('output')).not.toContainText('search: →');
    if (mode !== 'custom-search') await expect(input).toHaveAttribute('placeholder', '目标叶');
  });
}

test('多选勾选清词但保留标签与输入焦点，不产生空搜索通知', async ({ page }) => {
  const { input, trigger, demo } = await openMode(page, 'multiple');
  await input.fill('目标');
  await input.press('ArrowDown');
  await input.press('ArrowDown');
  await input.press('Enter');
  await expect(input).toHaveValue('');
  await expect(input).toBeFocused();
  await expect(trigger).toHaveAttribute('aria-expanded', 'true');
  await expect(trigger.locator('.lotus-tree-select-tag-label')).toHaveText('父节点');
  await expect(demo.locator('output')).toHaveText('visible:true → search:目标 → change:["parent"]');
  await expect(nodeRow(page, '普通叶')).toBeVisible();
});

test('受控暂停回写不改变已选值，应用候选后关闭展示最新值', async ({ page }) => {
  const { input, trigger, demo } = await openMode(page, 'controlled');
  await input.fill('目标');
  await nodeRow(page, '目标叶').locator('.lotus-tree-select-node-content').click();
  await expect(input).toHaveValue('目标');
  await input.press('Escape');
  await expect(input).toHaveAttribute('placeholder', '普通叶');
  await trigger.click();
  await input.press('F2');
  await input.press('Escape');
  await expect(input).toHaveAttribute('placeholder', '目标叶');
  await expect(demo.locator('output')).toContainText('change:"target"');
});

test('保持打开的单选保留搜索，用户清空仍通知 onSearch', async ({ page }) => {
  const { input, trigger, demo } = await openMode(page, 'keep-open');
  await input.fill('目标');
  await nodeRow(page, '目标叶').locator('.lotus-tree-select-node-content').click();
  await expect(trigger).toHaveAttribute('aria-expanded', 'true');
  await expect(input).toHaveValue('目标');
  await input.fill('');
  await expect(nodeRow(page, '普通叶')).toBeVisible();
  await expect(demo.locator('output')).toHaveText('visible:true → search:目标 → select:目标叶 → change:"target" → search:');
});

test('原生失焦不清词，外点和 Escape 关闭清词，重开不保留过滤', async ({ page }) => {
  const { input, trigger, demo } = await openMode(page, 'single');
  await input.fill('目标');
  await input.press('Tab');
  await expect(input).toHaveValue('目标');
  await expect(trigger).toHaveAttribute('aria-expanded', 'true');
  await demo.getByRole('heading').click();
  await expect(input).toHaveValue('');
  await expect(trigger).toHaveAttribute('aria-expanded', 'false');
  await trigger.click();
  await expect(nodeRow(page, '普通叶')).toBeVisible();
  await input.fill('普通');
  await input.press('Escape');
  await expect(input).toHaveValue('');
});

test('自定义单选搜索框不因搜索更新重建 DOM 或丢失焦点', async ({ page }) => {
  const { input } = await openMode(page, 'custom-search');
  await input.evaluate(element => element.setAttribute('data-retained', 'true'));
  await input.fill('目');
  await input.press('End');
  await page.keyboard.insertText('标');
  await expect(input).toHaveValue('目标');
  await expect(input).toBeFocused();
  await expect(input).toHaveAttribute('data-retained', 'true');
});

test('禁用触发器不开放输入或浮层', async ({ page }) => {
  const demo = page.locator('[data-tree-select-trigger-search="disabled"]');
  await expect(demo.locator('input')).toBeDisabled();
  const trigger = demo.getByRole('combobox');
  await trigger.scrollIntoViewIfNeeded();
  const box = await trigger.boundingBox();
  if (!box) throw new Error('禁用触发器没有布局矩形');
  await page.mouse.click(box.x + box.width - 6, box.y + box.height / 2);
  await expect(trigger).toHaveAttribute('aria-expanded', 'false');
  await expect(demo.locator('output')).toHaveText('暂无事件');
});

test('searchRender=false 隐藏单选输入，自定义触发器完全替换默认输入', async ({ page }) => {
  const hidden = page.locator('[data-tree-select-trigger-search="hidden-search"]');
  await expect(hidden.locator('input')).toHaveCount(0);
  await hidden.getByRole('combobox').click();
  await expect(nodeRow(page, '目标叶')).toBeVisible();
  await hidden.getByRole('combobox').press('Escape');
  await expect(page.locator('.lotus-tree-select-panel')).toHaveCount(0);
  const custom = page.locator('[data-tree-select-trigger-search="custom-trigger"]');
  await custom.getByRole('button', { name: '打开自定义面板' }).click();
  await expect(custom.locator('input')).toHaveCount(0);
  await expect(nodeRow(page, '目标叶')).toBeVisible();
});

test('searchAutoFocus 初始化打开并聚焦触发器搜索输入', async ({ page }) => {
  await page.getByRole('button', { name: '挂载自动聚焦树选择', exact: true }).click();
  const demo = page.locator('[data-tree-select-trigger-search="autofocus"]');
  await expect(demo.locator('input')).toBeFocused();
  await expect(demo.getByRole('combobox')).toHaveAttribute('aria-expanded', 'true');
});

test('组合输入的 Enter 不选择或关闭', async ({ page }) => {
  const { input, trigger, demo } = await openMode(page, 'single');
  await input.fill('目标');
  await input.press('ArrowDown');
  await input.press('ArrowDown');
  await input.dispatchEvent('keydown', { key: 'Enter', isComposing: true, keyCode: 229 });
  await expect(trigger).toHaveAttribute('aria-expanded', 'true');
  await expect(demo.locator('output')).toHaveText('visible:true → search:目标');
});

for (const mode of ['single', 'multiple']) {
  test(`${mode} 触发器搜索打开后 axe`, async ({ page }) => {
    await openMode(page, mode);
    const result = await new AxeBuilder({ page }).include(`[data-tree-select-trigger-search="${mode}"]`).include('.lotus-tree-select-panel').disableRules(['color-contrast']).analyze();
    expect(result.violations).toEqual([]);
  });
}

for (const state of ['default', 'multiple']) {
  test(`触发器搜索 ${state} 视觉基线`, async ({ page }) => {
    const mode = state === 'default' ? 'single' : 'multiple';
    const demo = page.locator(`[data-tree-select-trigger-search="${mode}"]`);
    if (state === 'multiple') {
      const { input } = await openMode(page, mode);
      await input.fill('目标');
    }
    await expect(demo.locator('.lotus-tree-select')).toHaveScreenshot(`tree-select-trigger-search-${state}.png`, { animations: 'disabled' });
  });
}
