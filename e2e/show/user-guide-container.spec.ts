import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const url = process.env.USER_GUIDE_DOC_URL ?? '/';

async function visit(page: Page) {
  await page.goto(url);
  if (process.env.USER_GUIDE_DOC_URL) await page.waitForLoadState('networkidle');
}

async function open(page: Page, name: string) {
  await visit(page);
  await page.getByLabel('引导滚动区域').evaluate((node) => {
    node.scrollTop = 200;
  });
  await page.getByRole('button', { name, exact: true }).click();
  await expect(page.getByRole('dialog', { name: '容器 UserGuide', exact: true })).toBeVisible();
  if (name !== '使用容器弹窗引导') {
    await expect
      .poll(() =>
        page.evaluate(() => {
          const viewport = document.querySelector('.demo-guide-scroller')!.getBoundingClientRect();
          const target = document.querySelector('.demo-guide-first')!.getBoundingClientRect();
          return target.top >= viewport.top && target.bottom <= viewport.bottom;
        }),
      )
      .toBe(true);
  }
}

async function expectAligned(page: Page, targetName: string) {
  await expect
    .poll(async () =>
      page.evaluate((name) => {
        const target = [...document.querySelectorAll('button')].find(
          (node) => node.textContent === name,
        )!;
        const targetRect = target.getBoundingClientRect();
        const svg = document.querySelector('.lotus-user-guide-spotlight')!;
        const hole = svg.querySelector('rect[fill="black"]')!;
        const origin = svg.getBoundingClientRect();
        const cardNode = document.querySelector('.lotus-user-guide-card')!;
        const card = cardNode.getBoundingClientRect();
        const direction = cardNode
          .querySelector('.lotus-user-guide-arrow')!
          .className.split(' ')
          .find((value) => value.startsWith('lotus-user-guide-arrow-'))!
          .slice('lotus-user-guide-arrow-'.length);
        const expectedLeft = direction.endsWith('Left')
          ? targetRect.left - 5
          : direction.endsWith('Right')
            ? targetRect.right + 5 - card.width
            : targetRect.left + targetRect.width / 2 - card.width / 2;
        const expectedTop = direction.startsWith('top')
          ? targetRect.top - 13 - card.height
          : targetRect.bottom + 13;
        return {
          left: Math.round(origin.left + Number(hole.getAttribute('x')) - targetRect.left + 5) + 0,
          top: Math.round(origin.top + Number(hole.getAttribute('y')) - targetRect.top + 5) + 0,
          width: Math.round(Number(hole.getAttribute('width')) - targetRect.width - 10) + 0,
          cardCenter: Math.round(card.left - expectedLeft) + 0,
          cardTop: Math.round(card.top - expectedTop) + 0,
        };
      }, targetName),
    )
    .toEqual({ left: 0, top: 0, width: 0, cardCenter: 0, cardTop: 0 });
}

for (const [name, explicit] of [
  ['使用全局容器引导', false],
  ['使用显式容器引导', true],
] as const) {
  test(`${name}：平移容器、滚动和 resize 跟随，换步遮罩与文案`, async ({ page }) => {
    await open(page, name);
    const dialog = page.getByRole('dialog', { name: '容器 UserGuide', exact: true });
    const host = page.locator(explicit ? '.demo-guide-explicit-host' : '.demo-guide-frame');
    await expect(host.locator('.lotus-user-guide-portal')).toHaveCount(1);
    await expect(dialog).toHaveClass(/theme-primary/);
    await expect(page.locator('.lotus-user-guide-spotlight-fill')).toHaveCount(0);
    await expect
      .poll(() => page.evaluate(() => document.body.style.overflow))
      .toBe(explicit ? '' : 'hidden');
    await expectAligned(page, '容器中的目标一');
    if (explicit) {
      await page.evaluate(() => window.scrollBy(0, 70));
      await expectAligned(page, '容器中的目标一');
    }
    const scroller = page.getByLabel('引导滚动区域');
    await scroller.evaluate((node) => {
      node.scrollTop = 40;
    });
    await expectAligned(page, '容器中的目标一');
    await page.setViewportSize({ width: 1100, height: 850 });
    await expectAligned(page, '容器中的目标一');
    // 目标离开视口后，滚动监听不能重新 scrollIntoView 把用户拉回。
    await scroller.evaluate((node) => {
      node.scrollTop = 650;
    });
    await expectAligned(page, '容器中的目标一');
    await expect(scroller).toHaveJSProperty('scrollTop', 650);
    await scroller.evaluate((node) => {
      node.scrollTop = 0;
    });
    await expectAligned(page, '容器中的目标一');
    await page.keyboard.press('ArrowRight');
    await expect(dialog).toContainText('滚动容器中的第二步');
    await expect(page.locator('.lotus-user-guide-spotlight-fill')).toHaveCount(1);
    await expect.poll(() => scroller.evaluate((node) => node.scrollTop)).toBeGreaterThan(0);
    await expectAligned(page, '容器中的目标二');
    const target = page.getByRole('button', { name: '容器中的目标二', exact: true });
    await target.evaluate((node) => {
      node.addEventListener('click', () => node.setAttribute('data-guide-clicked', 'true'), {
        once: true,
      });
    });
    await expect
      .poll(() =>
        target.evaluate((node) => {
          const rect = node.getBoundingClientRect();
          return (
            document.elementFromPoint(rect.left + rect.width / 2, rect.top + rect.height / 2) ===
            node
          );
        }),
      )
      .toBe(true);
    await target.click();
    await expect(target).toHaveAttribute('data-guide-clicked', 'true');
    await dialog.getByRole('button', { name: '结束容器引导', exact: true }).click();
    await expect(dialog).toBeHidden();
    await expect.poll(() => page.evaluate(() => document.body.style.overflow)).toBe('');
  });
}

