import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_SELECT_LABEL_SEARCH_DOC_URL;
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
  const demo = page.locator(`[data-tree-select-label-search="${mode}"]`);
  const trigger = demo.getByRole('combobox', { name: `${mode} 标签搜索树选择`, exact: true });
  await trigger.click();
  const panel = page.locator('.lotus-tree-select-panel');
  await expect(page.locator('.lotus-popover:has(.lotus-tree-select-panel)')).toHaveCSS('opacity', '1');
  const search = (mode === 'trigger' ? demo : panel).getByPlaceholder(`${mode} 标签搜索词`, { exact: true });
  return { demo, trigger, panel, search, label: (text: string) => panel.locator('.lotus-tree-select-node-label').filter({ hasText: text }) };
}

for (const mode of ['default', 'virtual', 'mapped', 'trigger', 'multiple']) {
  test(`${mode} 默认标签高亮全部命中并随搜索切换清空`, async ({ page }) => {
    const { search, panel, label } = await openMode(page, mode);
    await search.fill('目标');
    await expect(label('目标 a.b 目标').locator('.lotus-highlight-tag')).toHaveText(['目标', '目标']);
    await expect(label('父节点').locator('.lotus-highlight-tag')).toHaveCount(0);
    await search.fill('普通');
    await expect(label('普通叶').locator('.lotus-highlight-tag')).toHaveText('普通');
    await search.fill('');
    await expect(panel.locator('.lotus-highlight-tag')).toHaveCount(0);
    await expect(label('目标 a.b 目标')).toBeVisible();
  });
}

for (const mode of ['custom', 'custom-virtual', 'custom-mapped']) {
  test(`${mode} renderLabel 收到树行 label 和当前搜索原文`, async ({ page }) => {
    const { search, panel } = await openMode(page, mode);
    const target = panel.locator('[data-custom-label][data-node-key="target"]');
    await expect(target).toHaveAttribute('data-label-word', '');
    await expect(target.locator('strong')).toHaveText('目标 a.b 目标');
    await search.fill('目标');
    await expect(target).toHaveAttribute('data-label-word', '目标');
    await expect(panel.locator('[data-custom-label][data-node-key="parent"]')).toHaveAttribute('data-label-word', '目标');
    await expect(panel.locator('.lotus-highlight-tag')).toHaveCount(0);
    await target.evaluate(element => element.setAttribute('data-retained', 'true'));
    await search.press('ArrowDown');
    await search.press('ArrowDown');
    await expect(target).toHaveAttribute('data-retained', 'true');
    await expect(search).toBeFocused();
    await search.fill('普通');
    await expect(panel.locator('[data-custom-label][data-node-key="other"]')).toHaveAttribute('data-label-word', '普通');
    await search.fill('');
    await expect(target).toHaveAttribute('data-label-word', '');
  });

  test(`${mode} 同 key 更新后传递最新 label 数据与搜索词`, async ({ page }) => {
    const { search, panel, demo, trigger } = await openMode(page, mode);
    await search.fill('目标');
    await trigger.press('F2');
    const target = panel.locator('[data-custom-label][data-node-key="target"]');
    await expect(target.locator('strong')).toHaveText('新版目标 a.b 目标');
    await expect(target).toHaveAttribute('data-label-word', '目标');
    await target.click();
    await expect(demo.locator('output')).toContainText('select:新版目标 a.b 目标');
  });
}

test('大小写与正则特殊字符按字面匹配全部位置，不 trim 搜索词', async ({ page }) => {
  const { search, label } = await openMode(page, 'default');
  await search.fill('AB');
  await expect(label('Ab A+B ab a+b').locator('.lotus-highlight-tag')).toHaveText(['Ab', 'ab']);
  await search.fill('a+b');
  await expect(label('Ab A+B ab a+b').locator('.lotus-highlight-tag')).toHaveText(['A+B', 'a+b']);
  await search.fill('a.b');
  await expect(label('目标 a.b 目标').locator('.lotus-highlight-tag')).toHaveText('a.b');
  await search.fill(' ');
  await expect(label('目标 a.b 目标').locator('.lotus-highlight-tag')).toHaveText([' ', ' ']);
});

test('命中父节点的可见后代不自动高亮', async ({ page }) => {
  const { search, panel, label } = await openMode(page, 'default');
  await search.fill('父节点');
  await expect(label('父节点').locator('.lotus-highlight-tag')).toHaveText('父节点');
  await expect(label('目标 a.b 目标')).toBeVisible();
  await expect(panel.locator('.lotus-highlight-tag')).toHaveCount(1);
});

