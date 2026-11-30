import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const url = process.env.WIDGET_UPLOAD_URL ?? '/';

test('独立文件卡片：键盘预览、最新数据、重试与禁用', async ({ page }) => {
  const errors: string[] = [];
  page.on('pageerror', (error) => errors.push(error.message));
  await page.goto(url);
  if (process.env.WIDGET_UPLOAD_URL) await page.waitForLoadState('networkidle');
  const demo = page.locator('.demo-upload-file-card');
  const card = demo.locator('.lotus-upload-file-card');
  await card.scrollIntoViewIfNeeded();
  await expect(card).toHaveAttribute('role', 'group');
  await expect(card).toHaveScreenshot('upload-file-card-default.png');
  const preview = card.locator('.lotus-upload-file-thumbnail');
  await preview.focus();
  await preview.press('Space');
  await expect(demo.locator('output')).toHaveText('预览：项目说明.pdf');
  await card.getByRole('button', { name: /重试/ }).click();
  await expect(card.getByRole('progressbar')).toHaveAttribute('aria-valuenow', '25');
  await demo.getByRole('button', { name: '更新进度', exact: true }).click();
  await expect(card.getByRole('progressbar')).toHaveAttribute('aria-valuenow', '63');
  await expect(card.getByRole('progressbar')).toHaveAccessibleName(/更新后的说明.pdf/);
  await expect(
    card.getByRole('button', { name: '移除 更新后的说明.pdf', exact: true }),
  ).toHaveCount(1);
  await preview.press('Enter');
  await expect(demo.locator('output')).toHaveText('预览：更新后的说明.pdf');
  await demo.getByRole('button', { name: '切换卡片禁用' }).click();
  await expect(preview).toBeDisabled();
  await expect(card.getByRole('button', { name: /移除/ })).toBeDisabled();
  await demo.getByRole('button', { name: '切换卡片禁用' }).click();
  await card.getByRole('button', { name: /移除/ }).click();
  await expect(card).toHaveCount(0);
  await expect(demo.locator('output')).toHaveText('移除：更新后的说明.pdf');
  expect(errors).toEqual([]);
});

test('本地图片：替换释放旧 URL，进度更新复用 URL，卸载释放当前 URL', async ({ page }) => {
  await page.goto(url);
  if (process.env.WIDGET_UPLOAD_URL) await page.waitForLoadState('networkidle');
  const demo = page.locator('.demo-upload-file-card');
  await demo.scrollIntoViewIfNeeded();
  await page.evaluate(() => {
    const created: string[] = [];
    const revoked: string[] = [];
    const create = URL.createObjectURL.bind(URL);
    const revoke = URL.revokeObjectURL.bind(URL);
    Object.assign(window, { fileCardUrls: { created, revoked } });
    URL.createObjectURL = (blob: Blob) => {
      const value = create(blob);
      created.push(value);
      return value;
    };
    URL.revokeObjectURL = (value: string) => {
      revoked.push(value);
      revoke(value);
    };
  });
  const urls = () =>
    page.evaluate(() => (window as any).fileCardUrls as { created: string[]; revoked: string[] });
  await demo.getByRole('button', { name: '替换本地图片' }).click();
  await expect.poll(async () => (await urls()).created.length).toBe(1);
  const first = (await urls()).created[0];
  await demo.getByRole('button', { name: '更新进度', exact: true }).click();
  await expect(demo.getByRole('progressbar')).toHaveAttribute('aria-valuenow', '63');
  expect((await urls()).created).toHaveLength(1);
  await demo.getByRole('button', { name: '替换本地图片' }).click();
  await expect.poll(async () => (await urls()).created.length).toBe(2);
  expect((await urls()).revoked).toContain(first);
  const second = (await urls()).created[1];
  await demo.getByRole('button', { name: '挂载或卸载卡片' }).click();
  await expect.poll(async () => (await urls()).revoked).toContain(second);
});

test('独立图片卡片与 axe 扫描', async ({ page }) => {
  await page.goto(url);
  if (process.env.WIDGET_UPLOAD_URL) await page.waitForLoadState('networkidle');
  const demo = page.locator('.demo-upload-file-card');
  await demo.getByRole('button', { name: '切换图片卡片' }).click();
  const image = demo.locator('.lotus-upload-file-card img');
  await expect(image).toBeVisible();
  expect(await image.evaluate((node) => (node as HTMLImageElement).naturalWidth)).toBeGreaterThan(
    0,
  );
  await demo.getByRole('button', { name: '模拟图片失败' }).click();
  await expect(image).toHaveCount(0);
  await demo.getByRole('button', { name: '切换图片卡片' }).click();
  await expect(image).toBeVisible();
  await expect
    .poll(() => image.evaluate((node) => (node as HTMLImageElement).naturalWidth))
    .toBeGreaterThan(0);
  const results = await new AxeBuilder({ page })
    .include('.demo-upload-file-card')
    .disableRules(['color-contrast'])
    .analyze();
  expect(results.violations).toEqual([]);
});
