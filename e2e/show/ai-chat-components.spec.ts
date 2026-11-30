import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const integrationUrl = process.env.AI_DOCS_URL ?? '/?ai-plan';

test('任务步骤：独立展开、键盘切换、状态更新和空数据', async ({ page }) => {
  const errors: string[] = [];
  page.on('pageerror', (error) => errors.push(error.message));
  await page.goto('/');
  const demo = page.locator('.demo-ai-step');
  await demo.scrollIntoViewIfNeeded();
  const headers = demo.locator('.lotus-ai-step');
  await expect(headers).toHaveCount(3);
  await expect(headers.nth(0)).toHaveAttribute('aria-expanded', 'true');
  await expect(demo).toHaveScreenshot('ai-step-default.png', { animations: 'disabled' });
  await headers.nth(0).focus();
  await headers.nth(0).press('Space');
  await expect(headers.nth(0)).toHaveAttribute('aria-expanded', 'false');
  await expect(headers.nth(1)).toHaveAttribute('aria-expanded', 'true');
  await headers.nth(0).press('Enter');
  await expect(headers.nth(0)).toHaveAttribute('aria-expanded', 'true');
  await headers.nth(0).click();
  await demo.getByRole('button', { name: '完成全部步骤' }).click();
  await expect(demo.locator('[data-status="completed"]')).toHaveCount(3);
  await expect(headers.nth(0)).toHaveAttribute('aria-expanded', 'true');
  await demo.getByRole('button', { name: '替换任务步骤' }).click();
  await expect(headers).toHaveCount(1);
  await expect(demo).toContainText('运行类型和交互检查');
  await expect(headers).toHaveAttribute('aria-expanded', 'true');
  await demo.getByRole('button', { name: '清空步骤' }).click();
  await expect(headers).toHaveCount(0);
  expect(errors).toEqual([]);
});

test('聚合引用：logo 溢出、完整回调、键盘、动态配置与语言', async ({ page }) => {
  await page.goto('/');
  const demo = page.locator('.demo-ai-annotation');
  await demo.scrollIntoViewIfNeeded();
  const entry = demo.locator('.lotus-ai-annotation');
  await expect(entry).toHaveAccessibleName('4 篇资料');
  await expect(entry.locator('img')).toHaveCount(2);
  await expect(entry).toContainText('+1');
  await expect(entry).toHaveScreenshot('ai-annotation-default.png');
  await entry.focus();
  await entry.press('Space');
  await expect(demo.locator('output')).toHaveText('1 次点击，收到 4 篇资料');
  await expect(demo.locator('.demo-ai-annotation-preview article')).toHaveCount(4);
  await expect(demo.getByRole('link').first()).toHaveAttribute('href', 'https://example.com/api');
  await entry.press('Enter');
  await expect(demo.locator('output')).toHaveText('2 次点击，收到 4 篇资料');
  await demo.getByRole('button', { name: '追加引用资料' }).click();
  await expect(entry).toHaveAccessibleName('5 篇资料');
  await expect(entry).toContainText('+2');
  await demo.getByRole('button', { name: '切换头像上限' }).click();
  await expect(entry.locator('img')).toHaveCount(1);
  await expect(entry).toContainText('+3');
  await demo.getByRole('button', { name: '切换摘要文案' }).click();
  await expect(entry).toHaveAccessibleName('参考资料');
  await demo.getByRole('button', { name: '切换摘要文案' }).click();
  await demo.getByRole('button', { name: '切换引用语言' }).click();
  await expect(entry).toHaveAccessibleName('5 pieces of information');
  await demo.getByRole('button', { name: '清空引用资料' }).click();
  await expect(entry).toHaveAccessibleName('0 pieces of information');
  await expect(entry.locator('img')).toHaveCount(0);
});

test('自定义推理内容：资料与 Markdown 实时更新且保留折叠选择', async ({ page }) => {
  await page.goto('/');
  const demo = page.locator('.demo-ai-reasoning-annotation');
  await demo.scrollIntoViewIfNeeded();
  const header = demo.locator('.lotus-collapse-header');
  await expect(demo.getByRole('button', { name: '参考资料' })).toBeVisible();
  await expect(demo.locator('strong')).toHaveText('公开资料');
  await header.click();
  await demo.getByRole('button', { name: '更新推理资料' }).click();
  await expect(demo.getByRole('button', { name: '参考资料' })).not.toBeVisible();
  await header.press('Enter');
  await expect(demo).toContainText('已缩小范围，保留最相关的资料。');
  await expect(demo.locator('.lotus-ai-annotation img')).toHaveCount(1);
});

test('暗色引用摘要：包含 +N 的文字通过真实对比度扫描', async ({ page }) => {
  await page.goto('/');
  await page.evaluate(() => {
    document.documentElement.setAttribute('data-theme', 'dark');
    const demo = document.querySelector<HTMLElement>('.demo-ai-annotation')!;
    demo.style.background = 'var(--lotus-color-bg-1)';
  });
  const entry = page.locator('.demo-ai-annotation .lotus-ai-annotation');
  await entry.scrollIntoViewIfNeeded();
  await expect(entry).toContainText('+1');
  const results = await new AxeBuilder({ page })
    .include('.demo-ai-annotation .lotus-ai-annotation')
    .analyze();
  expect(results.violations).toEqual([]);
});

test('无障碍：独立任务与引用摘要 axe', async ({ page }) => {
  await page.goto('/');
  await page.locator('.demo-ai-step').scrollIntoViewIfNeeded();
  const results = await new AxeBuilder({ page })
    .include('.demo-ai-step')
    .include('.demo-ai-annotation')
    .include('.demo-ai-reasoning-annotation')
    .disableRules(['color-contrast'])
    .analyze();
  expect(results.violations).toEqual([]);
});

test('对话集成：自动聚合、过滤、计划渲染与同一消息更新', async ({ page }) => {
  const errors: string[] = [];
  page.on('pageerror', (error) => errors.push(error.message));
  await page.goto(integrationUrl);
  if (process.env.AI_DOCS_URL) await page.waitForLoadState('networkidle');
  const demo = page.locator('.demo-ai-plan');
  await demo.scrollIntoViewIfNeeded();
  await expect(page.getByText('Demo 未找到', { exact: true })).toHaveCount(0);
  const entry = demo.locator('.lotus-ai-annotation');
  await expect(entry).toHaveAccessibleName('4 篇资料');
  await entry.click();
  await expect(demo.locator('output')).toContainText('已选择 4 篇资料');
  await expect(demo.locator('output')).not.toContainText('不在聚合入口显示');
  await expect(demo.locator('.lotus-ai-step')).toContainText('核实公开契约');
  await demo.getByRole('button', { name: '更新对话计划' }).click();
  await expect(entry).toHaveAccessibleName('1 篇资料');
  await expect(demo.locator('.lotus-ai-step')).toContainText('完成实现验证');
  await expect(demo).toContainText('计划已完成');
  await expect(demo.locator('.lotus-ai-step-item')).toHaveAttribute('data-status', 'completed');
  await demo.getByRole('button', { name: '切换嵌套资料' }).click();
  await expect(entry).toHaveAccessibleName('1 篇资料');
  await entry.press('Enter');
  await expect(demo.locator('output')).toContainText('交互说明');
  await expect(demo).toContainText('嵌套流式文本');
  await expect(demo.locator('.lotus-ai-step')).toHaveCount(0);
  await expect(demo.locator('[role="log"]')).toHaveAttribute('aria-live', 'off');
  expect(errors).toEqual([]);
});
