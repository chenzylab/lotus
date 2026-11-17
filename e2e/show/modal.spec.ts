import { test, expect } from '@playwright/test';

test.describe('Modal', () => {
  test('基础用法：点击触发按钮打开，点击确定后关闭并触发 afterClose', async ({ page }) => {
    await page.goto('/');
    const modal = page.getByLabel('基础 Modal');
    await expect(modal).toBeHidden();

    await page.getByRole('button', { name: '打开基础 Modal' }).click();
    await expect(modal).toBeVisible();
    await expect(modal).toHaveCSS('width', '448px');
    await expect(modal.getByText('这是 Modal 的内容区域。')).toBeVisible();

    await modal.getByRole('button', { name: '确定' }).click();
    await expect(modal).toBeHidden();
    await expect(page.getByText(/afterClose 触发于/)).toBeVisible();
  });

  test('body 滚动锁定：打开时锁定，关闭后恢复（回归防护：此前 Modal 完全没有接入 body 滚动锁定，背景内容在 Modal 打开期间仍可滚动）', async ({ page }) => {
    await page.goto('/');
    const bodyOverflow = () => page.evaluate(() => document.body.style.overflow);
    await expect.poll(bodyOverflow).not.toBe('hidden');

    await page.getByRole('button', { name: '打开基础 Modal' }).click();
    const modal = page.getByLabel('基础 Modal');
    await expect(modal).toBeVisible();
    await expect.poll(bodyOverflow).toBe('hidden');

    await modal.getByRole('button', { name: '确定' }).click();
    await expect(modal).toBeHidden();
    await expect.poll(bodyOverflow).not.toBe('hidden');
  });

  test('点击遮罩空白区域关闭，点击内容区域不会误触发关闭', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开基础 Modal' }).click();
    const modal = page.getByLabel('基础 Modal');
    await expect(modal).toBeVisible();

    await modal.getByText('这是 Modal 的内容区域。').click();
    await expect(modal).toBeVisible();

    await page.mouse.click(20, 20);
    await expect(modal).toBeHidden();
  });

  test('按 ESC 关闭', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开受控 Modal（居中，可按 ESC 关闭）' }).click();
    const modal = page.getByLabel('受控居中 Modal');
    await expect(modal).toBeVisible();

    await page.keyboard.press('Escape');
    await expect(modal).toBeHidden();
  });

  test('自定义 footer 覆盖默认的确定/取消按钮', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开自定义 footer Modal' }).click();
    const modal = page.getByLabel('自定义 footer Modal');
    await expect(modal).toBeVisible();
    await expect(modal.getByRole('button', { name: '我知道了' })).toBeVisible();
    await expect(modal.getByRole('button', { name: '取消' })).toHaveCount(0);

    await modal.getByRole('button', { name: '我知道了' }).click();
    await expect(modal).toBeHidden();
  });

  test('onOk 返回 Promise 时按钮进入 loading 态，resolve 后自动关闭', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开异步 Modal' }).click();
    const modal = page.getByLabel('异步 Modal');
    await expect(modal).toBeVisible();

    const okButton = modal.getByRole('button', { name: '确定' });
    await okButton.click();
    await expect(okButton).toHaveClass(/lotus-button-loading/);
    await expect(modal).toBeHidden({ timeout: 2000 });
  });

  test('fullScreen 模式下内容铺满视口', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开全屏 Modal' }).click();
    const modal = page.getByLabel('全屏 Modal');
    await expect(modal).toBeVisible();
    await expect(modal).toHaveClass(/lotus-modal-fullscreen/);

    await modal.getByRole('button', { name: '确定' }).click();
    await expect(modal).toBeHidden();
  });

  test('closable=false 时无关闭按钮，maskClosable=false 时点击遮罩不关闭', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: /打开 large Modal/ }).click();
    const modal = page.getByLabel('large 无遮罩关闭 Modal');
    await expect(modal).toBeVisible();
    await expect(modal.locator('.lotus-modal-close')).toHaveCount(0);

    await page.mouse.click(20, 20);
    await expect(modal).toBeVisible();

    await modal.getByRole('button', { name: '取消' }).click();
    await expect(modal).toBeHidden();
  });

  test('无障碍：打开后焦点移入对话框，Tab 键在内部循环，关闭后焦点归还触发按钮', async ({ page }) => {
    await page.goto('/');
    const openBtn = page.getByRole('button', { name: '打开基础 Modal' });
    await openBtn.focus();
    await openBtn.click();

    const modal = page.getByLabel('基础 Modal');
    await expect(modal).toBeVisible();
    await expect(modal.evaluate((el) => el.contains(document.activeElement))).resolves.toBe(true);

    for (let i = 0; i < 6; i++) await page.keyboard.press('Tab');
    await expect(modal.evaluate((el) => el.contains(document.activeElement))).resolves.toBe(true);

    await modal.getByRole('button', { name: '确定' }).click();
    await expect(modal).toBeHidden();
    await expect(openBtn).toBeFocused();
  });

  test('icon/closeIcon/footerFill：标题旁自定义图标、自定义关闭图标、底部按钮撑满宽度（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开 icon/closeIcon/footerFill Modal' }).click();
    const modal = page.getByLabel('icon closeIcon footerFill Modal');
    await expect(modal).toBeVisible();
    await expect(modal.locator('.lotus-modal-icon')).toHaveText('⚠️');
    await expect(modal.locator('.lotus-modal-close')).toHaveText('✕');
    await expect(modal.locator('.lotus-modal-footer')).toHaveClass(/lotus-modal-footer-fill/);

    await modal.locator('.lotus-modal-close').click();
    await expect(modal).toBeHidden();
  });

  test('motion=false：关闭时立即从 DOM 移除，不经过离场过渡（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开 motion=false Modal' }).click();
    const modal = page.getByLabel('motion=false Modal');
    await expect(modal).toBeVisible();
    await expect(modal).toHaveClass(/lotus-modal-no-motion/);

    await modal.getByRole('button', { name: '取消' }).click();
    await expect(modal).toHaveCount(0);
  });

  test('keepDOM：关闭后内容不从 DOM 卸载，只是隐藏（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开 keepDOM Modal' }).click();
    const modal = page.getByLabel('keepDOM Modal', { exact: true });
    await expect(modal).toBeVisible();

    await modal.getByRole('button', { name: '取消' }).click();
    await expect(modal).toBeHidden();
    await expect(page.getByLabel('keepDOM Modal 内容标记')).toHaveCount(1);
  });

  test('getPopupContainer：浮层挂载到指定容器内部而非 document.body（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开挂载到虚线容器的 Modal' }).click();
    const modal = page.getByLabel('getPopupContainer Modal');
    await expect(modal).toBeVisible();

    const mountedInsideDashedContainer = await modal.evaluate((el) => {
      let node: HTMLElement | null = el;
      while (node) {
        if (node.style?.border?.includes('dashed')) return true;
        node = node.parentElement;
      }
      return false;
    });
    expect(mountedInsideDashedContainer).toBe(true);

    await modal.getByRole('button', { name: '取消' }).click();
    await expect(modal).toBeHidden();
  });

  test('cancelButtonProps/okButtonProps：透传给取消/确认按钮的额外 props（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开自定义按钮 props 的 Modal' }).click();
    const modal = page.getByLabel('cancelButtonProps okButtonProps Modal');
    await expect(modal).toBeVisible();
    await expect(modal.getByRole('button', { name: '取消' })).toHaveClass(/lotus-button-warning/);
    await expect(modal.getByRole('button', { name: '确定' })).toHaveClass(/lotus-button-danger/);

    await modal.getByRole('button', { name: '取消' }).click();
    await expect(modal).toBeHidden();
  });

  test('RTL：ConfigProvider direction="rtl" 时关闭按钮/图标/footer 按钮位置镜像（对齐 Semi rtl.scss，此前 lotus 完全没有接入全局 RTL 机制）', async ({ page }) => {
    await page.goto('/');
    const toggleBtn = page.getByRole('button', { name: '切换到 rtl' });
    await toggleBtn.scrollIntoViewIfNeeded();
    await toggleBtn.click();

    await page.getByRole('button', { name: '打开 RTL 示例 Modal' }).click();
    const content = page.getByLabel('ConfigProvider direction 示例 Modal');
    await expect(content).toHaveClass(/lotus-modal-rtl/);

    const contentBox = await content.boundingBox();
    const iconBox = await content.locator('.lotus-modal-icon').boundingBox();
    const closeBox = await content.locator('.lotus-modal-close').boundingBox();
    const footer = content.locator('.lotus-modal-footer');

    // icon 贴右上角，关闭按钮贴左上角（LTR 下反过来）。
    expect(iconBox!.x + iconBox!.width).toBeGreaterThan(contentBox!.x + contentBox!.width - 40);
    expect(closeBox!.x).toBeLessThan(contentBox!.x + 40);
    await expect(footer).toHaveCSS('justify-content', 'flex-start');

    await content.getByRole('button', { name: '取消' }).click();
  });
});
