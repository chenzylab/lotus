import { expect, test, type Locator, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const url = process.env.FOLLOW_DOC_URL ?? '/';

async function visit(page: Page) {
  await page.goto(url);
  if (process.env.FOLLOW_DOC_URL) await page.waitForLoadState('networkidle');
}

async function setup(page: Page, kind: string, position = 'bottomLeft') {
  const example = page.locator(`[data-follow-kind="${kind}"][data-follow-position="${position}"]`);
  await example.scrollIntoViewIfNeeded();
  await example.getByRole('button', { name: '显示', exact: true }).click();
  const target = example.locator(`.lotus-${kind}-trigger`);
  const popup = page.locator(`.lotus-${kind}`).filter({ hasText: `跟随 ${kind} ${position}` });
  await expect(popup).toBeVisible();
  return { example, target, popup };
}

async function aligned(target: Locator, popup: Locator, position: string) {
  await expect
    .poll(async () => {
      const a = await target.boundingBox();
      const b = await popup.boundingBox();
      if (!a || !b) return Infinity;
      if (position === 'leftTopOver')
        return Math.max(Math.abs(b.x - a.x + 8), Math.abs(b.y - a.y + 8));
      if (position === 'topLeft')
        return Math.max(Math.abs(b.x - a.x), Math.abs(b.y + b.height - a.y + 8));
      return Math.max(Math.abs(b.x - a.x), Math.abs(b.y - a.y - a.height - 8));
    })
    .toBeLessThan(1);
}

async function twoFrames(page: Page) {
  await page.evaluate(
    () =>
      new Promise<void>((resolve) =>
        requestAnimationFrame(() => requestAnimationFrame(() => resolve())),
      ),
  );
}

for (const kind of ['tooltip', 'popover']) {
  for (const position of ['bottomLeft', 'leftTopOver']) {
    test(`${kind} ${position}：嵌套容器及页面滚动保持对齐`, async ({ page }) => {
      await visit(page);
      const { example, target, popup } = await setup(page, kind, position);
      await aligned(target, popup, position);
      const before = (await target.boundingBox())!;
      await example.locator('.demo-follow-inner').evaluate((el) => {
        el.scrollTop = 20;
        el.scrollLeft = 25;
      });
      const after = (await target.boundingBox())!;
      expect(before.x - after.x).toBeCloseTo(25, 0);
      expect(before.y - after.y).toBeCloseTo(20, 0);
      await aligned(target, popup, position);
      await example.locator('.demo-follow-outer').evaluate((el) => {
        el.scrollTop = 15;
      });
      await aligned(target, popup, position);
      await page.evaluate(() => window.scrollBy(0, 30));
      await aligned(target, popup, position);
      await expect(popup).toBeVisible();
    });
  }

  test(`${kind}：窗口 resize 后重新翻转方向`, async ({ page }) => {
    await page.setViewportSize({ width: 1000, height: 800 });
    await visit(page);
    const example = page.locator(`[data-follow-kind="${kind}"][data-follow-position="bottomLeft"]`);
    await example.locator('.demo-follow-target').evaluate((el) =>
      Object.assign((el as HTMLElement).style, {
        position: 'fixed',
        left: '300px',
        top: '640px',
      }),
    );
    const { target, popup } = await setup(page, kind);
    await aligned(target, popup, 'bottomLeft');
    await page.setViewportSize({ width: 1000, height: 690 });
    await aligned(target, popup, 'topLeft');
    await page.setViewportSize({ width: 1000, height: 800 });
    await aligned(target, popup, 'bottomLeft');
  });

  test(`${kind}：合并事件、过滤无关滚动及隐藏卸载清理`, async ({ page }) => {
    await visit(page);
    const { example, target, popup } = await setup(page, kind);
    await aligned(target, popup, 'bottomLeft');
    await twoFrames(page);
    await target.evaluate((node) => {
      const root = node.closest('[data-follow-kind]') as HTMLElement;
      root.dataset.measureCount = '0';
      const measure = node.getBoundingClientRect.bind(node);
      node.getBoundingClientRect = () => {
        root.dataset.measureCount = String(Number(root.dataset.measureCount) + 1);
        return measure();
      };
    });
    await page.evaluate(() => {
      for (let i = 0; i < 10; i++) window.dispatchEvent(new Event('resize'));
    });
    await twoFrames(page);
    await expect(example).toHaveAttribute('data-measure-count', '1');
    await example.evaluate((el) => {
      (el as HTMLElement).dataset.measureCount = '0';
    });
    const unrelated = page
      .locator('[data-follow-position="leftTopOver"] .demo-follow-inner')
      .first();
    await unrelated.evaluate((el) => el.dispatchEvent(new Event('scroll')));
    await twoFrames(page);
    await expect(example).toHaveAttribute('data-measure-count', '0');
    // 同步排入测量并关闭，覆盖尚未执行的帧，而非只检查已经空闲的状态。
    await example.evaluate((el) => {
      window.dispatchEvent(new Event('resize'));
      (el.querySelectorAll('button')[1] as HTMLButtonElement).click();
    });
    await expect(popup).toBeHidden();
    await twoFrames(page);
    await expect(example).toHaveAttribute('data-measure-count', '0');
    await example.getByRole('button', { name: '显示', exact: true }).click();
    await expect(popup).toBeVisible();
    await aligned(target, popup, 'bottomLeft');
    await example.evaluate((el) => {
      (el as HTMLElement).dataset.measureCount = '0';
      window.dispatchEvent(new Event('resize'));
      (el.querySelectorAll('button')[2] as HTMLButtonElement).click();
    });
    await twoFrames(page);
    await page.evaluate(() => window.dispatchEvent(new Event('resize')));
    await twoFrames(page);
    await expect(example).toHaveAttribute('data-measure-count', '0');
    await expect(popup).toHaveCount(0);
    await example.getByRole('button', { name: '重建', exact: true }).click();
    await expect(popup).toBeVisible();
    await aligned(example.locator(`.lotus-${kind}-trigger`), popup, 'bottomLeft');
  });
}

test('定位跟随示例默认视觉与触发区域语义', async ({ page }) => {
  await visit(page);
  const example = page.locator('[data-follow-kind="tooltip"][data-follow-position="bottomLeft"]');
  await example.scrollIntoViewIfNeeded();
  await expect(example).toHaveScreenshot('floating-follow-default.png');
  const result = await new AxeBuilder({ page })
    .include('[data-floating-follow]')
    .disableRules(['color-contrast'])
    .analyze();
  expect(result.violations).toEqual([]);
});
