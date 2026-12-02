import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_SELECT_DOUBLE_CLICK_DOC_URL;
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
  const demo = page.locator(`[data-tree-select-double-click="${mode}"]`);
  const trigger = page.getByLabel(`${mode} 双击树选择`, { exact: true });
  await trigger.click();
  const panel = page.locator('.lotus-tree-select-panel');
  await expect(page.locator('.lotus-popover:has(.lotus-tree-select-panel)')).toHaveCSS('opacity', '1');
  const label = mode === 'lazy' ? '异步父节点' : '父节点';
  const row = panel.getByRole('treeitem', { name: label, exact: true });
  const target = mode === 'default-double' ? row.locator('.lotus-tree-select-node-label') : row.getByRole('button', { name: `${label}行操作`, exact: true });
  return { demo, trigger, panel, row, target };
}

async function freezeClock(page: Page) {
  await page.clock.install();
  await page.clock.pauseAt(new Date(Date.now() + 1000));
}

for (const mode of ['doubleClick', 'virtual-double', 'default-double']) {
  test(`${mode} 原生双击只选择一次并展开，存活父行不替换`, async ({ page }) => {
    const { demo, panel, row, target } = await openMode(page, mode);
    const original = await row.elementHandle();
    await page.evaluate(() => {
      document.documentElement.dataset.doubleBubbleCount = '0';
      document.addEventListener('dblclick', () => {
        document.documentElement.dataset.doubleBubbleCount = String(Number(document.documentElement.dataset.doubleBubbleCount) + 1);
      });
    });
    await target.dblclick();
    await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(1);
    await expect(demo.locator('output')).toHaveText(`select:parent:true:父节点:latest=true → change:"parent"${mode === 'default-double' ? '' : ' → double:parent:true'} → expand:true:parent:latest=true`);
    await expect(row).toHaveAttribute('aria-selected', 'true');
    expect(await original!.evaluate(element => element.isConnected)).toBe(true);
    await expect(page.locator('html')).toHaveAttribute('data-double-bubble-count', '0');
    const child = panel.getByRole('treeitem', { name: '叶节点', exact: true });
    await (mode === 'default-double' ? child.locator('.lotus-tree-select-node-label') : child.getByRole('button', { name: '叶节点行操作', exact: true })).click();
    await expect(demo.locator('output')).toContainText('select:child:true:叶节点:latest=true → change:"child"');
  });

  test(`${mode} 首击立即选择，每次点击延长窗口且没有尾随通知`, async ({ page }) => {
    const { demo, panel, target } = await openMode(page, mode);
    await freezeClock(page);
    await target.click();
    const first = 'select:parent:true:父节点:latest=true → change:"parent"';
    await expect(demo.locator('output')).toHaveText(first);
    await page.clock.runFor(400);
    await target.click();
    await page.clock.runFor(400);
    await target.click();
    await expect(demo.locator('output')).toHaveText(first);
    await page.clock.runFor(500);
    await expect(demo.locator('output')).toHaveText(first);
    await target.click();
    await expect(demo.locator('output')).toHaveText(`${first} → select:null:false:父节点:latest=true → change:null`);
    await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(0);
  });

  test(`${mode} 同 key 保留窗口并读取最新对象，更换 key 后立即选择`, async ({ page }) => {
    const { demo, trigger, panel, target } = await openMode(page, mode);
    await freezeClock(page);
    await target.click();
    const first = 'select:parent:true:父节点:latest=true → change:"parent"';
    const updateControl = mode === 'default-double' ? trigger : panel.getByRole('textbox', { name: '父节点备注', exact: true });
    await updateControl.focus();
    await page.keyboard.press('F2');
    const updated = panel.getByRole('treeitem', { name: '父节点新版', exact: true });
    const updatedTarget = mode === 'default-double' ? updated.locator('.lotus-tree-select-node-label') : updated.getByRole('button', { name: '父节点新版行操作', exact: true });
    await updatedTarget.click();
    await expect(demo.locator('output')).toHaveText(first);
    await page.clock.runFor(500);
    await updatedTarget.click();
    await expect(demo.locator('output')).toHaveText(`${first} → select:null:false:父节点新版:latest=true → change:null`);
    await (mode === 'default-double' ? trigger : panel.getByRole('textbox', { name: '父节点新版备注', exact: true })).focus();
    await page.keyboard.press('F6');
    const replacement = panel.getByRole('treeitem', { name: '父节点', exact: true });
    await (mode === 'default-double' ? replacement.locator('.lotus-tree-select-node-label') : replacement.getByRole('button', { name: '父节点行操作', exact: true })).click();
    await expect(demo.locator('output')).toContainText('select:parent-new:true:父节点:latest=true → change:"parent-new"');
  });
}

for (const mode of ['false', 'click']) {
  test(`${mode} 双击仍执行两次单击，双击回调不额外展开`, async ({ page }) => {
    const { demo, panel, target } = await openMode(page, mode);
    await target.dblclick();
    const clickExpands = mode === 'click';
    await expect(demo.locator('output')).toHaveText(`select:parent:true:父节点:latest=true → change:"parent"${clickExpands ? ' → expand:true:parent:latest=true' : ''} → select:null:false:父节点:latest=true → change:null${clickExpands ? ' → expand:false:parent:latest=true' : ''} → double:parent:true`);
    await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(0);
  });
}

