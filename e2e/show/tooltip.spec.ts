import { test, expect } from '@playwright/test';

test.describe('Tooltip', () => {
  test('click 触发：点击后浮层出现并显示对应内容', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'click bottom' });
    await trigger.click();

    const tooltip = page.getByRole('tooltip', { name: '点击触发' });
    await expect(tooltip).toBeVisible();
  });

  test('hover 触发：移入后延迟显示，浮层内容与 position 对应', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'hover top' });
    await trigger.hover();

    const tooltip = page.getByRole('tooltip', { name: 'hover 触发' });
    await expect(tooltip).toBeVisible();
  });

  test('condition=false 时 hover 不触发浮层', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'condition off' });
    await trigger.hover();
    await page.waitForTimeout(200);

    const tooltip = page.getByRole('tooltip', { name: 'condition=false 不响应' });
    await expect(tooltip).toHaveCount(0);
  });

  test('浮层通过 Portal 渲染在 document.body 下，不嵌套在触发按钮内部', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'click bottom' });
    await trigger.click();

    const tooltip = page.getByRole('tooltip', { name: '点击触发' });
    const isDirectBodyDescendant = await tooltip.evaluate((el) => {
      let node = el.parentElement;
      while (node) {
        if (node.classList.contains('lotus-tooltip-trigger')) return false;
        node = node.parentElement;
      }
      return true;
    });
    expect(isDirectBodyDescendant).toBe(true);
  });

  test('motion 默认开启：关闭后浮层带 leave 动画短暂保留在 DOM 中，动画结束后才移除（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'Tooltip motion 默认示例触发器' });
    await trigger.click();

    const tooltip = page.getByRole('tooltip', { name: '默认开启 motion' });
    await expect(tooltip).toHaveClass(/lotus-tooltip-enter/);

    // 固定时钟，避免繁忙机器在断言前就跑完 100ms 离场窗口。
    await page.clock.install({ time: new Date('2030-01-01T00:00:00Z') });
    await page.clock.pauseAt(new Date('2030-01-01T01:00:00Z'));

    // 对齐 Semi：click 触发时再点触发器不关闭，点外部关闭
    await page.mouse.click(5, 5);
    await expect(tooltip).toHaveClass(/lotus-tooltip-leave/);
    await page.clock.runFor(99);
    await expect(tooltip).toHaveCount(1);
    await page.clock.runFor(1);
    await expect(tooltip).toHaveCount(0, { timeout: 1000 });
  });

  test('motion=false：关闭后浮层立即从 DOM 移除，不经过 leave 动画阶段（对齐 Semi，此前 lotus 完全没有实现）', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'Tooltip motion 关闭示例触发器' });
    await trigger.click();

    const tooltip = page.getByRole('tooltip', { name: 'motion 关闭' });
    await expect(tooltip).toBeVisible();
    await expect(tooltip).not.toHaveClass(/lotus-tooltip-enter/);

    await page.mouse.click(5, 5);
    await expect(tooltip).toHaveCount(0);
  });

  test('hover：鼠标从触发器移进浮层时浮层保持打开；键盘聚焦触发器也会显示（对齐 Semi）', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'Tooltip hover 浮层示例触发器' });
    await trigger.hover();
    const link = page.getByRole('link', { name: '浮层内链接' });
    await expect(link).toBeVisible();
    await link.hover();
    await page.waitForTimeout(300);
    await expect(link).toBeVisible();
    await page.mouse.move(5, 5);
    await expect(link).toHaveCount(0, { timeout: 1000 });

    await trigger.focus();
    await expect(link).toBeVisible();
    await trigger.blur();
    await expect(link).toHaveCount(0, { timeout: 1000 });
  });

  test('click：再次点击触发器不关闭；clickTriggerToHide 时再次点击关闭', async ({ page }) => {
    await page.goto('/');
    const plain = page.getByRole('button', { name: 'Tooltip motion 关闭示例触发器' });
    await plain.click();
    await plain.click();
    await expect(page.getByRole('tooltip', { name: 'motion 关闭' })).toBeVisible();
    await page.mouse.click(5, 5);

    const toggle = page.getByRole('button', { name: 'Tooltip clickTriggerToHide 示例触发器' });
    await toggle.click();
    const tip = page.getByRole('tooltip', { name: 'clickTriggerToHide 浮层' });
    await expect(tip).toBeVisible();
    await toggle.click();
    await expect(tip).toHaveCount(0, { timeout: 1000 });
  });

  test('clickToHide：点击浮层内容关闭', async ({ page }) => {
    await page.goto('/');
    await page.getByRole('button', { name: 'Tooltip clickToHide 示例触发器' }).click();
    const tip = page.getByRole('tooltip', { name: 'clickToHide 浮层' });
    await tip.click();
    await expect(tip).toHaveCount(0, { timeout: 1000 });
  });

  test('closeOnEsc + ArrowDown 移入浮层 + returnFocusOnClose + onEscKeyDown/afterClose', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'Tooltip closeOnEsc 示例触发器' });
    await trigger.click();
    const inner = page.getByRole('button', { name: '浮层按钮' });
    await expect(inner).toBeVisible();
    await trigger.press('ArrowDown');
    await expect(inner).toBeFocused();
    await page.keyboard.press('Escape');
    await expect(inner).toHaveCount(0, { timeout: 1000 });
    await expect(trigger).toBeFocused();
    await expect(page.getByTestId('tooltip-esc-count')).toHaveText('esc:1 afterClose:1');
  });

  test('wrapWhenSpecial：disabled 按钮上 hover 仍能显示提示', async ({ page }) => {
    await page.goto('/');
    const btn = page.getByRole('button', { name: 'Tooltip wrapWhenSpecial 示例触发器' });
    await expect(btn).toHaveCSS('pointer-events', 'none');
    await btn.hover({ force: true });
    await expect(page.getByRole('tooltip', { name: '禁用按钮上的提示' })).toBeVisible();
  });

  test('role/wrapperId/wrapperClassName/自定义箭头', async ({ page }) => {
    await page.goto('/');
    const trigger = page.getByRole('button', { name: 'Tooltip role 示例触发器' });
    await trigger.click();
    await expect(page.locator('#tooltip-custom-id')).toHaveAttribute('role', 'dialog');
    await expect(page.locator('.tooltip-custom-wrapper')).toHaveCount(1);
    await expect(trigger).not.toHaveAttribute('aria-describedby', /.*/);
    await page.mouse.click(5, 5);

    await page.getByRole('button', { name: 'Tooltip 自定义箭头示例触发器' }).click();
    const tip = page.getByRole('tooltip', { name: /自定义箭头/ });
    await expect(tip.locator('.tooltip-custom-arrow')).toBeVisible();
    await expect(tip.locator('.lotus-tooltip-arrow')).toHaveCount(0);
  });
});