test('modal 显式容器与步骤级 mask 响应式切换', async ({ page }) => {
  await open(page, '使用容器弹窗引导');
  const host = page.locator('.demo-guide-explicit-host');
  const dialog = page.getByRole('dialog', { name: '容器 UserGuide', exact: true });
  await expect(host.locator('.lotus-modal-wrapper')).toHaveCount(1);
  await expect(host.locator('.lotus-modal-mask')).toHaveCount(0);
  await expect(dialog).toHaveClass(/demo-guide-step-one/);
  await dialog.getByRole('button', { name: '继续容器引导', exact: true }).click();
  await expect(host.locator('.lotus-modal-mask')).toHaveCount(1);
  await expect(dialog).toHaveClass(/demo-guide-step-two/);
  await dialog.getByRole('button', { name: '结束容器引导', exact: true }).click();
  await expect(dialog).toBeHidden();
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).toBe('');
});

test('自定义按钮接管推进、完成文案优先、隐藏与卸载恢复原始 body 样式', async ({ page }) => {
  await visit(page);
  await page.evaluate(() => {
    document.body.style.overflow = 'auto';
    document.body.style.paddingRight = '7px';
  });
  const button = page.getByRole('button', { name: '打开生命周期引导', exact: true });
  await button.click();
  const dialog = page.getByRole('dialog', { name: '生命周期 UserGuide', exact: true });
  await expect(dialog).toBeVisible();
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).toBe('hidden');
  await dialog.getByRole('button', { name: '业务接管下一步', exact: true }).click();
  await expect(page.locator('.demo-guide-lifecycle-log')).toContainText('业务点击，未自动推进');
  await expect(dialog).toContainText('自定义推进');
  await page.keyboard.press('ArrowRight');
  await expect(dialog.getByRole('button', { name: '业务完成', exact: true })).toBeVisible();
  await dialog.getByRole('button', { name: '上一步', exact: true }).click();
  await expect(dialog).toContainText('完成文案优先');
  await expect(page.locator('.demo-guide-lifecycle-log')).toContainText('业务点击，未自动回退');
  await page.getByRole('button', { name: '关闭生命周期引导', exact: true }).click();
  await expect(dialog).toBeHidden();
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).toBe('auto');
  await button.click();
  await expect(dialog).toBeVisible();
  await page.getByRole('button', { name: '卸载生命周期引导', exact: true }).click();
  await expect(dialog).toBeHidden();
  await expect
    .poll(() =>
      page.evaluate(() => [document.body.style.overflow, document.body.style.paddingRight]),
    )
    .toEqual(['auto', '7px']);
});

test('引导与 Modal 共用锁，关闭任意一方不提前解锁', async ({ page }) => {
  await visit(page);
  await page.getByRole('button', { name: '打开生命周期引导', exact: true }).click();
  await page.getByRole('button', { name: '叠加普通弹窗', exact: true }).click();
  const modal = page.getByRole('dialog', { name: '叠加的普通弹窗', exact: true });
  await expect(modal).toBeVisible();
  await modal.getByRole('button', { name: '在弹窗中关闭引导', exact: true }).click();
  await expect(page.getByRole('dialog', { name: '生命周期 UserGuide', exact: true })).toBeHidden();
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).toBe('hidden');
  await modal.getByRole('button', { name: '确定', exact: true }).click();
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).toBe('');
  // 反向关闭顺序：Modal 先关闭，引导仍应持有锁。
  await page.getByRole('button', { name: '打开生命周期引导', exact: true }).click();
  await page.getByRole('button', { name: '叠加普通弹窗', exact: true }).click();
  await modal.getByRole('button', { name: '确定', exact: true }).click();
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).toBe('hidden');
  await page.getByRole('button', { name: '卸载生命周期引导', exact: true }).click();
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).toBe('');
});

test('动态替换和清空步骤、全局 mask 容器更新', async ({ page }) => {
  await visit(page);
  await page.getByRole('button', { name: '打开生命周期引导', exact: true }).click();
  const dialog = page.getByRole('dialog', { name: '生命周期 UserGuide', exact: true });
  await expect(dialog).toContainText('自定义推进');
  await page.getByRole('button', { name: '替换生命周期步骤', exact: true }).click();
  await expect(dialog).toContainText('自定义推进（已更新）');
  await page.getByRole('button', { name: '清空生命周期步骤', exact: true }).click();
  await expect(dialog).toBeHidden();
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).toBe('');
  await page.getByRole('button', { name: '恢复生命周期步骤', exact: true }).click();
  await expect(dialog).toBeVisible();
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).toBe('hidden');
  await page.getByRole('button', { name: '切换生命周期遮罩', exact: true }).click();
  await expect(page.locator('.lotus-user-guide-spotlight-fill')).toHaveCount(1);
  await page.keyboard.press('Escape');
  await expect(dialog).toBeHidden();
  await expect.poll(() => page.evaluate(() => document.body.style.overflow)).toBe('');
});

test('容器卡片默认视觉与 axe', async ({ page }) => {
  await open(page, '使用全局容器引导');
  await expectAligned(page, '容器中的目标一');
  const dialog = page.getByRole('dialog', { name: '容器 UserGuide', exact: true });
  // 实际定位已在上方断言；截图固定原点，避免长页面亚像素位置影响圆角边缘取样。
  await expect(dialog).toHaveScreenshot('user-guide-container-default.png', {
    style:
      '.lotus-user-guide-card { left: 0 !important; top: 0 !important; transform: none !important; }',
  });
  const result = await new AxeBuilder({ page })
    .include('[aria-label="容器 UserGuide"]')
    .disableRules(['color-contrast'])
    .analyze();
  expect(result.violations).toEqual([]);
});
