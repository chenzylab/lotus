import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_FULL_LABEL_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(async ({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', error => messages.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});
test.afterEach(async ({ page }) => { expect(errors.get(page)).toEqual([]); });

for (const mode of ['click', 'virtual']) {
  test(`${mode} 自定义行点击先选择再展开，重复点击仅重复选择和切换展开`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
    await parent.locator('span').last().click();
    await expect(parent).toHaveAttribute('aria-expanded', 'true');
    await expect(demo.getByRole('treeitem', { name: '叶节点', exact: true })).toBeVisible();
    await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → expand:true:parent:true');
    await parent.locator('span').last().click();
    await expect(parent).toHaveAttribute('aria-expanded', 'false');
    await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → expand:true:parent:true → select:parent:true:true → expand:false:parent:true');
  });
}

for (const mode of ['click', 'doubleClick', 'false']) {
  test(`${mode} 独立展开开关只通知展开，叶节点只通知选择`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
    await parent.locator('[data-full-label-switcher]').click();
    await expect(parent).toHaveAttribute('aria-expanded', 'true');
    await expect(demo.locator('output')).toHaveText('expand:true:parent:true');
    const child = demo.getByRole('treeitem', { name: '叶节点', exact: true });
    await expect(child).not.toHaveAttribute('aria-expanded');
    await child.click();
    await expect(demo.locator('output')).toHaveText('expand:true:parent:true → select:child:true:true → change:child');
  });
}

for (const mode of ['doubleClick', 'false']) {
  test(`${mode} 单击不展开，双击遵守展开配置`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label="${mode}"]`);
    const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
    await page.clock.install();
    await page.clock.pauseAt(new Date(Date.now() + 1000));
    await parent.click();
    await expect(parent).toHaveAttribute('aria-expanded', 'false');
    await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent');
    await demo.getByRole('button', { name: '清空事件' }).click();
    await page.clock.runFor(500);
    await parent.dblclick();
    await expect(parent).toHaveAttribute('aria-expanded', mode === 'doubleClick' ? 'true' : 'false');
    const selection = mode === 'doubleClick' ? 'select:parent:true:true' : 'select:parent:true:true → select:parent:true:true';
    await expect(demo.locator('output')).toHaveText(selection + ' → double:parent' + (mode === 'doubleClick' ? ' → expand:true:parent:true' : ''));
  });
}

test('受控展开暂停回写不改界面，应用候选和外部收起同步', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label="controlled"]');
  const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
  await parent.click();
  await expect(parent).toHaveAttribute('aria-expanded', 'false');
  await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → expand:true:parent:true');
  await demo.getByRole('button', { name: '应用展开候选' }).click();
  await expect(parent).toHaveAttribute('aria-expanded', 'true');
  await demo.getByRole('button', { name: '展开回写：暂停' }).click();
  await parent.click();
  await expect(parent).toHaveAttribute('aria-expanded', 'false');
  await parent.click();
  await expect(parent).toHaveAttribute('aria-expanded', 'true');
  await demo.getByRole('button', { name: '外部收起' }).click();
  await expect(parent).toHaveAttribute('aria-expanded', 'false');
});

test('禁用自定义行不选择，仍可展开浏览后代', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label="disabled"]');
  const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
  await expect(parent).toHaveAttribute('aria-disabled', 'true');
  // aria-disabled 只禁止选择；用真实指针验证仍允许展开的浏览入口。
  await parent.scrollIntoViewIfNeeded();
  const parentBox = await parent.boundingBox();
  expect(parentBox).not.toBeNull();
  await page.mouse.click(parentBox!.x + parentBox!.width / 2, parentBox!.y + parentBox!.height / 2);
  await expect(parent).toHaveAttribute('aria-expanded', 'true');
  await expect(demo.locator('output')).toHaveText('expand:true:parent:true');
  const child = demo.getByRole('treeitem', { name: '叶节点', exact: true });
  await child.scrollIntoViewIfNeeded();
  const childBox = await child.boundingBox();
  expect(childBox).not.toBeNull();
  await page.mouse.click(childBox!.x + childBox!.width / 2, childBox!.y + childBox!.height / 2);
  await expect(demo.locator('output')).toHaveText('expand:true:parent:true');
});

test('示例连续转发 Enter/Space，每次只触发一次点击回调', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label="click"]');
  const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
  await parent.focus();
  await parent.press('Enter');
  await expect(parent).toHaveAttribute('aria-expanded', 'true');
  await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → expand:true:parent:true');
  await expect(parent).toBeFocused();
  await parent.press('Space');
  await expect(parent).toHaveAttribute('aria-expanded', 'false');
  await expect(demo.locator('output')).toContainText('select:parent:true:true → expand:false:parent:true');
});

for (const mode of ['click', 'virtual']) {
  test(`${mode} 自定义行连续展开收起保留原 DOM 与键盘焦点`, async ({ page }) => {
    const parent = page.locator(`[data-tree-full-label="${mode}"]`).getByRole('treeitem', { name: '父节点', exact: true });
    await parent.evaluate(element => { element.setAttribute('data-retained', 'true'); });
    await parent.focus();
    await parent.press('Enter');
    await expect(parent).toHaveAttribute('aria-expanded', 'true');
    await expect(parent).toHaveAttribute('aria-selected', 'true');
    await expect(parent).toBeFocused();
    await expect(parent).toHaveAttribute('data-retained', 'true');
    await parent.press('Space');
    await expect(parent).toHaveAttribute('aria-expanded', 'false');
    await expect(parent).toBeFocused();
    await expect(parent).toHaveAttribute('data-retained', 'true');
  });
}

test('外部展开及同 key 数据更新保留输入节点、输入值和焦点，并刷新状态与回调', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label="editor"]');
  let parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
  const input = parent.getByRole('textbox');
  await input.fill('保留的本地编辑');
  await input.evaluate(element => { element.setAttribute('data-retained', 'true'); });
  // 外部数据更新不应像真实指针点击按钮一样主动转移当前编辑焦点。
  await demo.getByRole('button', { name: '外部切换展开' }).evaluate(button => (button as HTMLButtonElement).click());
  await expect(parent).toHaveAttribute('aria-expanded', 'true');
  await expect(input).toHaveValue('保留的本地编辑');
  await expect(input).toBeFocused();
  await expect(input).toHaveAttribute('data-retained', 'true');
  await demo.getByRole('button', { name: '更新同 key 节点' }).evaluate(button => (button as HTMLButtonElement).click());
  parent = demo.getByRole('treeitem', { name: '父节点新版', exact: true });
  const updatedInput = parent.getByRole('textbox', { name: '父节点新版备注' });
  await expect(updatedInput).toHaveValue('保留的本地编辑');
  await expect(updatedInput).toBeFocused();
  await expect(updatedInput).toHaveAttribute('data-retained', 'true');
  await parent.locator('span').last().click();
  await expect(parent).toHaveAttribute('aria-selected', 'true');
  await expect(demo.locator('output')).toHaveText('select:parent:true:true → change:parent → expand:false:parent:true');
});

test('多选状态与半选状态持续更新并保留自定义行', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label="multiple"]');
  const parent = demo.getByRole('treeitem', { name: '父节点', exact: true });
  await parent.evaluate(element => { element.setAttribute('data-retained', 'true'); });
  await parent.locator('[data-full-label-switcher]').click();
  const child = demo.getByRole('treeitem', { name: '叶节点', exact: true });
  await child.click();
  await expect(child).toHaveAttribute('aria-checked', 'true');
  await expect(parent).toHaveAttribute('aria-checked', 'mixed');
  await expect(parent).toHaveAttribute('aria-selected', 'false');
  await parent.focus();
  await parent.press('Enter');
  await expect(parent).toHaveAttribute('aria-checked', 'true');
  await expect(parent).toHaveAttribute('aria-selected', 'true');
  await expect(parent).toBeFocused();
  await parent.press('Space');
  await expect(parent).toHaveAttribute('aria-checked', 'false');
  await expect(parent).toHaveAttribute('aria-selected', 'false');
  await expect(parent).toBeFocused();
  await expect(parent).toHaveAttribute('data-retained', 'true');
});

test('整行自定义示例区域 axe', async ({ page }) => {
  const result = await new AxeBuilder({ page }).include('[data-tree-full-label-demo]').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});
