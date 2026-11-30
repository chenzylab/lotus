import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test.use({ viewport: { width: 1000, height: 800 } });
const demo = (page: Page) => page.locator('[data-calendar-boundary]');
const columns = (page: Page) => demo(page).locator('.lotus-calendar-day-col');
const events = (page: Page) => demo(page).locator('.lotus-calendar-day-events .lotus-calendar-event');

async function visit(page: Page) {
  await page.goto(process.env.CALENDAR_BOUNDARY_DOC_URL ?? '/');
  if (process.env.CALENDAR_BOUNDARY_DOC_URL) await page.waitForLoadState('networkidle');
  await expect(demo(page)).toBeVisible();
  await demo(page).scrollIntoViewIfNeeded();
}

test('缺端点只出现在已有端点当天，显式跨日对照仍占两天', async ({ page }) => {
  await visit(page);
  await expect(demo(page).locator('.lotus-calendar-week-header-cell')).toHaveText(['2025-12-31', '2026-01-01', '2026-01-02']);
  await expect(events(page)).toHaveCount(4);
  await expect(columns(page).nth(0).locator('.lotus-calendar-event')).toHaveCount(0);
  await expect(columns(page).nth(1).getByText('日初事件（00:00:00–00:30:00）', { exact: true })).toBeVisible();
  await expect(columns(page).nth(1).getByText('日末事件（23:30:00–23:59:59）', { exact: true })).toHaveCount(1);
  await expect(columns(page).nth(2).locator('.lotus-calendar-event')).toHaveText(['显式跨日对照（00:00:00–00:30:00）']);
  await expect(events(page).filter({ hasText: '显式跨日对照' })).toHaveCount(2);
});

test('端点动态补齐后允许跨日，恢复缺失端点会清除相邻日期副本', async ({ page }) => {
  await visit(page);
  await demo(page).getByRole('button', { name: '显式补齐跨日端点', exact: true }).click();
  await expect(events(page)).toHaveCount(6);
  await expect(columns(page).nth(0).locator('.lotus-calendar-event')).toHaveText(['日初事件（23:30:00–23:59:59）']);
  await expect(columns(page).nth(2).locator('.lotus-calendar-event')).toHaveText(['日末事件（00:00:00–00:30:00）', '显式跨日对照（00:00:00–00:30:00）']);
  await expect(demo(page).getByRole('status')).toHaveText('两个端点均已显式提供，允许跨日');
  await demo(page).getByRole('button', { name: '恢复自动补全', exact: true }).click();
  await expect(events(page)).toHaveCount(4);
  await expect(columns(page).nth(0).locator('.lotus-calendar-event')).toHaveCount(0);
  await expect(columns(page).nth(2).locator('.lotus-calendar-event')).toHaveText(['显式跨日对照（00:00:00–00:30:00）']);
});

test('键盘查看日初/日末，补全后的真实几何位于当天时间网格内', async ({ page }) => {
  await visit(page);
  const body = demo(page).locator('.lotus-calendar-week-body');
  const early = columns(page).nth(1).getByText('日初事件（00:00:00–00:30:00）', { exact: true });
  const late = columns(page).nth(1).getByText('日末事件（23:30:00–23:59:59）', { exact: true });
  await expect(early).toBeVisible();
  const end = demo(page).getByRole('button', { name: '查看日末', exact: true });
  await end.focus();
  await end.press('Enter');
  await expect.poll(() => body.evaluate((node) => node.scrollTop)).toBeGreaterThan(0);
  await expect(late).toBeInViewport();
  const colBox = (await columns(page).nth(1).boundingBox())!;
  const firstCell = (await columns(page).nth(1).locator('.lotus-calendar-day-col-cell').first().boundingBox())!;
  const lastCell = (await columns(page).nth(1).locator('.lotus-calendar-day-col-cell').last().boundingBox())!;
  expect(Math.abs(colBox.height - (lastCell.y + lastCell.height - firstCell.y))).toBeLessThan(1);
  const lateBox = (await late.boundingBox())!;
  expect(Math.abs(lateBox.y - colBox.y - colBox.height * 23.5 / 24)).toBeLessThan(1);
  expect(lateBox.y + lateBox.height).toBeLessThanOrEqual(colBox.y + colBox.height + 1);
  const start = demo(page).getByRole('button', { name: '查看日初', exact: true });
  await start.focus();
  await start.press('Space');
  await expect.poll(() => body.evaluate((node) => node.scrollTop)).toBe(0);
  await expect(early).toBeInViewport();
  const earlyBox = (await early.boundingBox())!;
  const restoredCol = (await columns(page).nth(1).boundingBox())!;
  expect(Math.abs(earlyBox.y - restoredCol.y)).toBeLessThan(1);
});

test('日界示例默认视觉基线与区域语义扫描', async ({ page }) => {
  await visit(page);
  await expect(demo(page)).toHaveScreenshot('calendar-day-boundary-default.png');
  const results = await new AxeBuilder({ page }).include('[data-calendar-boundary]').disableRules(['color-contrast']).analyze();
  expect(results.violations).toEqual([]);
});
