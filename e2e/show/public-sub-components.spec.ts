import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test.describe('公共子组件独立使用', () => {
  test('ConfigureButton 透传动态 disabled/loading、submit 和原生属性', async ({ page }) => {
    await page.goto('/');
    const demo = page.locator('.demo-public-configure');
    const action = demo.getByTestId('public-configure-action');
    await expect(action).toBeDisabled();
    await expect(action).toHaveAttribute('type', 'submit');
    await expect(action).toHaveClass(/lotus-button-theme-outline/);
    await expect(action).toHaveClass(/lotus-button-size-small/);
    await demo.getByRole('button', { name: '切换配置禁用', exact: true }).click();
    await expect(action).toBeEnabled();
    await action.click();
    await expect(demo.getByTestId('public-configure-events')).toHaveText('点击 1 / 提交 1');
    await demo.getByRole('button', { name: '切换配置加载', exact: true }).click();
    await expect(action).toHaveAttribute('aria-busy', 'true');
    await expect(action).toHaveCSS('pointer-events', 'none');
    await action.press('Enter');
    await expect(demo.getByTestId('public-configure-events')).toHaveText('点击 1 / 提交 1');
    await demo.getByRole('button', { name: '切换配置加载', exact: true }).click();
    await expect(action).toBeEnabled();
    await action.press('Enter');
    await expect(demo.getByTestId('public-configure-events')).toHaveText('点击 2 / 提交 2');
  });

  test('Select 和按钮式 Radio 独立使用并更新受控值', async ({ page }) => {
    await page.goto('/');
    const demo = page.locator('.demo-public-configure');
    await demo.getByLabel('独立模型配置', { exact: true }).click();
    await page.getByRole('option', { name: '深度模型', exact: true }).click();
    const radios = demo.getByLabel('独立模式配置', { exact: true });
    await expect(radios).toHaveClass(/lotus-radio-group-buttonType/);
    await radios.getByRole('radio', { name: '快速模式', exact: true }).press('ArrowRight');
    const reasoning = radios.getByRole('radio', { name: '推理模式', exact: true });
    await expect(reasoning).toBeChecked();
    await expect(reasoning).toBeFocused();
    await expect(demo.getByTestId('public-configure-values')).toHaveText('deep / reason');
    await reasoning.press('ArrowRight');
    await expect(radios.getByRole('radio', { name: '快速模式', exact: true })).toBeChecked();
    await expect(demo.getByTestId('public-configure-values')).toHaveText('deep / fast');
  });

  test('MCP 的计数、列表与配置入口跟随容器更新', async ({ page }) => {
    await page.goto('/');
    const demo = page.locator('.demo-public-configure');
    await expect(demo.getByRole('button', { name: 'MCP · 1', exact: true })).toBeVisible();
    await demo.getByRole('button', { name: '添加配置工具', exact: true }).click();
    await demo.getByRole('button', { name: 'MCP · 2', exact: true }).click();
    await expect(page.getByRole('menuitem', { name: '笔记检索', exact: true })).toBeVisible();
    const configure = page.locator('.lotus-ai-input-configure-mcp-panel').getByRole('button', { name: '配置', exact: true });
    await configure.click();
    await expect(demo.getByTestId('public-mcp-events')).toHaveText('配置 1');
    await demo.getByRole('button', { name: '切换配置入口', exact: true }).click();
    await demo.getByRole('button', { name: 'MCP · 2', exact: true }).click();
    await expect(page.getByRole('menuitem', { name: '笔记检索', exact: true })).toBeVisible();
    await expect(configure).toHaveCount(0);
  });

  test('推理块无需对话容器，折叠选择不被状态更新覆盖', async ({ page }) => {
    await page.goto('/');
    const demo = page.locator('.demo-public-reasoning');
    const header = demo.getByRole('button', { name: /思考/ });
    await expect(demo).toContainText('先核对需求，再比较可行方案。');
    await expect(header).toHaveAttribute('aria-expanded', 'true');
    await header.press('Enter');
    await expect(header).toHaveAttribute('aria-expanded', 'false');
    await demo.getByRole('button', { name: '完成独立推理', exact: true }).click();
    await expect(header).toHaveAttribute('aria-expanded', 'false');
    await header.press('Space');
    await expect(header).toHaveAttribute('aria-expanded', 'true');
    await expect(demo).toContainText('核对完成，已选择适合当前需求的方案。');
  });

  test('代码视图可独立渲染并响应切换到 JSON', async ({ page }) => {
    await page.goto('/');
    const demo = page.locator('.demo-public-code-item');
    await expect(demo.locator('code')).toContainText('const ready = true;');
    await demo.getByRole('button', { name: '切换独立代码为 JSON', exact: true }).click();
    await expect(demo.locator('.lotus-json-viewer')).toContainText('source');
    await expect(demo.locator('.lotus-json-viewer')).toContainText('local');
    await expect(demo.locator('.lotus-code-highlight')).toHaveCount(0);
  });

  test('四个 Pin 图标从公共入口渲染为继承颜色的 SVG', async ({ page }) => {
    await page.goto('/');
    for (const name of ['public-pin', 'public-pin-off', 'public-pin-stroked', 'public-pin-off-stroked']) {
      const svg = page.getByTestId(name).locator('svg');
      await expect(svg).toHaveAttribute('viewBox', '0 0 24 24');
      await expect(svg).toHaveAttribute('aria-hidden', 'true');
      await expect(svg.locator('[fill="currentColor"]')).toHaveCount(1);
      await expect(svg).toBeVisible();
    }
  });

  test('公共示例的语义与可访问名称通过 axe 检查', async ({ page }) => {
    await page.goto('/');
    await expect(page.locator('.demo-public-code-item code')).toBeVisible();
    const result = await new AxeBuilder({ page })
      .include('.demo-public-configure')
      .include('.demo-public-reasoning')
      .include('.demo-public-code-item')
      .disableRules(['color-contrast'])
      .analyze();
    expect(result.violations).toEqual([]);
  });
});
