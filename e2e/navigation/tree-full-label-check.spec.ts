import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_FULL_LABEL_CHECK_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(async ({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', error => messages.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});
test.afterEach(async ({ page }) => { expect(errors.get(page)).toEqual([]); });

for (const mode of ['click', 'false', 'doubleClick', 'virtual']) {
  test(`${mode} 独立勾选只切换一次且不触发行展开`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label-check="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
    const checkbox = demo.getByRole('checkbox', { name: '父节点勾选', exact: true });
    await checkbox.click();
    await expect(checkbox).toHaveAttribute('aria-checked', 'true');
    await expect(parent).toHaveAttribute('aria-expanded', 'true');
    await expect(demo.locator('output')).toHaveText('select:parent:true:父节点:true → change:["parent"]');
    await checkbox.click();
    await expect(checkbox).toHaveAttribute('aria-checked', 'false');
    await expect(parent).toHaveAttribute('aria-expanded', 'true');
    await expect(demo.locator('output')).toHaveText('select:parent:true:父节点:true → change:["parent"] → select:parent:false:父节点:true → change:[]');
  });

  test(`${mode} Enter 和 Space 独立勾选并保留焦点`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label-check="${mode}"]`);
    const checkbox = demo.getByRole('checkbox', { name: '父节点勾选', exact: true });
    await checkbox.focus();
    await page.keyboard.press('Enter');
    await expect(checkbox).toHaveAttribute('aria-checked', 'true');
    await expect(checkbox).toBeFocused();
    await page.keyboard.press('Space');
    await expect(checkbox).toHaveAttribute('aria-checked', 'false');
    await expect(checkbox).toBeFocused();
    await expect(demo.locator('output')).toHaveText('select:parent:true:父节点:true → change:["parent"] → select:parent:false:父节点:true → change:[]');
    await expect(demo.getByRole('treeitem', { name: '父节点', exact: true })).toHaveAttribute('aria-expanded', 'true');
  });

  test(`${mode} 同 key 更新后勾选读取最新对象并保留备注`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label-check="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
    await parent.evaluate(element => { element.setAttribute('data-retained', 'true'); });
    await parent.getByRole('textbox').fill('保留勾选备注');
    await demo.getByRole('button', { name: '更新同 key 节点' }).click();
    const updated = demo.getByRole('treeitem', { name: '父节点新版', exact: true });
    await updated.getByRole('checkbox').click();
    await expect(updated).toHaveAttribute('data-retained', 'true');
    await expect(updated.getByRole('textbox')).toHaveValue('保留勾选备注');
    await expect(demo.locator('output')).toHaveText('select:parent:true:父节点新版:true → change:["parent"]');
  });
}

test('doubleClick 独立勾选绕过且不占用行选择窗口', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label-check="doubleClick"]');
  const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
  const checkbox = parent.getByRole('checkbox');
  await page.clock.install();
  await page.clock.pauseAt(new Date(Date.now() + 1000));
  await parent.locator('[data-check-label]').click();
  await checkbox.click();
  await checkbox.click();
  await expect(checkbox).toHaveAttribute('aria-checked', 'true');
  await expect(demo.locator('output')).toHaveText('select:parent:true:父节点:true → change:["parent"] → select:parent:false:父节点:true → change:[] → select:parent:true:父节点:true → change:["parent"]');
  await page.clock.runFor(500);
  await demo.getByRole('button', { name: '清空事件' }).click();
  await checkbox.click();
  await parent.locator('[data-check-label]').click();
  await expect(checkbox).toHaveAttribute('aria-checked', 'true');
  await expect(demo.locator('output')).toHaveText('select:parent:false:父节点:true → change:[] → select:parent:true:父节点:true → change:["parent"]');
});

test('受控勾选暂停回写时保留外部值，应用候选后同步', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label-check="controlled"]');
  const checkbox = demo.getByRole('checkbox', { name: '父节点勾选', exact: true });
  await checkbox.click();
  await checkbox.click();
  await expect(checkbox).toHaveAttribute('aria-checked', 'false');
  await expect(demo.locator('output')).toHaveText('select:parent:true:父节点:true → change:["parent"] → select:parent:true:父节点:true → change:["parent"]');
  await demo.getByRole('button', { name: '应用勾选候选' }).click();
  await expect(checkbox).toHaveAttribute('aria-checked', 'true');
  await checkbox.click();
  await expect(checkbox).toHaveAttribute('aria-checked', 'true');
  await demo.getByRole('button', { name: '应用勾选候选' }).click();
  await expect(checkbox).toHaveAttribute('aria-checked', 'false');
});

test('节点与整树禁用时自定义勾选不可操作', async ({ page }) => {
  for (const mode of ['click', 'disabled']) {
    const demo = page.locator(`[data-tree-full-label-check="${mode}"]`);
    const checkbox = demo.getByRole('checkbox', { name: mode === 'click' ? '禁用叶勾选' : '父节点勾选', exact: true });
    await expect(checkbox).toBeDisabled();
    await expect(checkbox).toHaveAttribute('aria-checked', 'false');
    await expect(demo.locator('output')).toHaveText('暂无事件');
  }
});

test('独立勾选示例区域 axe', async ({ page }) => {
  const result = await new AxeBuilder({ page }).include('[data-tree-full-label-check-demo]').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

for (const state of ['default', 'checked']) {
  test(`独立勾选 ${state} 视觉基线`, async ({ page }) => {
    const demo = page.locator('[data-tree-full-label-check="click"]');
    if (state === 'checked') await demo.getByRole('checkbox', { name: '父节点勾选', exact: true }).click();
    await page.addStyleTag({ content: '.lotus-back-top { display: none !important; }' });
    await expect(demo).toHaveScreenshot(`tree-full-label-check-${state}.png`, { animations: 'disabled' });
  });
}
