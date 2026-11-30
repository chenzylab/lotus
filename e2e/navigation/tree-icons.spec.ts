import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_ICONS_DOC_URL;
const errors = new WeakMap<Page, string[]>();

test.beforeEach(async ({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', error => messages.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});

test.afterEach(async ({ page }) => {
  expect(errors.get(page)).toEqual([]);
});

for (const mode of ['static', 'function', 'virtual', 'mapped']) {
  test(`${mode} 自定义展开图标实际渲染，点击只展开一次`, async ({ page }) => {
    const demo = page.locator(`[data-tree-icon-variant="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
    const icon = parent.locator('[data-expand-icon]');
    await expect(icon).toHaveText(mode === 'static' ? '◇' : '−');
    await icon.click();
    await expect(parent).toHaveAttribute('aria-expanded', 'false');
    await expect(demo.getByRole('treeitem', { name: '子节点', exact: true })).toHaveCount(0);
    await expect(demo.locator('output')).toHaveText('expand:false:root');
    if (mode !== 'static') await expect(icon).toHaveAttribute('data-expanded', 'false');
    await icon.click();
    await expect(parent).toHaveAttribute('aria-expanded', 'true');
    await expect(demo.locator('output')).toHaveText('expand:false:root → expand:true:root');
    await expect(parent.locator('.lotus-tree-switcher')).toHaveCSS('transform', 'none');
    await expect(demo.getByRole('treeitem', { name: '子节点', exact: true }).locator('[data-expand-icon]')).toHaveCount(0);
  });

  test(`${mode} 单项图标优先，同 key 节点更新后使用最新图标和回调数据`, async ({ page }) => {
    const demo = page.locator(`[data-tree-icon-variant="${mode}"]`);
    const parent = demo.locator('[role="treeitem"][data-key="root"]');
    await expect(parent.locator('.lotus-tree-node-icon')).toHaveText('单项图标');
    await expect(demo.locator('[data-key="child"] .lotus-tree-node-icon')).toHaveText('全局：子节点');
    await parent.evaluate(node => node.setAttribute('data-retained', 'true'));
    await demo.getByRole('button', { name: `更新 ${mode} 节点`, exact: true }).click();
    await expect(parent).toHaveAccessibleName('父节点新版');
    await expect(parent.locator('.lotus-tree-node-label')).toHaveText('父节点新版');
    await expect(parent.locator('.lotus-tree-node-icon')).toHaveText('单项图标新版');
    await expect(parent).toHaveAttribute('data-retained', 'true');
    await demo.getByRole('button', { name: `移除 ${mode} 单项图标`, exact: true }).click();
    await expect(parent.locator('.lotus-tree-node-icon')).toHaveText('全局：父节点新版');
    await parent.locator('.lotus-tree-node-content').click();
    await expect(demo.locator('output')).toHaveText('select:root:父节点新版');
    await demo.getByRole('button', { name: `切换 ${mode} 受控展开`, exact: true }).click();
    await expect(parent).toHaveAttribute('aria-expanded', 'false');
    await expect(demo.locator('output')).toHaveText('select:root:父节点新版');
    if (mode !== 'static') await expect(parent.locator('[data-expand-icon]')).toHaveText('+');
  });
}

test('directory 默认箭头与文件夹图标继续响应展开', async ({ page }) => {
  const demo = page.locator('[data-tree-icon-variant="directory"]');
  const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
  await expect(parent.locator('.lotus-tree-node-icon')).toHaveText('单项图标');
  await demo.getByRole('button', { name: '移除 directory 单项图标', exact: true }).click();
  const path = parent.locator('.lotus-tree-node-icon svg path').first();
  const expandedPath = await path.getAttribute('d');
  await parent.locator('.lotus-tree-switcher').click();
  await expect(parent).toHaveAttribute('aria-expanded', 'false');
  await expect(path).not.toHaveAttribute('d', expandedPath!);
  await expect(parent.locator('.lotus-tree-switcher')).toHaveClass(/lotus-tree-switcher/);
});

test('加载态优先于自定义图标，完成后叶节点没有展开图标', async ({ page }) => {
  const demo = page.locator('[data-tree-icon-lazy]');
  const parent = demo.getByRole('treeitem', { name: '懒加载父节点', exact: true });
  await parent.locator('[data-expand-icon="lazy"]').click();
  await expect(parent.locator('.lotus-tree-switcher-loading')).toBeVisible();
  await expect(parent.locator('[data-expand-icon]')).toHaveCount(0);
  await demo.getByRole('button', { name: '完成图标树加载', exact: true }).click();
  await expect(parent.locator('[data-expand-icon="lazy"]')).toBeVisible();
  const leaf = demo.getByRole('treeitem', { name: '已加载叶节点', exact: true });
  await expect(leaf).toBeVisible();
  await expect(leaf.locator('[data-expand-icon]')).toHaveCount(0);
  await expect(leaf).not.toHaveAttribute('aria-expanded');
});

test('自定义图标不影响节点方向键展开与 Enter 选择', async ({ page }) => {
  const demo = page.locator('[data-tree-icon-variant="function"]');
  const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
  await parent.focus();
  await parent.press('ArrowLeft');
  await expect(parent).toHaveAttribute('aria-expanded', 'false');
  await expect(parent.locator('[data-expand-icon]')).toHaveText('+');
  await parent.press('ArrowRight');
  await expect(parent.locator('[data-expand-icon]')).toHaveText('−');
  await parent.press('Enter');
  await expect(parent).toHaveAttribute('aria-selected', 'true');
  await expect(parent).toBeFocused();
});

test('图标示例区域 axe', async ({ page }) => {
  const result = await new AxeBuilder({ page }).include('[data-tree-icons-demo]').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

test('图标示例默认视觉基线', async ({ page }) => {
  test.skip(!!productionUrl, '生产专项不比较不同应用背景');
  await page.addStyleTag({ content: '.lotus-back-top { display: none !important; }' });
  await expect(page.locator('[data-tree-icons-demo]')).toHaveScreenshot('tree-icons-default.png');
});