test('多选真实双击仅勾选一次，再展开子节点', async ({ page }) => {
  const { demo, panel, target } = await openMode(page, 'multiple');
  await target.dblclick();
  await expect(panel.getByRole('checkbox', { name: '父节点勾选', exact: true })).toHaveAttribute('aria-checked', 'true');
  await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(1);
  await expect(demo.locator('output')).toHaveText('change:["parent"] → double:parent:true → expand:true:parent:latest=true');
});

test('受控双击仅提交一次勾选和展开候选，应用后同步', async ({ page }) => {
  const { demo, trigger, panel, target } = await openMode(page, 'controlled');
  await target.dblclick();
  await expect(demo.locator('output')).toHaveText('change:["parent"] → double:parent:true → expand:true:parent:latest=true');
  await expect(panel.getByRole('checkbox', { name: '父节点勾选', exact: true })).toHaveAttribute('aria-checked', 'false');
  await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(0);
  await trigger.click();
  await expect(panel).toHaveCount(0);
  await demo.getByRole('button', { name: '应用受控候选' }).click();
  await trigger.click();
  await expect(panel.getByRole('checkbox', { name: '父节点勾选', exact: true })).toHaveAttribute('aria-checked', 'true');
  await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(1);
});

test('懒加载原生双击仅选择和加载一次', async ({ page }) => {
  const { demo, panel, target } = await openMode(page, 'lazy');
  await target.dblclick();
  await expect(panel.getByRole('treeitem', { name: '异步子叶', exact: true })).toHaveCount(1);
  await expect(demo.locator('output')).toHaveText('select:lazy:true:异步父节点:latest=true → change:"lazy" → double:lazy:true → load:lazy → loaded:lazy → expand:true:lazy:latest=true');
});

test('普通叶节点不展开，禁用父节点仅展开不选择', async ({ page }) => {
  const { demo, panel } = await openMode(page, 'doubleClick');
  await panel.getByRole('button', { name: '独立叶节点行操作', exact: true }).dblclick();
  const first = 'select:other:true:独立叶节点:latest=true → change:"other" → double:other:true';
  await expect(demo.locator('output')).toHaveText(first);
  const disabledTarget = panel.getByRole('button', { name: '禁用父节点行操作', exact: true });
  await disabledTarget.scrollIntoViewIfNeeded();
  const bounds = await disabledTarget.boundingBox();
  expect(bounds).not.toBeNull();
  // aria-disabled 阻止选择，但父节点仍允许展开；使用真实指针双击。
  await page.mouse.dblclick(bounds!.x + bounds!.width / 2, bounds!.y + bounds!.height / 2);
  await expect(panel.getByRole('treeitem', { name: '禁用分支子叶', exact: true })).toHaveCount(1);
  await expect(demo.locator('output')).toHaveText(`${first} → double:blocked:true → expand:true:blocked:latest=true`);
});

test('默认行触发器键盘选择绕过鼠标窗口，连续 Enter 即时执行', async ({ page }) => {
  const { demo, trigger, panel, target } = await openMode(page, 'default-double');
  await freezeClock(page);
  await target.click();
  await trigger.focus();
  await page.keyboard.press('ArrowDown');
  await page.keyboard.press('Enter');
  await page.keyboard.press('Enter');
  await expect(demo.locator('output')).toHaveText('select:parent:true:父节点:latest=true → change:"parent" → select:null:false:父节点:latest=true → change:null → select:parent:true:父节点:latest=true → change:"parent"');
  await expect(trigger).toBeFocused();
  await expect(panel.getByRole('treeitem', { name: '叶节点', exact: true })).toHaveCount(0);
});

test('自定义原生按钮键盘合成点击遵循相同窗口并保留焦点', async ({ page }) => {
  const { demo, target } = await openMode(page, 'doubleClick');
  await freezeClock(page);
  await target.focus();
  await page.keyboard.press('Enter');
  await page.keyboard.press('Space');
  await expect(demo.locator('output')).toHaveText('select:parent:true:父节点:latest=true → change:"parent"');
  await expect(target).toBeFocused();
  await page.clock.runFor(500);
  await page.keyboard.press('Space');
  await expect(demo.locator('output')).toHaveText('select:parent:true:父节点:latest=true → change:"parent" → select:null:false:父节点:latest=true → change:null');
  await expect(target).toBeFocused();
});

test('独立勾选绕过且不占用或延长行选择窗口，独立展开不选择', async ({ page }) => {
  const { demo, panel, target } = await openMode(page, 'multiple');
  await freezeClock(page);
  const check = panel.getByRole('checkbox', { name: '父节点勾选', exact: true });
  await check.click();
  await target.click();
  await check.click();
  await page.clock.runFor(400);
  await check.click();
  await panel.getByRole('button', { name: '父节点展开', exact: true }).click();
  await page.clock.runFor(100);
  await target.click();
  await expect(demo.locator('output')).toHaveText('change:["parent"] → change:[] → change:["parent"] → change:[] → expand:true:parent:latest=true → change:["parent"]');
});

test('双击打开面板 axe', async ({ page }) => {
  const { target } = await openMode(page, 'doubleClick');
  await target.dblclick();
  const result = await new AxeBuilder({ page }).include('.lotus-tree-select-panel').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

for (const state of ['default', 'expanded']) {
  test(`双击 ${state} 面板视觉基线`, async ({ page }) => {
    const { panel, target } = await openMode(page, 'doubleClick');
    if (state === 'expanded') await target.dblclick();
    await expect(panel).toHaveScreenshot(`tree-select-double-click-${state}.png`, { animations: 'disabled' });
  });
}
