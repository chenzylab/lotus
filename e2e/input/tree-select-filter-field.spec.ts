import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_SELECT_FILTER_FIELD_DOC_URL;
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
  const demo = page.locator(`[data-tree-select-filter-field="${mode}"]`);
  const trigger = demo.getByRole('combobox', { name: `${mode} 过滤字段树选择`, exact: true });
  await trigger.click();
  const panel = page.locator('.lotus-tree-select-panel');
  await expect(page.locator('.lotus-popover:has(.lotus-tree-select-panel)')).toHaveCSS('opacity', '1');
  const search = (mode === 'trigger' ? demo : panel).getByPlaceholder(`${mode} 字段搜索词`, { exact: true });
  return { demo, trigger, panel, search };
}

for (const mode of ['field', 'mapped-field', 'virtual', 'trigger', 'multiple', 'custom', 'full']) {
  test(`${mode} 独立字段搜索及数据替换使用同一解析`, async ({ page }) => {
    const { demo, trigger, panel, search } = await openMode(page, mode);
    await search.fill('sKu-aB+1');
    await expect(panel.getByText('显示目标', { exact: true })).toBeVisible();
    await expect(panel.getByText('普通节点', { exact: true })).toHaveCount(0);
    await expect(panel.locator('.lotus-highlight-tag')).toHaveCount(0);
    if (mode === 'full') {
      await expect(panel.locator('[data-filter-row="parent"]')).toHaveAttribute('data-filtered', 'false');
      await expect(panel.locator('[data-filter-row="target"]')).toHaveAttribute('data-filtered', 'true');
      await expect(panel.locator('[data-filter-row="target"]')).toHaveAttribute('data-search-word', 'sKu-aB+1');
    }
    await trigger.press('F2');
    await expect(panel.getByText('新版显示目标', { exact: true })).toBeVisible();
    await expect(panel.getByText('新版普通节点', { exact: true })).toHaveCount(0);
    await search.fill('');
    await expect(panel.getByText('新版普通节点', { exact: true })).toBeVisible();
    await search.fill('SKU-Ab+1');
    await panel.getByText('新版显示目标', { exact: true }).click();
    await expect(demo.locator('output')).toContainText(mode === 'multiple' ? 'change:["other"]' : 'change:"other"');
    if (mode !== 'multiple') {
      await expect(demo.locator('output')).toContainText('select:新版显示目标');
      if (mode !== 'trigger') await expect(trigger).toContainText(mode === 'mapped-field' ? '新版显示目标' : '已选 other');
    } else {
      await expect(search).toHaveValue('SKU-Ab+1');
    }
  });
}

for (const mode of ['default', 'mapped', 'explicit-label']) {
  test(`${mode} 默认过滤字段遵守 label 映射并在更新后重算`, async ({ page }) => {
    const { trigger, panel, search } = await openMode(page, mode);
    await search.fill('目标');
    await expect(panel.getByText('显示目标', { exact: true })).toBeVisible();
    await search.fill('字面旧名');
    await expect(panel.getByText('显示目标', { exact: true })).toHaveCount(0);
    await search.fill('目标');
    await trigger.press('F2');
    await expect(panel.getByText('新版显示目标', { exact: true })).toBeVisible();
    await expect(panel.getByText('新版普通节点', { exact: true })).toHaveCount(0);
  });
}

for (const mode of ['types', 'custom-types']) {
 test(`${mode} 空值、缺失、数字及对象按字符串契约匹配，不 trim`, async ({ page }) => {
  const { panel, search } = await openMode(page, mode);
  await search.fill('123');
  await expect(panel.getByText('数字字段', { exact: true })).toBeVisible();
  await expect(panel.getByText('空字段', { exact: true })).toHaveCount(0);
  await expect(panel.getByText('缺失字段', { exact: true })).toHaveCount(0);
  await search.fill('对象编码');
  await expect(panel.getByText('对象字段', { exact: true })).toBeVisible();
  await search.fill(' 对象编码');
  await expect(panel.getByText('对象字段', { exact: true })).toHaveCount(0);
  await search.fill('');
  await expect(panel.getByText('空字段', { exact: true })).toBeVisible();
  await expect(panel.getByText('缺失字段', { exact: true })).toBeVisible();
});

}

test('dropdown 清除按钮恢复全树并通知空词', async ({ page }) => {
  const { demo, panel, search } = await openMode(page, 'field');
  await search.fill('SKU-Ab+1');
  await panel.locator('.lotus-tree-select-search-clear').click();
  await expect(search).toHaveValue('');
  await expect(search).toBeFocused();
  await expect(panel.getByText('普通节点', { exact: true })).toBeVisible();
  await expect(demo.locator('output')).toContainText('search:""');
});

test('trigger 关闭清词后重新按字段搜索', async ({ page }) => {
  const { demo, trigger, panel, search } = await openMode(page, 'trigger');
  await search.fill('SKU-Ab+1');
  await search.press('Escape');
  await expect(trigger).toHaveAttribute('aria-expanded', 'false');
  await expect(search).toHaveValue('');
  await trigger.click();
  await expect(panel.getByText('普通节点', { exact: true })).toBeVisible();
  await search.fill('OTHER');
  await expect(panel.getByText('普通节点', { exact: true })).toBeVisible();
  await expect(panel.getByText('显示目标', { exact: true })).toHaveCount(0);
  await expect(demo.locator('output')).not.toContainText('search:""');
});

test('字段搜索后的面板通过现有 axe 规则', async ({ page }) => {
  const { search } = await openMode(page, 'field');
  await search.fill('SKU-Ab+1');
  const result = await new AxeBuilder({ page }).include('.lotus-tree-select-panel').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

for (const state of ['default', 'matched']) {
  test(`过滤字段视觉基线 ${state}`, async ({ page }) => {
    const { panel, search } = await openMode(page, 'field');
    if (state === 'matched') await search.fill('SKU-Ab+1');
    await expect(panel).toHaveScreenshot(`tree-select-filter-field-${state}.png`, { animations: 'disabled' });
  });
}
