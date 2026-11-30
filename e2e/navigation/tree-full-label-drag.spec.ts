import { test, expect, type Page, type Locator } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.TREE_FULL_LABEL_DRAG_DOC_URL;
const errors = new WeakMap<Page, string[]>();
test.beforeEach(async ({ page }) => {
  const messages: string[] = [];
  errors.set(page, messages);
  page.on('pageerror', error => messages.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});
test.afterEach(async ({ page }) => { expect(errors.get(page)).toEqual([]); });

function row(demo: Locator, name: string) {
  return demo.getByRole('treeitem', { name, exact: true });
}

async function dragWithPointer(page: Page, source: Locator, target: Locator) {
  await source.scrollIntoViewIfNeeded();
  const from = await source.boundingBox();
  const to = await target.boundingBox();
  expect(from).not.toBeNull();
  expect(to).not.toBeNull();
  await page.mouse.move(from!.x + from!.width / 2, from!.y + from!.height / 2);
  await page.mouse.down();
  await page.mouse.move(to!.x + to!.width / 2, to!.y + to!.height / 2, { steps: 12 });
  await page.mouse.move(to!.x + to!.width / 2 + 1, to!.y + to!.height / 2);
}

for (const mode of ['custom', 'virtual']) {
  test(`${mode} 自定义行无需手工事件即可用真实鼠标拖拽，悬停展开并清理状态`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label-drag="${mode}"]`);
    const source = row(demo, '拖动源');
    const target = row(demo, '放置目标');
    await expect(source.locator('..')).toHaveAttribute('draggable', 'true');
    await source.evaluate(element => { element.setAttribute('data-retained', 'true'); });
    await dragWithPointer(page, source, target);
    await expect(source).toHaveClass(/lotus-tree-node-dragging/);
    await expect(target).toHaveClass(/lotus-tree-node-drag-over/);
    await expect(target).toHaveAttribute('aria-expanded', 'true');
    await expect(row(demo, '目标后代')).toBeVisible();
    await page.mouse.up();
    await expect(demo.locator('[data-drag-events]')).toContainText('start:source');
    await expect(demo.locator('[data-drag-events]')).toContainText('drop:target');
    await expect(demo.locator('[data-drag-events]')).toContainText('end:source');
    await expect(source).not.toHaveClass(/lotus-tree-node-dragging/);
    await expect(target).not.toHaveClass(/lotus-tree-node-drag-over/);
    await expect(source).toHaveAttribute('data-retained', 'true');
    const result = JSON.parse((await demo.locator('[data-drag-result]').textContent())!);
    expect(result).toMatchObject({ source: 'source', target: 'target', position: 0, gap: false, sourceIdentity: true, targetIdentity: true });
    expect(result.keys).toEqual(['source', 'source-child']);
  });

  for (const position of [-1, 0, 1]) {
    test(`${mode} 自定义行按真实宿主矩形计算落点 ${position}`, async ({ page }) => {
      const demo = page.locator(`[data-tree-full-label-drag="${mode}"]`);
      const source = row(demo, '拖动源').locator('..');
      const target = row(demo, '放置目标').locator('..');
      const dataTransfer = await page.evaluateHandle(() => new DataTransfer());
      await target.scrollIntoViewIfNeeded();
      const rect = await target.boundingBox();
      expect(rect).not.toBeNull();
      expect(rect!.height).toBeGreaterThan(0);
      const clientY = rect!.y + rect!.height * (position === -1 ? 0.1 : position === 1 ? 0.9 : 0.5);
      await source.dispatchEvent('dragstart', { dataTransfer });
      await target.dispatchEvent('dragenter', { dataTransfer, clientY });
      await target.dispatchEvent('dragover', { dataTransfer, clientY });
      await target.dispatchEvent('drop', { dataTransfer, clientY });
      await source.dispatchEvent('dragend', { dataTransfer });
      const result = JSON.parse((await demo.locator('[data-drag-result]').textContent())!);
      expect(result).toMatchObject({ source: 'source', target: 'target', position, gap: position !== 0, sourceIdentity: true, targetIdentity: true });
      await expect(demo.locator('.lotus-tree-node-dragging, .lotus-tree-node-drag-over')).toHaveCount(0);
    });
  }
}

for (const mode of ['disabled', 'off']) {
  test(`${mode} 自定义行不能用真实鼠标启动拖拽`, async ({ page }) => {
    const demo = page.locator(`[data-tree-full-label-drag="${mode}"]`);
    const source = row(demo, '拖动源');
    await expect(source.locator('..')).not.toHaveAttribute('draggable', 'true');
    await dragWithPointer(page, source, row(demo, '放置目标'));
    await page.mouse.up();
    await expect(demo.locator('[data-drag-events]')).toHaveText('暂无事件');
    await expect(demo.locator('[data-drag-result]')).toHaveText('尚未放置');
  });
}

test('同 key 数据替换后拖拽回调使用最新原始对象', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label-drag="custom"]');
  await demo.getByRole('button', { name: '更新源数据' }).click();
  const source = row(demo, '拖动源新版');
  await dragWithPointer(page, source, row(demo, '放置目标'));
  await page.mouse.up();
  const result = JSON.parse((await demo.locator('[data-drag-result]').textContent())!);
  expect(result).toMatchObject({ sourceLabel: '拖动源新版', sourceIdentity: true, targetIdentity: true });
});

test('自定义行拒绝放入自身后代', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label-drag="custom"]');
  await dragWithPointer(page, row(demo, '拖动源'), row(demo, '源后代'));
  await page.mouse.up();
  await expect(demo.locator('[data-drag-events]')).toContainText('start:source');
  await expect(demo.locator('[data-drag-events]')).toContainText('end:source');
  await expect(demo.locator('[data-drag-result]')).toHaveText('尚未放置');
  await expect(demo.locator('.lotus-tree-node-dragging')).toHaveCount(0);
});

test('自定义行拖拽示例区域 axe', async ({ page }) => {
  const result = await new AxeBuilder({ page }).include('[data-tree-full-label-drag-demo]').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

test('自定义行拖拽悬停视觉基线', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label-drag="custom"]');
  await dragWithPointer(page, row(demo, '拖动源'), row(demo, '放置目标'));
  await expect(row(demo, '放置目标')).toHaveClass(/lotus-tree-node-drag-over/);
  await expect(demo.getByRole('tree')).toHaveScreenshot('tree-full-label-drag-active.png', { animations: 'disabled' });
  await page.mouse.up();
});

test('自定义行拖拽默认视觉基线', async ({ page }) => {
  const demo = page.locator('[data-tree-full-label-drag="custom"]');
  await demo.scrollIntoViewIfNeeded();
  await expect(demo).toHaveScreenshot('tree-full-label-drag-default.png', { animations: 'disabled' });
});
