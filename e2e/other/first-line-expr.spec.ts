import { test, expect } from '@playwright/test';

// 回归防护：@tsrx/ripple 0.2.4 会把控制流块首行的裸 `{expr}` 编译成 JS 语句而不渲染，
// 这些分支曾全部渲染为空（修法是包 `<>{expr}</>`，扫描脚本 scan-bare-expr.mjs）。
test.describe('控制流首行插值', () => {
  test('Steps 自定义 icon、HotKeys render、NavFooter children、Table rowSelection.title 均实际渲染', async ({ page }) => {
    await page.goto('/');
    const root = page.locator('.demo-first-line-expr');
    await expect(root.locator('[aria-label="自定义图标步骤条"] .lotus-steps-item-icon').first().locator('svg')).toHaveCount(1);
    await expect(root.locator('.demo-hotkeys-render')).toHaveText('自定义快捷键渲染');
    await expect(root.locator('.demo-nav-footer-child')).toHaveText('底部自定义内容');
    await expect(root.locator('.demo-row-selection-title')).toHaveText('选择');
  });
});
