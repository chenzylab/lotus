import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_SELECT_FULL_LABEL_ICON_DOC_URL;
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
  const demo = page.locator(`[data-tree-select-icon="${mode}"]`);
  const trigger = page.getByLabel(`${mode} 展开树选择`, { exact: true });
  await trigger.click();
  const panel = page.locator('.lotus-tree-select-panel');
  await expect(page.locator('.lotus-popover:has(.lotus-tree-select-panel)')).toHaveCSS('opacity', '1');
  function row(label: string) {
    return mode.startsWith('default')
      ? panel.getByRole('treeitem').filter({ has: page.getByText(label, { exact: true }) })
      : panel.getByRole('treeitem', { name: label, exact: true });
  }
  const parent = row(mode.includes('lazy') ? '待加载节点' : '父节点');
  const command = mode.startsWith('default') ? trigger : parent.getByRole('textbox');
  return { demo, trigger, panel, row, parent, command };
}

for (const mode of ['normal', 'virtual', 'static', 'function', 'default', 'default-function', 'mapped']) {
  test(`${mode} 完整控件独立展开一次，叶占位不选择`, async ({ page }) => {
    const { demo, panel, row, parent } = await openMode(page, mode);
    const switcher = parent.locator('.lotus-tree-select-switcher');
    await switcher.click();
    await expect(row('叶节点')).toHaveCount(1);
    await expect(demo.locator('output')).toHaveText('expand:parent:true:父节点');
    if (mode.includes('function')) await expect(parent.getByRole('button', { name: '函数展开控件' })).toHaveAttribute('aria-expanded', 'true');
    if (mode === 'static') await expect(parent.locator('[data-static-expand]')).toHaveText('静态箭头');
    await switcher.click();
    await expect(row('叶节点')).toHaveCount(0);
    await expect(demo.locator('output')).toHaveText('expand:parent:true:父节点 → expand:parent:false:父节点');
    await row('独立叶节点').locator('.lotus-tree-select-switcher-placeholder').click();
    await expect(demo.locator('output')).toHaveText('expand:parent:true:父节点 → expand:parent:false:父节点');
    await expect(panel).toBeVisible();
  });
}

for (const mode of ['normal', 'virtual', 'function']) {
  test(`${mode} 同 key 更新保留备注和焦点，控件使用新节点`, async ({ page }) => {
    const { demo, parent, row, command } = await openMode(page, mode);
    const original = await command.elementHandle();
    await command.fill('原备注');
    await page.keyboard.press('F2');
    const updated = row('父节点新版');
    await expect(updated.getByRole('textbox')).toHaveValue('原备注');
    await expect(updated.getByRole('textbox')).toBeFocused();
    expect(await original!.evaluate(element => element.isConnected)).toBe(true);
    const target = mode === 'function' ? updated.getByRole('button', { name: '函数展开控件' }) : updated.locator('.lotus-tree-select-switcher');
    await target.click();
    await expect(demo.locator('output')).toHaveText('expand:parent:true:父节点新版');
    await expect(parent).toHaveCount(0);
  });
}

test('受控控件只提交候选，应用与外部更新同步', async ({ page }) => {
  const { demo, row, parent, command } = await openMode(page, 'controlled');
  await parent.locator('.lotus-tree-select-switcher').click();
  await expect(row('叶节点')).toHaveCount(0);
  await expect(demo.locator('output')).toHaveText('expand:parent:true:父节点');
  await command.focus();
  await page.keyboard.press('F8');
  await expect(row('叶节点')).toHaveCount(1);
  await page.keyboard.press('F9');
  await expect(row('叶节点')).toHaveCount(0);
  await expect(demo.locator('output')).toHaveText('expand:parent:true:父节点');
});

