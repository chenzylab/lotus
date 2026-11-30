import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_FULL_LABEL_ICON_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(async ({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', error => messages.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});
test.afterEach(async ({ page }) => { expect(errors.get(page)).toEqual([]); });

for (const mode of ['default', 'static', 'function', 'virtual']) {
  test(`${mode} 直接渲染 expandIcon 即可展开收起，一次点击只通知一次且不选择`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label-icon="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '自定义父节点', exact: true });
    const switcher = parent.locator('.lotus-tree-switcher');
    await expect(switcher).toBeVisible();
    await parent.evaluate(element => { element.setAttribute('data-retained', 'true'); });
    await parent.focus();
    await switcher.click();
    await expect(parent).toHaveAttribute('aria-expanded', 'true');
    await expect(parent).toHaveAttribute('aria-selected', 'false');
    await expect(parent).toHaveAttribute('data-retained', 'true');
    await expect(parent).toBeFocused();
    await expect(demo.locator('[data-icon-events]')).toHaveText('expand:true:parent');
    if (mode === 'default') await expect(switcher).toHaveClass(/lotus-tree-switcher-expanded/);
    if (mode === 'function' || mode === 'virtual') {
      await expect(parent.locator('[data-custom-expand-icon]')).toHaveAttribute('data-expanded', 'true');
      await expect(parent.locator('[data-custom-expand-icon]')).toHaveClass(/lotus-tree-expand-icon/);
    }
    const child = demo.getByRole('treeitem', { name: '自定义叶节点', exact: true });
    await expect(child.locator('.lotus-tree-switcher-placeholder')).toBeVisible();
    await expect(child.locator('[data-custom-expand-icon], svg')).toHaveCount(0);
    await switcher.click();
    await expect(parent).toHaveAttribute('aria-expanded', 'false');
    await expect(demo.locator('[data-icon-events]')).toHaveText('expand:true:parent → expand:false:parent');
  });

  test(`${mode} 外部展开与同 key 叶状态变化刷新控件且保留自定义行`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label-icon="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '自定义父节点', exact: true });
    await parent.evaluate(element => { element.setAttribute('data-retained', 'true'); });
    await demo.getByRole('button', { name: '外部切换展开' }).click();
    await expect(parent).toHaveAttribute('aria-expanded', 'true');
    await expect(demo.locator('[data-icon-events]')).toHaveText('暂无事件');
    if (mode === 'function' || mode === 'virtual') await expect(parent.locator('[data-custom-expand-icon]')).toHaveText('−');
    await demo.getByRole('button', { name: '改为叶节点' }).click();
    await expect(parent).not.toHaveAttribute('aria-expanded');
    await expect(parent.locator('.lotus-tree-switcher-placeholder')).toBeVisible();
    await expect(parent.locator('[data-custom-expand-icon], svg')).toHaveCount(0);
    await expect(parent).toHaveAttribute('data-retained', 'true');
  });
}

for (const mode of ['lazy', 'empty', 'explicit', 'plain-empty']) {
  test(`${mode} 加载优先且点击加载态不重复加载，完成后按叶状态渲染`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label-icon="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '自定义父节点', exact: true });
    await parent.locator('.lotus-tree-switcher').click();
    await expect(parent.locator('.lotus-tree-switcher-loading')).toBeVisible();
    await expect(parent.locator('[data-custom-expand-icon]')).toHaveCount(0);
    // 旋转图标本身持续变换，点击其稳定的控件宿主以真实派发指针事件。
    await parent.locator('.lotus-tree-switcher').click();
    await expect(demo.locator('[data-icon-load-count]')).toHaveText('加载次数：1');
    await expect(demo.locator('[data-icon-events]')).toHaveText('暂无事件');
    await demo.getByRole('button', { name: '完成整行加载' }).click();
    await expect(parent.locator('.lotus-tree-switcher-loading')).toHaveCount(0);
    await expect(demo.locator('[data-icon-events]')).toHaveText('expand:true:parent');
    if (mode === 'empty' || mode === 'plain-empty') {
      await expect(parent.locator('.lotus-tree-switcher-placeholder')).toBeVisible();
      await expect(parent.locator('[data-custom-expand-icon]')).toHaveCount(0);
      await expect(parent).not.toHaveAttribute('aria-expanded');
    } else {
      await expect(parent.locator('[data-custom-expand-icon]')).toBeVisible();
      await expect(parent).toHaveAttribute('aria-expanded', 'true');
    }
    if (mode === 'lazy') {
      const child = demo.getByRole('treeitem', { name: '自定义叶节点', exact: true });
      await expect(child.locator('.lotus-tree-switcher-placeholder')).toBeVisible();
      await expect(child.locator('[data-custom-expand-icon]')).toHaveCount(0);
    }
  });
}

test('禁用节点的展开控件仍可浏览后代且不触发选择', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label-icon="disabled"]');
  const parent = demo.getByRole('treeitem', { name: '自定义父节点', exact: true });
  await expect(parent).toHaveAttribute('aria-disabled', 'true');
  await parent.scrollIntoViewIfNeeded();
  const box = await parent.locator('.lotus-tree-switcher').boundingBox();
  expect(box).not.toBeNull();
  await page.mouse.click(box!.x + box!.width / 2, box!.y + box!.height / 2);
  await expect(parent).toHaveAttribute('aria-expanded', 'true');
  await expect(parent).toHaveAttribute('aria-selected', 'false');
  await expect(demo.locator('[data-icon-events]')).toHaveText('expand:true:parent');
});

test('自定义展开控件示例区域 axe', async ({ page }) => {
  const result = await new AxeBuilder({ page }).include('[data-tree-full-label-icon-demo]').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

test('自定义展开控件默认视觉基线', async ({ page }) => {
  await page.addStyleTag({ content: '.lotus-back-top { display: none !important; }' });
  await expect(page.locator('[data-tree-full-label-icon-demo]')).toHaveScreenshot('tree-full-label-icon-default.png', { animations: 'disabled' });
});
