import { test, expect } from '@playwright/test';

test.describe('SideSheet', () => {
  test('基础用法：点击触发按钮打开，点击确定后关闭并触发 afterVisibleChange', async ({ page }) => {
    await page.goto('/');
    const sheet = page.getByLabel('右侧 SideSheet');
    await expect(sheet).toBeHidden();

    await page.getByRole('button', { name: '打开右侧 SideSheet' }).click();
    await expect(sheet).toBeVisible();
    await expect(sheet.getByText('这是 SideSheet 的内容区域。')).toBeVisible();

    await sheet.getByRole('button', { name: '确定' }).click();
    await expect(sheet).toBeHidden();
    await expect(page.getByText(/afterVisibleChange\(false\) 触发于/)).toBeVisible();
  });

  test('placement=left 从左侧滑入，右上角关闭按钮可关闭', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开左侧 SideSheet' }).click();
    const sheet = page.getByLabel('左侧 SideSheet');
    await expect(sheet).toBeVisible();
    await expect(sheet).toHaveClass(/lotus-side-sheet-content-left/);

    await sheet.locator('.lotus-side-sheet-close').click();
    await expect(sheet).toBeHidden();
  });

  test('placement=top/bottom 分别从顶部/底部滑入', async ({ page }) => {
    await page.goto('/');

    await page.getByRole('button', { name: '打开顶部 SideSheet' }).click();
    const top = page.getByLabel('顶部 SideSheet');
    await expect(top).toBeVisible();
    await expect(top).toHaveClass(/lotus-side-sheet-content-top/);
    await expect(top).toHaveCSS('height', '200px');
    await top.locator('.lotus-side-sheet-close').click();
    await expect(top).toBeHidden();

    await page.getByRole('button', { name: '打开底部 SideSheet' }).click();
    const bottom = page.getByLabel('底部 SideSheet');
    await expect(bottom).toBeVisible();
    await expect(bottom).toHaveClass(/lotus-side-sheet-content-bottom/);
    await expect(bottom).toHaveCSS('height', '200px');
    await bottom.locator('.lotus-side-sheet-close').click();
    await expect(bottom).toBeHidden();
  });

  test('keepDOM：关闭后内容不从 DOM 卸载，只是 CSS 隐藏', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开 keepDOM SideSheet' }).click();
    const sheet = page.getByLabel('keepDOM SideSheet');
    await expect(sheet).toBeVisible();

    await sheet.locator('.lotus-side-sheet-close').click();
    await expect(sheet).toBeHidden();
    // 隐藏（display:none）但依然 attached，不是被卸载
    await expect(page.locator('.lotus-side-sheet-title', { hasText: 'keepDOM SideSheet' })).toBeAttached();
  });

  test('body 滚动锁定：跨组件引用计数——Modal 打开后 SideSheet 也打开，关闭 SideSheet 不应误解锁 body（Modal 还开着），两者都关闭后才真正恢复（回归防护：此前 Modal 完全没有滚动锁定，SideSheet 自己维护独立计数器，两者各自为政无法感知对方状态）', async ({ page }) => {
    await page.goto('/');
    const bodyOverflow = () => page.evaluate(() => document.body.style.overflow);

    await expect.poll(bodyOverflow).not.toBe('hidden');

    await page.getByRole('button', { name: '打开基础 Modal' }).click();
    const modal = page.getByLabel('基础 Modal');
    await expect(modal).toBeVisible();
    await expect.poll(bodyOverflow).toBe('hidden');

    // Modal 遮罩会拦截指针事件，挡住页面上"打开 keepDOM SideSheet"这个
    // 触发按钮（这是 Modal 遮罩本身的正确行为，不是 bug）。这里只是要验证
    // "两个 Portal 同时打开时的锁定计数逻辑"，不需要真的走用户点击交互，
    // 用 DOM API 直接触发按钮的 click 事件绕过指针事件拦截。
    await page.evaluate(() => {
      const btn = [...document.querySelectorAll('button')].find((b) => b.textContent?.includes('打开 keepDOM SideSheet'));
      btn?.click();
    });
    const sheet = page.getByLabel('keepDOM SideSheet');
    await expect(sheet).toBeVisible();
    await expect.poll(bodyOverflow).toBe('hidden');

    await page.evaluate(() => {
      const closeBtn = document.querySelector<HTMLElement>('.lotus-side-sheet-close');
      closeBtn?.click();
    });
    await expect(sheet).toBeHidden();
    // SideSheet 关闭了，但 Modal 还开着，body 不应该被误解锁。
    await expect.poll(bodyOverflow).toBe('hidden');

    await page.evaluate(() => {
      const okBtn = [...document.querySelectorAll('button')].find((b) => b.textContent === '确定');
      okBtn?.click();
    });
    await expect(modal).toBeHidden();
    // 两者都关闭后，body 才真正恢复可滚动。
    await expect.poll(bodyOverflow).not.toBe('hidden');
  });

  test('回归防护：其它 Portal 组件（Modal）开关一次后，仍能正常打开/关闭 keepDOM SideSheet', async ({ page }) => {
    // 这条测试对应一个真实的 Ripple 运行时 bug：多个 Portal 共享同一个
    // document.body 作为挂载 target 时，事件委托监听器没有做引用计数，
    // 任意一个 Portal 卸载都会把 document.body 上共享的委托监听器整体拆除，
    // 导致其它仍然打开的 Portal（如本例的 keepDOM SideSheet）彻底失去响应，
    // 且现象具有强烈误导性——DOM 节点、事件 handler 引用都还在，只是根节点
    // 事件委托被静默移除，点击不会有任何报错。已在 ripple 仓库修复
    // （handle_root_events 按 target 引用计数），此测试防止未来回归。
    await page.goto('/');

    await page.getByRole('button', { name: '打开基础 Modal' }).click();
    const modal = page.getByLabel('基础 Modal');
    await expect(modal).toBeVisible();
    await modal.getByRole('button', { name: '确定' }).click();
    await expect(modal).toBeHidden();

    await page.getByRole('button', { name: '打开 keepDOM SideSheet' }).click();
    const sheet = page.getByLabel('keepDOM SideSheet');
    await expect(sheet).toBeVisible();

    await sheet.locator('.lotus-side-sheet-close').click();
    await expect(sheet).toBeHidden();
  });

  test('size=large + closable=false + maskClosable=false', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: /打开 large SideSheet/ }).click();
    const sheet = page.getByLabel('large 无遮罩关闭 SideSheet');
    await expect(sheet).toBeVisible();
    await expect(sheet.locator('.lotus-side-sheet-close')).toHaveCount(0);

    await page.mouse.click(20, 20);
    await expect(sheet).toBeVisible();

    await sheet.getByRole('button', { name: '关闭' }).click();
    await expect(sheet).toBeHidden();
  });

  test('无障碍：打开后焦点移入面板，Tab 键在内部循环，关闭后焦点归还触发按钮（Semi 自身未实现，本次主动补齐对齐 Modal 水平）', async ({ page }) => {
    await page.goto('/');
    const openBtn = page.getByRole('button', { name: '打开右侧 SideSheet' });
    await openBtn.focus();
    await openBtn.click();

    const sheet = page.getByLabel('右侧 SideSheet');
    await expect(sheet).toBeVisible();
    await expect(sheet.evaluate((el) => el.contains(document.activeElement))).resolves.toBe(true);

    for (let i = 0; i < 6; i++) await page.keyboard.press('Tab');
    await expect(sheet.evaluate((el) => el.contains(document.activeElement))).resolves.toBe(true);

    await sheet.getByRole('button', { name: '确定' }).click();
    await expect(sheet).toBeHidden();
    await expect(openBtn).toBeFocused();
  });

  test('closeIcon/motion=false：自定义关闭图标生效，关闭时立即从 DOM 移除不经过离场过渡（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开 closeIcon/motion=false SideSheet' }).click();
    const sheet = page.getByLabel('closeIcon motion SideSheet');
    await expect(sheet).toBeVisible();
    await expect(sheet).toHaveClass(/lotus-side-sheet-no-motion/);
    await expect(sheet.locator('.lotus-side-sheet-close')).toHaveText('✕');

    await sheet.locator('.lotus-side-sheet-close').click();
    await expect(sheet).toHaveCount(0);
  });

  test('getPopupContainer：浮层挂载到指定容器内部而非 document.body（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开挂载到虚线容器的 SideSheet' }).click();
    const sheet = page.getByLabel('getPopupContainer SideSheet');
    await expect(sheet).toBeVisible();

    const mountedInsideDashedContainer = await sheet.evaluate((el) => {
      let node: HTMLElement | null = el;
      while (node) {
        if (node.style?.border?.includes('dashed')) return true;
        node = node.parentElement;
      }
      return false;
    });
    expect(mountedInsideDashedContainer).toBe(true);

    await sheet.locator('.lotus-side-sheet-close').click();
    await expect(sheet).toBeHidden();
  });

  test('canVerticalSetWidth：top 放置下配合 width 设置固定宽度，而非默认铺满 100%（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: '打开固定宽度的顶部 SideSheet' }).click();
    const sheet = page.getByLabel('canVerticalSetWidth SideSheet');
    await expect(sheet).toBeVisible();

    const width = await sheet.evaluate((el) => getComputedStyle(el).width);
    expect(width).toBe('400px');

    await sheet.locator('.lotus-side-sheet-close').click();
    await expect(sheet).toBeHidden();
  });

  test('RTL：ConfigProvider direction="rtl" 时应用 direction:rtl 与标题右对齐（对齐 Semi rtl.scss，此前 lotus 完全没有接入全局 RTL 机制）', async ({ page }) => {
    await page.goto('/');
    const toggleBtn = page.getByRole('button', { name: '切换到 rtl' });
    await toggleBtn.scrollIntoViewIfNeeded();
    await toggleBtn.click();

    await page.getByRole('button', { name: '打开 RTL 示例 SideSheet' }).click();
    const content = page.getByLabel('ConfigProvider direction 示例 SideSheet');
    await expect(content).toHaveClass(/lotus-side-sheet-rtl/);
    await expect(content.locator('.lotus-side-sheet-title')).toHaveCSS('text-align', 'right');

    await content.locator('.lotus-side-sheet-close').click();
  });
});
