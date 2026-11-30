import { expect, test, type Locator, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const positions = ['leftTopOver', 'rightTopOver', 'leftBottomOver', 'rightBottomOver'];
const url = process.env.OVER_DOC_URL ?? '/';

async function visit(page: Page) {
  await page.goto(url);
  if (process.env.OVER_DOC_URL) await page.waitForLoadState('networkidle');
  await page.locator('[data-over-demo]').scrollIntoViewIfNeeded();
}

// 移动真实示例中的目标，稳定覆盖中部与视口边缘的布局，不创建替代测试页面。
async function pin(target: Locator, left: number, top: number, compact = false) {
  await target.evaluate(
    (el, options) => {
      const node = el as HTMLElement;
      Object.assign(node.style, {
        position: 'fixed',
        left: `${options.left}px`,
        top: `${options.top}px`,
        zIndex: '1000',
      });
      if (options.compact) {
        Object.assign(node.style, { width: '100px', height: '32px' });
        const button = node.querySelector('button');
        if (button)
          Object.assign(button.style, { width: '100%', height: '32px', overflow: 'hidden' });
      }
    },
    { left, top, compact },
  );
}

async function aligned(target: Locator, popup: Locator, position: string, spacing: number) {
  await expect(popup).toBeVisible();
  await expect
    .poll(async () => {
      const a = await target.boundingBox();
      const b = await popup.boundingBox();
      if (!a || !b) return Infinity;
      const dx = position.startsWith('left')
        ? b.x - a.x + spacing
        : b.x + b.width - a.x - a.width - spacing;
      const dy = position.includes('Top')
        ? b.y - a.y + spacing
        : b.y + b.height - a.y - a.height - spacing;
      return Math.max(Math.abs(dx), Math.abs(dy));
    })
    .toBeLessThan(1);
  await expect(popup.locator('[class*="-arrow"]')).toHaveCount(0);
}

for (const kind of ['tooltip', 'popover'] as const) {
  for (const position of positions) {
    test(`${kind} ${position}：真实四角坐标及键盘关闭`, async ({ page }) => {
      await visit(page);
      const button = page
        .locator(`[data-over-kind="${kind}"]`)
        .getByRole('button', {
          name: `${kind === 'tooltip' ? 'Tooltip' : 'Popover'} ${position}`,
          exact: true,
        });
      const target = button.locator('..');
      await pin(target, 500, 300);
      if (kind === 'tooltip') await button.focus();
      else await button.click();
      const popup = page
        .locator(`.lotus-${kind}`)
        .filter({ hasText: `${kind === 'tooltip' ? 'Tooltip' : 'Popover'} ${position}：` });
      await aligned(target, popup, position, kind === 'tooltip' ? 8 : 12);
      if (kind === 'tooltip') {
        await expect(button).toHaveAttribute(
          'aria-describedby',
          (await popup.getAttribute('id')) ?? '',
        );
        const origin = await popup.evaluate((el) =>
          getComputedStyle(el).transformOrigin.split(' ').map(parseFloat),
        );
        const box = (await popup.boundingBox())!;
        expect(origin[0]).toBeCloseTo(position.startsWith('left') ? 0 : box.width, 0);
        expect(origin[1]).toBeCloseTo(position.includes('Top') ? 0 : box.height, 0);
      }
      await button.press('Escape');
      await expect(popup).toHaveCount(0);
      await expect(button).toBeFocused();
    });
  }

  test(`${kind} Over：右下边缘同时翻转两个轴`, async ({ page }) => {
    await page.setViewportSize({ width: 1000, height: 800 });
    await visit(page);
    const button = page
      .locator(`[data-over-kind="${kind}"]`)
      .getByRole('button', {
        name: `${kind === 'tooltip' ? 'Tooltip' : 'Popover'} leftTopOver`,
        exact: true,
      });
    const target = button.locator('..');
    await pin(target, 850, 750, true);
    if (kind === 'tooltip') await button.focus();
    else await button.click();
    const popup = page
      .locator(`.lotus-${kind}`)
      .filter({ hasText: `${kind === 'tooltip' ? 'Tooltip' : 'Popover'} leftTopOver：` });
    try {
      await aligned(target, popup, 'rightBottomOver', kind === 'tooltip' ? 8 : 12);
    } catch (error) {
      console.log({
        kind,
        target: await target.boundingBox(),
        popup: await popup.boundingBox(),
        viewport: await page.evaluate(() => [innerWidth, innerHeight]),
        style: await popup.getAttribute('style'),
      });
      throw error;
    }
    const box = (await popup.boundingBox())!;
    expect(box.x).toBeGreaterThanOrEqual(0);
    expect(box.y).toBeGreaterThanOrEqual(0);
    expect(box.x + box.width).toBeLessThanOrEqual(1000);
    expect(box.y + box.height).toBeLessThanOrEqual(800);
    if (kind === 'popover') {
      await popup.click();
      await expect(popup).toHaveCount(0);
      await expect(button).toBeFocused();
    }
  });
}

for (const position of positions) {
  test(`UserGuide ${position}：共享定位与结束操作`, async ({ page }) => {
    await visit(page);
    const target = page.locator('.demo-over-target');
    await pin(target, 500, 300);
    await page.getByRole('button', { name: `引导 ${position}`, exact: true }).click();
    const popup = page.getByRole('dialog', { name: 'Over 引导', exact: true });
    await aligned(target, popup, position, 8);
    await popup.getByRole('button', { name: '完成', exact: true }).click();
    await expect(popup).toHaveCount(0);
  });
}

test('UserGuide Over：边缘翻转、窗口变化和 Esc 结束', async ({ page }) => {
  await page.setViewportSize({ width: 1000, height: 800 });
  await visit(page);
  const target = page.locator('.demo-over-target');
  await pin(target, 850, 730, true);
  await page.getByRole('button', { name: '引导 leftTopOver', exact: true }).click();
  const popup = page.getByRole('dialog', { name: 'Over 引导', exact: true });
  await aligned(target, popup, 'rightBottomOver', 8);
  await page.setViewportSize({ width: 1600, height: 1100 });
  await aligned(target, popup, 'leftTopOver', 8);
  await page.keyboard.press('Escape');
  await expect(popup).toHaveCount(0);
});

test('Over 默认视觉与语义扫描', async ({ page }) => {
  await visit(page);
  const button = page
    .locator('[data-over-kind="popover"]')
    .getByRole('button', { name: 'Popover leftTopOver', exact: true });
  const target = button.locator('..');
  await pin(target, 500, 300);
  await button.click();
  const popup = page.locator('.lotus-popover').filter({ hasText: 'Popover leftTopOver：' });
  await aligned(target, popup, 'leftTopOver', 12);
  await expect(popup).toHaveScreenshot('popover-over-default.png');
  // 延用项目当前对比度例外；不把此扫描宣称为调色板验收。
  const results = await new AxeBuilder({ page })
    .include('[data-over-demo]')
    .disableRules(['color-contrast'])
    .analyze();
  expect(results.violations).toEqual([]);
});
