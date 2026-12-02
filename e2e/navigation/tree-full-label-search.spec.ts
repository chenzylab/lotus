import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_FULL_LABEL_SEARCH_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(async ({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', error => messages.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});
test.afterEach(async ({ page }) => { expect(errors.get(page)).toEqual([]); });

for (const mode of ['all', 'only', 'virtual', 'mapped', 'custom']) {
  const word = mode === 'custom' ? 'target' : '目标';
  test(`${mode} 自身命中与可见祖先分开，搜索词透传给自定义行`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label-search="${mode}"]`);
    await demo.locator('.lotus-tree-search-input').fill(word);
    const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
    const target = demo.getByRole('treeitem', { name: '目标叶', exact: true });
    await expect(target).toHaveAttribute('data-search-filtered', 'true');
    await expect(target).toHaveAttribute('data-search-word', word);
    await expect(parent).toHaveAttribute('data-search-filtered', 'false');
    await expect(parent).toHaveAttribute('data-search-word', word);
    const unrelated = demo.getByRole('treeitem', { name: '无关节点', exact: true });
    if (mode === 'only') await expect(unrelated).toHaveCount(0);
    else await expect(unrelated).toHaveAttribute('data-search-filtered', 'false');
  });

  test(`${mode} 搜索切换及清空更新参数，存活行备注保留`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label-search="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
    const input = parent.getByRole('textbox', { name: '父节点备注' });
    await input.fill('保留备注');
    await input.evaluate(element => { element.setAttribute('data-retained', 'true'); });
    const search = demo.locator('.lotus-tree-search-input');
    await search.fill(word);
    const nextWord = mode === 'custom' ? 'other' : '普通';
    await search.fill(nextWord);
    const other = demo.getByRole('treeitem', { name: '普通叶', exact: true });
    await expect(other).toHaveAttribute('data-search-filtered', 'true');
    await expect(parent).toHaveAttribute('data-search-word', nextWord);
    if (mode !== 'only') await expect(demo.getByRole('treeitem', { name: '目标叶', exact: true })).toHaveAttribute('data-search-filtered', 'false');
    await demo.getByRole('button', { name: '清除搜索' }).click();
    await expect(parent).toHaveAttribute('data-search-word', '');
    await expect(parent).toHaveAttribute('data-search-filtered', 'false');
    await expect(demo.getByRole('treeitem', { name: '目标叶', exact: true })).toHaveAttribute('data-search-filtered', 'false');
    await expect(input).toHaveAttribute('data-retained', 'true');
    await expect(input).toHaveValue('保留备注');
  });

  test(`${mode} 同 key 数据刷新搜索状态且回调读取最新节点`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label-search="${mode}"]`);
    await demo.locator('.lotus-tree-search-input').fill(word);
    const target = demo.getByRole('treeitem', { name: '目标叶', exact: true });
    await target.evaluate(element => { element.setAttribute('data-retained', 'true'); });
    await target.getByRole('textbox').fill('节点备注');
    await demo.getByRole('button', { name: '更新同 key 搜索节点' }).click();
    const updated = demo.getByRole('treeitem', { name: '新版目标叶', exact: true });
    await expect(updated).toHaveAttribute('data-retained', 'true');
    await expect(updated).toHaveAttribute('data-search-filtered', 'true');
    await expect(updated).toHaveAttribute('data-search-word', word);
    await expect(updated.getByRole('textbox')).toHaveValue('节点备注');
    await updated.locator('span').last().click();
    await expect(demo.locator('output')).toHaveText('新版目标叶');
    await expect(updated).toHaveAttribute('aria-selected', 'true');
    await demo.getByRole('button', { name: '移除节点搜索命中' }).click();
    if (mode === 'only') {
      await expect(demo.getByRole('treeitem')).toHaveCount(0);
    } else {
      const unmatched = demo.getByRole('treeitem', { name: '移除命中叶', exact: true });
      await expect(unmatched).toHaveAttribute('data-search-filtered', 'false');
      await expect(unmatched).toHaveAttribute('data-search-word', word);
      await expect(unmatched).toHaveAttribute('data-retained', 'true');
      await expect(unmatched.getByRole('textbox')).toHaveValue('节点备注');
    }
  });
}

test('搜索状态示例区域 axe', async ({ page }) => {
  const result = await new AxeBuilder({ page }).include('[data-tree-full-label-search-demo]').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

for (const state of ['default', 'matched']) {
  test(`自定义行搜索 ${state} 视觉基线`, async ({ page }) => {
    const demo = page.locator('[data-tree-full-label-search="all"]');
    if (state === 'matched') await demo.locator('.lotus-tree-search-input').fill('目标');
    await page.addStyleTag({ content: '.lotus-back-top { display: none !important; }' });
    await expect(demo).toHaveScreenshot(`tree-full-label-search-${state}.png`, { animations: 'disabled' });
  });
}