test('按 code 命中而 label 无搜索词时不产生高亮片段', async ({ page }) => {
  const { search, panel, label } = await openMode(page, 'code');
  await search.fill('secret');
  await expect(label('目标 a.b 目标')).toBeVisible();
  await expect(panel.locator('.lotus-highlight-tag')).toHaveCount(0);
});

test('数字与富标签不转换成高亮文本，富标签 DOM 保留', async ({ page }) => {
  const { search, panel, trigger } = await openMode(page, 'types');
  const rich = panel.getByRole('button', { name: '富标签操作', exact: true });
  await rich.evaluate(element => element.setAttribute('data-retained', 'true'));
  await search.fill('123');
  await expect(panel.locator('.lotus-tree-select-node-label').filter({ hasText: '123123' })).toHaveText('123123');
  await expect(panel.locator('.lotus-highlight-tag')).toHaveCount(0);
  await search.fill('富标签');
  await expect(rich).toHaveAttribute('data-retained', 'true');
  await expect(panel.locator('.lotus-highlight-tag')).toHaveCount(0);
  await rich.focus();
  await trigger.press('F2');
  await expect(panel.locator('.lotus-tree-select-node-label').filter({ hasText: '新版目标' })).toBeVisible();
});

test('整行渲染继续优先并接收搜索原文', async ({ page }) => {
  const { search, panel } = await openMode(page, 'full');
  await search.fill('目标');
  await expect(panel.locator('[data-full-label]').filter({ hasText: '目标 a.b 目标' })).toHaveAttribute('data-label-word', '目标');
  await expect(panel.locator('.lotus-highlight-tag, .lotus-tree-select-node-label')).toHaveCount(0);
});

for (const mode of ['default', 'mapped']) {
  test(`${mode} 高亮不改变选择值，选中项使用展示字段优先级`, async ({ page }) => {
    const { search, label, trigger, demo } = await openMode(page, mode);
    await search.fill('目标');
    await label('目标 a.b 目标').locator('.lotus-highlight-tag').first().click();
    await expect(demo.locator('output')).toHaveText('select:目标 a.b 目标 → change:"target"');
    await expect(trigger.locator('.lotus-tree-select-value')).toHaveText(mode === 'mapped' ? '目标 a.b 目标' : '已选 target');
  });
}

for (const mode of ['tags', 'tags-mapped']) {
  test(`${mode} 默认多选标签与折叠气泡使用展示字段优先级`, async ({ page }) => {
    const demo = page.locator(`[data-tree-select-label-search="${mode}"]`);
    await expect(demo.locator('.lotus-tree-select-tag-label')).toHaveText(mode === 'tags' ? '已选 target' : '目标 a.b 目标');
    await demo.locator('.lotus-tree-select-tag-rest').hover();
    await expect(page.locator('.lotus-tree-select-rest-popover .lotus-tree-select-tag')).toHaveText(mode === 'tags' ? '已选 literal' : 'Ab A+B ab a+b');
  });
}

for (const mode of ['default', 'multiple']) {
  test(`${mode} 非空标签搜索 axe`, async ({ page }) => {
    const { search } = await openMode(page, mode);
    await search.fill('目标');
    const result = await new AxeBuilder({ page }).include(`[data-tree-select-label-search="${mode}"]`).include('.lotus-tree-select-panel').disableRules(['color-contrast']).analyze();
    expect(result.violations).toEqual([]);
  });
}

for (const theme of ['light', 'dark']) {
  test(`${theme} 搜索高亮文字通过对比度检查`, async ({ page }) => {
    await page.evaluate(theme => document.documentElement.setAttribute('data-theme', theme), theme);
    const { search } = await openMode(page, 'default');
    await search.fill('目标');
    const result = await new AxeBuilder({ page }).include('.lotus-tree-select-panel .lotus-highlight-tag').withRules(['color-contrast']).analyze();
    expect(result.violations).toEqual([]);
  });
}

for (const state of ['default', 'matched']) {
  test(`标签搜索 ${state} 视觉基线`, async ({ page }) => {
    const { search, panel } = await openMode(page, 'default');
    if (state === 'matched') await search.fill('目标');
    await expect(panel).toHaveScreenshot(`tree-select-label-search-${state}.png`, { animations: 'disabled' });
  });
}