for (const mode of ['lazy', 'default-lazy', 'static-lazy', 'function-lazy']) {
  test(`${mode} 加载中图标与行展开不重复请求，完成后显示子叶`, async ({ page }) => {
    const { demo, row, parent, command } = await openMode(page, mode);
    await parent.locator('.lotus-tree-select-switcher').click();
    await expect(demo.locator('output')).toHaveText('load:parent');
    const loading = parent.locator('.lotus-tree-select-switcher-loading');
    await expect(loading).toHaveCount(1);
    await expect(parent.locator('[data-static-expand]')).toHaveCount(0);
    await expect(parent.getByRole('button', { name: '函数展开控件' })).toHaveCount(0);
    // 旋转图标的矩形持续变化，点击其固定外层以保留真实指针命中检查。
    await parent.locator('.lotus-tree-select-switcher').click();
    await parent.locator('.lotus-tree-select-switcher').click();
    await (!mode.startsWith('default') ? parent.getByRole('button', { name: '待加载节点行操作' }) : parent.locator('.lotus-tree-select-node-label')).click();
    await expect(demo.locator('output')).toHaveText('load:parent → select:parent → change:"parent"');
    await command.focus();
    await page.keyboard.press('F4');
    await expect(row('加载子叶')).toHaveCount(1);
    await expect(loading).toHaveCount(0);
    await expect(demo.locator('output')).toHaveText('load:parent → select:parent → change:"parent" → loaded:parent → expand:parent:true:待加载节点');
    await expect(row('加载子叶').locator('.lotus-tree-select-switcher-placeholder')).toHaveCount(1);
  });

  test(`${mode} 空结果转叶，显式非叶保留控件且不重新加载`, async ({ page }) => {
    const { demo, row, parent, command, trigger } = await openMode(page, mode);
    await row('明确叶节点').locator('.lotus-tree-select-switcher-placeholder').click();
    await expect(demo.locator('output')).toHaveText('暂无事件');
    await parent.locator('.lotus-tree-select-switcher').click();
    await command.focus();
    await page.keyboard.press('F6');
    await expect(parent.locator('.lotus-tree-select-switcher-placeholder')).toHaveCount(1);
    await parent.locator('.lotus-tree-select-switcher-placeholder').click();
    const explicit = row('显式非叶节点');
    await explicit.locator('.lotus-tree-select-switcher').click();
    await (!mode.startsWith('default') ? explicit.getByRole('textbox') : trigger).focus();
    await page.keyboard.press('F6');
    await expect(explicit.locator('.lotus-tree-select-switcher-loading')).toHaveCount(0);
    await expect(explicit.locator('.lotus-tree-select-switcher:not(.lotus-tree-select-switcher-placeholder)')).toHaveCount(1);
    await explicit.locator('.lotus-tree-select-switcher').click();
    await explicit.locator('.lotus-tree-select-switcher').click();
    await expect(demo.locator('output')).toHaveText('load:parent → loaded:parent → expand:parent:true:待加载节点 → load:explicit → loaded:explicit → expand:explicit:true:显式非叶节点 → expand:explicit:false:显式非叶节点 → expand:explicit:true:显式非叶节点');
  });
}

test('失败后清除加载态并允许重试', async ({ page }) => {
  const { demo, parent, command, row } = await openMode(page, 'lazy');
  await parent.locator('.lotus-tree-select-switcher').click();
  await command.focus();
  await page.keyboard.press('F5');
  await expect(demo.locator('output')).toHaveText('load:parent → error:parent:示例加载失败');
  await expect(parent.locator('.lotus-tree-select-switcher-loading')).toHaveCount(0);
  await parent.locator('.lotus-tree-select-switcher').click();
  await command.focus();
  await page.keyboard.press('F4');
  await expect(row('加载子叶')).toHaveCount(1);
  await expect(demo.locator('output')).toHaveText('load:parent → error:parent:示例加载失败 → load:parent → loaded:parent → expand:parent:true:待加载节点');
});

test('默认触发器方向键可加载未声明 isLeaf 的节点，重复右键不重复请求', async ({ page }) => {
  const { demo, trigger, row } = await openMode(page, 'default-lazy');
  await trigger.focus();
  await page.keyboard.press('ArrowDown');
  await page.keyboard.press('ArrowRight');
  await page.keyboard.press('ArrowRight');
  await expect(demo.locator('output')).toHaveText('load:parent');
  await page.keyboard.press('F4');
  await expect(row('加载子叶')).toHaveCount(1);
  await expect(trigger).toBeFocused();
  await expect(demo.locator('output')).toHaveText('load:parent → loaded:parent → expand:parent:true:待加载节点');
});

test('函数图标连续原生键盘操作保留焦点且不选择', async ({ page }) => {
  const { demo, parent, row } = await openMode(page, 'function');
  const button = parent.getByRole('button', { name: '函数展开控件' });
  await button.focus();
  await page.keyboard.press('Enter');
  await expect(row('叶节点')).toHaveCount(1);
  await expect(button).toBeFocused();
  await page.keyboard.press('Space');
  await expect(row('叶节点')).toHaveCount(0);
  await expect(button).toBeFocused();
  await expect(demo.locator('output')).toHaveText('expand:parent:true:父节点 → expand:parent:false:父节点');
});

test('完整展开控件面板 axe', async ({ page }) => {
  await openMode(page, 'normal');
  const result = await new AxeBuilder({ page }).include('.lotus-tree-select-panel').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

for (const state of ['default', 'loading']) {
  test(`展开控件 ${state} 面板视觉基线`, async ({ page }) => {
    const { panel, parent } = await openMode(page, state === 'loading' ? 'lazy' : 'normal');
    if (state === 'loading') await parent.locator('.lotus-tree-select-switcher').click();
    await expect(panel).toHaveScreenshot(`tree-select-full-label-icon-${state}.png`, { animations: 'disabled' });
  });
}
