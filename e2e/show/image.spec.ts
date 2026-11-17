import { test, expect, type Page } from '@playwright/test';

const preview = (page: Page) => page.locator('.lotus-image-preview');
const previewImg = (page: Page) => page.locator('.lotus-image-preview-image-img');
const imgWidth = (page: Page) => previewImg(page).evaluate((el) => parseFloat((el as HTMLElement).style.width));

test.describe('Image', () => {
  test('图片加载成功后正确显示，未成功前 placeholder/skeleton 占位', async ({ page }) => {
    await page.goto('/');
    const image = page.getByLabel('基础 Image');
    await expect(image.locator('.lotus-image-img')).toBeVisible();
    await expect(image).toHaveCSS('width', '120px');
    await expect(image).toHaveCSS('height', '120px');
    // opacity 由图片 onLoad 事件异步驱动，外部图片加载时间不确定，用 poll 等待
    await expect.poll(() =>
      image.locator('.lotus-image-img').evaluate((el) => getComputedStyle(el).opacity),
    { timeout: 10000 }).toBe('1');
  });

  test('加载失败时显示错误占位图标', async ({ page }) => {
    await page.goto('/');
    const image = page.getByLabel('加载失败 Image');
    await expect(image.locator('.lotus-image-error')).toBeVisible({ timeout: 5000 });
  });

  test('点击图片打开预览层，Esc 关闭', async ({ page }) => {
    await page.goto('/');
    const image = page.getByLabel('基础 Image');
    await expect.poll(() => image.locator('.lotus-image-img').evaluate((el) => getComputedStyle(el).opacity), { timeout: 10000 }).toBe('1');
    await image.click();
    await expect(preview(page)).toBeVisible();
    await page.keyboard.press('Escape');
    await expect(preview(page)).toHaveCount(0);
  });

  test('点击遮罩（未拖动）关闭；点击底部操作区或拖动超过 5px 不关闭（对齐 Semi handleMouseUp）', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开独立 ImagePreview' }).click();
    await expect(preview(page)).toBeVisible();

    await page.locator('.lotus-image-preview-footer-page').click();
    await expect(preview(page)).toBeVisible();

    await page.mouse.move(100, 300);
    await page.mouse.down();
    await page.mouse.move(130, 300);
    await page.mouse.up();
    await expect(preview(page)).toBeVisible();

    await page.mouse.click(100, 300);
    await expect(preview(page)).toHaveCount(0);
  });

  test('独立 ImagePreview：适应/原始尺寸切换、缩放、旋转、切换都触发对应回调', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开独立 ImagePreview' }).click();
    const dialog = page.getByRole('dialog');
    const log = page.getByTestId('image-preview-log');
    await expect(dialog.locator('.lotus-image-preview-footer-page')).toHaveText('1/3');
    // 800x400 适应 1280x720 视口（四周留 40px）：min(1200/800, 640/400) = 1.5
    await expect.poll(() => imgWidth(page)).toBe(1200);

    await dialog.getByRole('button', { name: '原始尺寸' }).click();
    await expect.poll(() => imgWidth(page)).toBe(800);
    await expect(log).toHaveText('ratio:realSize');
    await expect(dialog.getByRole('button', { name: '适应页面' })).toBeVisible();

    await dialog.getByRole('button', { name: '放大' }).click();
    await expect(log).toHaveText('zoomIn:1.1');
    await expect.poll(() => imgWidth(page)).toBe(880);

    await dialog.getByRole('button', { name: '旋转' }).click();
    await expect(log).toHaveText('rotate:-90');
    await expect.poll(() => previewImg(page).evaluate((el) => (el as HTMLElement).style.transform)).toContain('rotate(-90deg)');
    // 原始尺寸模式下旋转后回到 zoom=1
    await expect.poll(() => imgWidth(page)).toBe(800);

    await dialog.getByRole('button', { name: '下一张' }).last().click();
    await expect(dialog.locator('.lotus-image-preview-footer-page')).toHaveText('2/3');
    await expect(log).toHaveText('change:1');
    // 切换后重置为适应：400x800 → min(1200/400, 640/800) = 0.8
    await expect.poll(() => imgWidth(page)).toBe(320);

    // infinite：从第一张往前到最后一张
    await dialog.getByRole('button', { name: '上一张' }).last().click();
    await dialog.getByRole('button', { name: '上一张' }).last().click();
    await expect(dialog.locator('.lotus-image-preview-footer-page')).toHaveText('3/3');
  });

  test('独立 ImagePreview：自定义标题、Tooltip、禁用下载、操作区自动隐藏', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开独立 ImagePreview' }).click();
    const dialog = page.getByRole('dialog');
    await expect(dialog.locator('.image-preview-custom-header')).toHaveText('自定义标题：独立预览');
    await expect(dialog.getByRole('button', { name: '下载' })).toBeDisabled();

    await dialog.getByRole('button', { name: '放大' }).hover();
    await expect(page.getByRole('tooltip', { name: '放大' })).toBeVisible();

    // 鼠标在图片区域静止超过 viewerVisibleDelay(800ms) 后隐藏操作区，再移动恢复
    await page.mouse.move(640, 360);
    await page.mouse.move(645, 365);
    const header = dialog.locator('.lotus-image-preview-header');
    await expect(header).toHaveClass(/lotus-image-preview-hide/, { timeout: 3000 });
    await page.mouse.move(600, 300);
    await expect(header).not.toHaveClass(/lotus-image-preview-hide/);
  });

  test('Image preview 对象：自定义预览地址、标题与 renderPreviewMenu', async ({ page }) => {
    await page.goto('/');
    const image = page.getByLabel('preview 对象 Image');
    await expect.poll(() => image.locator('.lotus-image-img').evaluate((el) => getComputedStyle(el).opacity)).toBe('1');
    await image.click();
    const dialog = page.getByRole('dialog');
    await expect(dialog.locator('.lotus-image-preview-header-title')).toHaveText('大图标题');
    const menu = dialog.locator('.image-custom-menu');
    // 1600x800 → min(1200/1600, 640/800) = 0.75
    await expect(menu).toContainText('1/1 75%');
    await menu.getByRole('button', { name: '自定义放大' }).click();
    await expect(menu).toContainText('1/1 85%');
    await page.keyboard.press('Escape');
  });

  test('ImagePreview 组：点击任意一张定位到对应下标；非循环时首尾按钮禁用', async ({ page }) => {
    await page.goto('/');
    const second = page.getByLabel('Group 图片二');
    await expect.poll(() => second.locator('.lotus-image-img').evaluate((el) => getComputedStyle(el).opacity), { timeout: 10000 }).toBe('1');
    await second.click();

    const dialog = page.getByRole('dialog');
    const pageInfo = dialog.locator('.lotus-image-preview-footer-page');
    await expect(pageInfo).toHaveText('2/3');

    await dialog.locator('.lotus-image-preview-next').click();
    await expect(pageInfo).toHaveText('3/3');
    await expect(dialog.locator('.lotus-image-preview-next')).toHaveCount(0);
    await expect(dialog.locator('.lotus-image-preview-footer-btn').nth(1)).toBeDisabled();
  });
});
