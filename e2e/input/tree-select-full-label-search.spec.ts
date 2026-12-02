import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_SELECT_FULL_LABEL_SEARCH_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(async ({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', error => messages.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});
test.afterEach(async ({ page }) => { expect(errors.get(page)).toEqual([]); });

async function openMode(page: Page, mode: string) {
  const demo = page.locator(`[data-tree-select-search-state="${mode}"]`);
  const trigger = demo.getByRole('combobox', { name: `${mode} 搜索状态树选择`, exact: true });
  await trigger.click();
  const panel = page.locator('.lotus-tree-select-panel');
  await expect(panel).toBeVisible();
  await expect(page.locator('.lotus-popover:has(.lotus-tree-select-panel)')).toHaveCSS('opacity', '1');
  return { demo, trigger, panel, search: panel.getByPlaceholder(`${mode} 搜索关键词`, { exact: true }), row: (label: string) => panel.getByRole('treeitem', { name: label, exact: true }) };
}

for (const mode of ['all', 'only', 'virtual', 'mapped', 'custom', 'multiple']) {
  const word = mode === 'custom' ? 'target' : '目标';
  test(`${mode} 搜索参数区分自身命中与可见祖先`, async ({ page }) => {
    const { search, row } = await openMode(page, mode);
    await search.fill(word);
    await expect(row('目标叶')).toHaveAttribute('data-search-filtered', 'true');
    await expect(row('目标叶')).toHaveAttribute('data-search-word', word);
    await expect(row('父节点')).toHaveAttribute('data-search-filtered', 'false');
    await expect(row('父节点')).toHaveAttribute('data-search-word', word);
    if (mode === 'only') await expect(row('无关节点')).toHaveCount(0);
    else await expect(row('无关节点')).toHaveAttribute('data-search-filtered', 'false');
  });

  test(`${mode} 搜索切换清空同步 getter，保留存活行备注`, async ({ page }) => {
    const { search, row } = await openMode(page, mode);
    const remark = row('父节点').getByRole('textbox');
    await remark.fill('保留父备注');
    await remark.evaluate(element => element.setAttribute('data-retained', 'true'));
    await search.fill(word);
    const next = mode === 'custom' ? 'other' : '普通';
    await search.fill(next);
    await expect(row('普通叶')).toHaveAttribute('data-search-filtered', 'true');
    await expect(row('父节点')).toHaveAttribute('data-search-word', next);
    if (mode !== 'only') await expect(row('目标叶')).toHaveAttribute('data-search-filtered', 'false');
    await search.fill('');
    await expect(row('目标叶')).toHaveAttribute('data-search-filtered', 'false');
    await expect(row('父节点')).toHaveAttribute('data-search-word', '');
    await expect(remark).toHaveValue('保留父备注');
    await expect(remark).toHaveAttribute('data-retained', 'true');
  });

  test(`${mode} 同 key 数据更新搜索状态并保留 DOM 与焦点`, async ({ page }) => {
    const { search, row, demo } = await openMode(page, mode);
    await search.fill(word);
    const remark = row('目标叶').getByRole('textbox');
    await remark.fill('保留叶备注');
    await remark.evaluate(element => element.setAttribute('data-retained', 'true'));
    await remark.press('F2');
    const updated = row('新版目标叶');
    await expect(updated).toHaveAttribute('data-search-filtered', 'true');
    await expect(updated).toHaveAttribute('data-search-word', word);
    await expect(updated.getByRole('textbox')).toHaveValue('保留叶备注');
    await expect(updated.getByRole('textbox')).toHaveAttribute('data-retained', 'true');
    await expect(updated.getByRole('textbox')).toBeFocused();
    if (mode !== 'multiple') {
      await updated.getByRole('button', { name: '新版目标叶行操作', exact: true }).click();
      await expect(demo.locator('output')).toContainText('select:新版目标叶');
    }
    await updated.getByRole('textbox').press('F3');
    if (mode === 'only') await expect(row('移除命中叶')).toHaveCount(0);
    else {
      const unmatched = row('移除命中叶');
      await expect(unmatched).toHaveAttribute('data-search-filtered', 'false');
      await expect(unmatched).toHaveAttribute('data-search-word', word);
      await expect(unmatched.getByRole('textbox')).toHaveValue('保留叶备注');
      await expect(unmatched.getByRole('textbox')).toBeFocused();
    }
  });
}

test('父节点命中时后代可见但不视为直接命中', async ({ page }) => {
  const { search, row } = await openMode(page, 'only');
  await search.fill('父节点');
  await expect(row('父节点')).toHaveAttribute('data-search-filtered', 'true');
  await expect(row('目标叶')).toHaveAttribute('data-search-filtered', 'false');
  await expect(row('目标叶')).toHaveAttribute('data-search-word', '父节点');
});

test('搜索中的独立勾选只通知一次且保留搜索状态', async ({ page }) => {
  const { search, row, demo } = await openMode(page, 'multiple');
  await search.fill('目标');
  const checkbox = row('目标叶').getByRole('checkbox');
  await checkbox.focus();
  await checkbox.press('Space');
  await expect(checkbox).toHaveAttribute('aria-checked', 'true');
  await expect(checkbox).toBeFocused();
  await expect(row('目标叶')).toHaveAttribute('data-search-filtered', 'true');
  await expect(row('目标叶')).toHaveAttribute('data-search-word', '目标');
  await expect(demo.locator('output')).toHaveText('change:["target"]');
});

test('无匹配后清空恢复节点，过滤卸载的备注不保留', async ({ page }) => {
  const { search, row } = await openMode(page, 'only');
  await row('目标叶').getByRole('textbox').fill('将卸载');
  await search.fill('不存在');
  await expect(row('父节点')).toHaveCount(0);
  await search.fill('');
  await expect(row('目标叶')).toHaveAttribute('data-search-word', '');
  await expect(row('目标叶').getByRole('textbox')).toHaveValue('');
});

test('原生清除按钮支持键盘并归还搜索焦点', async ({ page }) => {
  const { search, row, panel } = await openMode(page, 'all');
  await search.fill('目标');
  const clear = panel.getByRole('button', { name: '清除', exact: true });
  await clear.focus();
  await clear.press('Enter');
  await expect(search).toHaveValue('');
  await expect(search).toBeFocused();
  await expect(row('目标叶')).toHaveAttribute('data-search-filtered', 'false');
  await expect(row('目标叶')).toHaveAttribute('data-search-word', '');
  await expect(clear).toHaveCount(0);
});

test('自定义搜索行打开面板 axe', async ({ page }) => {
  const { search } = await openMode(page, 'all');
  await search.fill('目标');
  const result = await new AxeBuilder({ page }).include('.lotus-tree-select-panel').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

for (const state of ['default', 'matched']) {
  test(`自定义搜索行 ${state} 视觉基线`, async ({ page }) => {
    const { search, panel } = await openMode(page, 'all');
    if (state === 'matched') await search.fill('目标');
    await expect(panel).toHaveScreenshot(`tree-select-full-label-search-${state}.png`, { animations: 'disabled' });
  });
}
