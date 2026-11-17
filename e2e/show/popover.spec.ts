import { test, expect } from '@playwright/test';

// 页面上有加载即展开的 "Select defaultOpen 示例"，点击别处时它会短暂处于离场动画；定位只匹配未在离场的浮层，避免严格模式匹配到两个元素

test.describe('Popover', () => {
  test('click 触发：点击后浮层出现，支持渲染任意 JSX 内容（不止文本）', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'click 打开卡片' });
    await trigger.click();

    const popover = page.locator('.lotus-popover:not(.lotus-popover-leave)');
    await expect(popover).toBeVisible();
    await expect(popover).toContainText('自定义卡片内容');
    // 验证嵌套的 Tag 组件真实渲染（证明内容不局限于纯文本）
    await expect(popover.locator('.lotus-tag')).toContainText('支持任意 JSX');
  });

  test('trigger=click 时浮层具有 dialog role（对齐 Semi 的 a11y 语义）', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: 'click 打开卡片' }).click();

    const dialog = page.locator('.lotus-popover[role=dialog]:not(.lotus-popover-leave)');
    await expect(dialog).toBeVisible();
  });

  test('按 Esc 键关闭浮层', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: 'click 打开卡片' }).click();
    await expect(page.locator('.lotus-popover:not(.lotus-popover-leave)')).toBeVisible();

    await page.keyboard.press('Escape');
    await expect(page.locator('.lotus-popover:not(.lotus-popover-leave)')).not.toBeVisible();
  });

  test('按 Esc 键关闭浮层后，焦点归还到触发元素（回归防护：a11y.spec.md 要求浮层关闭后焦点归还）', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'click 打开卡片' });
    await trigger.click();
    await expect(page.locator('.lotus-popover:not(.lotus-popover-leave)')).toBeVisible();

    await page.keyboard.press('Escape');
    await expect(page.locator('.lotus-popover:not(.lotus-popover-leave)')).not.toBeVisible();
    await expect(trigger).toBeFocused();
  });

  test('click 触发：点击触发器和浮层以外的区域自动关闭（对齐 Semi trigger=click/contextMenu 默认行为，回归防护：此前完全没有点击外部关闭机制）', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'click 打开卡片' });
    await trigger.click();
    await expect(page.locator('.lotus-popover:not(.lotus-popover-leave)')).toBeVisible();

    // 点击浮层内部不应关闭
    await page.locator('.lotus-popover:not(.lotus-popover-leave) .lotus-popover-content').click();
    await expect(page.locator('.lotus-popover:not(.lotus-popover-leave)')).toBeVisible();

    // 点击页面空白区域应关闭
    await page.locator('body').click({ position: { x: 5, y: 5 } });
    await expect(page.locator('.lotus-popover:not(.lotus-popover-leave)')).not.toBeVisible();
  });

  test('hover 触发 + showArrow 时浮层带箭头样式', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'hover + 箭头' });
    await trigger.hover();

    // 悬停不会触发外部点击，defaultOpen 下拉此时仍展开，按触发器关联的浮层 id 定位
    const popoverId = await trigger.locator('xpath=ancestor-or-self::*[@aria-haspopup][1]').getAttribute('aria-controls');
    const popover = popoverId ? page.locator(`#${popoverId}`) : page.locator('.lotus-popover-arrow').locator('xpath=..');
    await expect(popover).toBeVisible();
    await expect(popover.locator('.lotus-popover-arrow')).toBeVisible();
  });

  test('arrowPointAtCenter=false 时箭头挪离浮层中心（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    await page.goto('/');

    const centerTrigger = page.getByRole('button', { name: 'arrowPointAtCenter=true' });
    await centerTrigger.hover();
    const centerArrow = page.locator('.lotus-popover.lotus-popover-arrow-bottomLeft .lotus-popover-arrow');
    await expect(centerArrow).toBeVisible();
    const centerLeft = await centerArrow.evaluate((el) => getComputedStyle(el).left);

    await page.mouse.move(0, 0);
    await page.waitForTimeout(100);

    const offsetTrigger = page.getByRole('button', { name: 'arrowPointAtCenter=false' });
    await offsetTrigger.hover();
    const offsetArrow = page.locator('.lotus-popover.lotus-popover-arrow-bottom .lotus-popover-arrow');
    await expect(offsetArrow).toBeVisible();
    const offsetLeft = await offsetArrow.evaluate((el) => getComputedStyle(el).left);

    expect(offsetLeft).not.toBe(centerLeft);
  });

  test('onClickOutSide/onEscKeyDown：点击外部与按 Esc 都触发对应回调（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    const logs: string[] = [];
    page.on('console', (msg) => logs.push(msg.text()));

    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'onClickOutSide/onEscKeyDown' });
    await trigger.click();
    await expect(page.locator('.lotus-popover:not(.lotus-popover-leave)')).toBeVisible();

    await page.locator('body').click({ position: { x: 5, y: 5 } });
    expect(logs).toContain('popover onClickOutSide fired');

    await trigger.click();
    await page.keyboard.press('Escape');
    expect(logs).toContain('popover onEscKeyDown fired');
  });

  test('stopPropagation + clickToHide：点击浮层内容不冒泡到 body，且点击后自动关闭（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    const logs: string[] = [];
    page.on('console', (msg) => logs.push(msg.text()));

    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'clickToHide', exact: true });
    await trigger.click();

    const popover = page.locator('.lotus-popover', { hasText: '点我关闭' });
    await expect(popover).toBeVisible();

    await popover.getByText('点我关闭（clickToHide）').click();
    expect(logs).toContain('popover content clicked');
    await expect(popover).not.toBeVisible();
  });

  test('motion 默认开启：关闭后浮层带 leave 动画短暂保留在 DOM 中，动画结束后才移除（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'Popover motion 默认示例触发器' });
    await trigger.click();

    const popover = page.locator('.lotus-popover', { hasText: '默认开启 motion' });
    await expect(popover).toHaveClass(/lotus-popover-enter/);

    // 固定时钟，避免繁忙机器在断言前就跑完 100ms 离场窗口。
    await page.clock.install({ time: new Date('2030-01-01T00:00:00Z') });
    await page.clock.pauseAt(new Date('2030-01-01T01:00:00Z'));

    await page.keyboard.press('Escape');
    await expect(popover).toHaveClass(/lotus-popover-leave/);
    await page.clock.runFor(99);
    await expect(popover).toHaveCount(1);
    await page.clock.runFor(1);
    await expect(popover).toHaveCount(0, { timeout: 1000 });
  });

  test('motion=false：关闭后浮层立即从 DOM 移除，不经过 leave 动画阶段（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'Popover motion 关闭示例触发器' });
    await trigger.click();

    const popover = page.locator('.lotus-popover', { hasText: 'motion 关闭' });
    await expect(popover).toBeVisible();
    await expect(popover).not.toHaveClass(/lotus-popover-enter/);

    await page.keyboard.press('Escape');
    await expect(popover).toHaveCount(0);
  });

  test('交叉轴溢出：触发器贴视口左/右边缘时浮层改为左/右对齐，不超出视口（对齐 Semi；含关闭后再次打开）', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'click 打开卡片' });
    const popover = page.locator('.lotus-popover:not(.lotus-popover-leave)', { hasText: '自定义卡片内容' });
    // 先开关一次，覆盖"ref 仍指向已卸载旧节点"的情形
    await trigger.click();
    await expect(popover).toBeVisible();
    await page.keyboard.press('Escape');
    await expect(popover).toHaveCount(0);

    for (const side of ['left', 'right'] as const) {
      await trigger.evaluate((btn, s) => {
        const wrap = (btn.closest('.lotus-popover-trigger') || btn.parentElement) as HTMLElement;
        Object.assign(wrap.style, { position: 'fixed', top: '300px', left: '', right: '', zIndex: '9999', display: 'inline-block' });
        wrap.style[s] = '2px';
      }, side);
      await trigger.click();
      await expect(popover).toBeVisible();
      await expect.poll(async () => {
        const box = await popover.boundingBox();
        const vw = page.viewportSize()!.width;
        return !!box && box.x >= 0 && box.x + box.width <= vw;
      }).toBe(true);
      await page.keyboard.press('Escape');
      await expect(popover).toHaveCount(0);
    }
  });

  test('hover：鼠标移进浮层时保持打开，移出后关闭；默认不响应键盘聚焦（Semi Popover disableFocusListener 默认 true）', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'Popover hover 浮层示例触发器' });
    await trigger.hover();
    const link = page.getByRole('link', { name: 'Popover 浮层内链接' });
    await expect(link).toBeVisible();
    await link.hover();
    await page.waitForTimeout(300);
    await expect(link).toBeVisible();
    await page.mouse.move(5, 5);
    await expect(link).toHaveCount(0, { timeout: 1000 });

    await trigger.focus();
    await page.waitForTimeout(300);
    await expect(link).toHaveCount(0);
  });

  test('click：再次点击触发器不关闭；clickTriggerToHide 时再次点击关闭', async ({ page }) => {
    await page.goto('/');
    const plain = page.getByRole('button', { name: 'Popover motion 关闭示例触发器' });
    await plain.click();
    await plain.click();
    await expect(page.locator('.lotus-popover', { hasText: 'motion 关闭' })).toBeVisible();
    await page.mouse.click(5, 5);

    const toggle = page.getByRole('button', { name: 'Popover clickTriggerToHide 示例触发器' });
    await toggle.click();
    const card = page.locator('.lotus-popover', { hasText: 'clickTriggerToHide 卡片' });
    await expect(card).toBeVisible();
    await toggle.click();
    await expect(card).toHaveCount(0, { timeout: 1000 });
  });

  test('contentClassName/arrowStyle/ArrowDown 移入浮层/afterClose', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'Popover afterClose 示例触发器' });
    await trigger.click();
    const card = page.locator('.lotus-popover.popover-custom-content');
    await expect(card).toBeVisible();
    const arrow = card.locator('.lotus-popover-arrow');
    await expect(arrow).toHaveCSS('background-color', 'rgb(255, 0, 0)');
    await expect(arrow).toHaveCSS('border-top-color', 'rgb(0, 0, 255)');

    await trigger.press('ArrowDown');
    await expect(page.getByRole('button', { name: 'Popover 浮层按钮' })).toBeFocused();
    await page.keyboard.press('Escape');
    await expect(card).toHaveCount(0, { timeout: 1000 });
    await expect(page.getByTestId('popover-after-close-count')).toHaveText('afterClose:1');
  });
});
