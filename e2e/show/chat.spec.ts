import { test, expect, type Page } from '@playwright/test';

const box = (page: Page) => page.locator('.demo-chat');
const msgs = (page: Page) => box(page).locator('.lotus-chat-chatBox');
const input = (page: Page) => box(page).locator('.lotus-chat-inputBox textarea');

test.describe('Chat', () => {
  test('基础渲染：按角色分左右，同角色连续发言时隐藏头像与标题', async ({ page }) => {
    await page.goto('/');
    const assistant = msgs(page).nth(0);
    await expect(assistant).toHaveAttribute('data-role', 'assistant');
    await expect(assistant).not.toHaveClass(/lotus-chat-chatBox-right/);
    await expect(assistant.locator('.lotus-chat-chatBox-title')).toHaveText('lotus 助手');
    await expect(assistant.locator('.lotus-chat-chatBox-content')).toHaveClass(/lotus-chat-chatBox-content-bubble/);

    const user = msgs(page).nth(1);
    await expect(user).toHaveClass(/lotus-chat-chatBox-right/);
    await expect(user.locator('.lotus-chat-chatBox-content')).toHaveClass(/lotus-chat-chatBox-content-user/);
    await expect(user.locator('.lotus-chat-chatBox-title')).toHaveText('我');
  });

  test('操作区：用户消息无点赞/点踩/重新生成；最后一条助手消息有全部操作且常驻显示', async ({ page }) => {
    await page.goto('/');
    const user = msgs(page).nth(1);
    await expect(user.getByRole('button', { name: '复制' })).toHaveCount(1);
    await expect(user.getByRole('button', { name: '删除' })).toHaveCount(1);
    await expect(user.getByRole('button', { name: '点赞' })).toHaveCount(0);
    await expect(user.getByRole('button', { name: '重新生成' })).toHaveCount(0);

    const last = msgs(page).last();
    for (const name of ['复制', '点赞', '点踩', '重新生成', '删除']) {
      await expect(last.getByRole('button', { name })).toHaveCount(1);
    }
    await expect(last.locator('.lotus-chat-chatBox-action')).toHaveClass(/lotus-chat-chatBox-action-show/);
    // 非末条的助手消息没有重新生成
    await expect(msgs(page).nth(0).getByRole('button', { name: '重新生成' })).toHaveCount(0);
  });

  test('发送：Enter 发送并清空输入；生成中显示停止按钮且禁止发送，完成后恢复', async ({ page }) => {
    await page.goto('/');
    const before = await msgs(page).count();
    await input(page).fill('你好 <AgentChat />');
    await input(page).press('Enter');
    await expect(input(page)).toHaveValue('');
    // 用户消息 + 助手 loading
    await expect(msgs(page)).toHaveCount(before + 2);
    // escapeHtml：用户输入里的标签原样显示
    await expect(msgs(page).nth(before).locator('.lotus-chat-chatBox-content')).toHaveText('你好 <AgentChat />');
    await expect(box(page).getByRole('button', { name: '停止' })).toBeVisible();
    await expect(box(page).getByRole('button', { name: '发送消息' })).toBeDisabled();
    await expect(page.getByLabel('Chat 事件日志')).toHaveText('发送：你好 <AgentChat />');
    // 完成：停止按钮消失，回复里带代码块顶栏
    await expect(box(page).getByRole('button', { name: '停止' })).toHaveCount(0, { timeout: 3000 });
    await expect(msgs(page).last().locator('.lotus-chat-chatBox-content-code-topSlot-type')).toHaveText('js');
    // 流式过程中代码块先出现半截 `console`，完成后必须更新为完整代码（防止自定义 code 组件的 props 被冻结）
    await expect(msgs(page).last().locator('.lotus-chat-chatBox-content-code pre')).toHaveText('console.log(1);');
  });

  test('Shift+Enter 换行不发送；空输入时发送按钮禁用', async ({ page }) => {
    await page.goto('/');
    await expect(box(page).getByRole('button', { name: '发送消息' })).toBeDisabled();
    const before = await msgs(page).count();
    await input(page).fill('第一行');
    await input(page).press('Shift+Enter');
    await expect(msgs(page)).toHaveCount(before);
  });

  test('停止生成：点击停止回调 onStopGenerator，最后一条结束生成', async ({ page }) => {
    await page.goto('/');
    await input(page).fill('问题');
    await input(page).press('Enter');
    await box(page).getByRole('button', { name: '停止' }).click();
    await expect(box(page).getByRole('button', { name: '停止' })).toHaveCount(0);
    await expect(msgs(page).last().locator('.lotus-chat-chatBox-content-loading')).toHaveCount(0);
  });

  test('点赞/点踩互斥切换', async ({ page }) => {
    await page.goto('/');
    const last = msgs(page).last();
    const like = last.getByRole('button', { name: '点赞' });
    const dislike = last.getByRole('button', { name: '点踩' });
    await like.click();
    await expect(like).toHaveAttribute('aria-pressed', 'true');
    await dislike.click();
    await expect(dislike).toHaveAttribute('aria-pressed', 'true');
    await expect(like).toHaveAttribute('aria-pressed', 'false');
  });

  test('复制：写入剪贴板并提示复制成功', async ({ page, context }) => {
    await context.grantPermissions(['clipboard-read', 'clipboard-write']);
    await page.goto('/');
    await msgs(page).last().getByRole('button', { name: '复制' }).click();
    await expect(page.locator('.lotus-toast').filter({ hasText: '复制成功' })).toBeVisible();
    expect(await page.evaluate(() => navigator.clipboard.readText())).toBe('lotus 是一套对标 Semi 的组件库。');
  });

  test('删除：先弹确认，确认后才移除', async ({ page }) => {
    await page.goto('/');
    const before = await msgs(page).count();
    await msgs(page).nth(1).getByRole('button', { name: '删除' }).click();
    const confirm = page.getByRole('dialog').filter({ hasText: '确认删除该会话吗？' });
    await expect(confirm).toBeVisible();
    await expect(msgs(page)).toHaveCount(before);
    await confirm.getByRole('button', { name: /确定|确认/ }).click();
    await expect(msgs(page)).toHaveCount(before - 1);
    await expect(msgs(page).filter({ hasText: '介绍一下 lotus 组件库' })).toHaveCount(0);
  });

  test('重新生成：最后一条换成 loading 并重新回复', async ({ page }) => {
    await page.goto('/');
    const count = await msgs(page).count();
    await msgs(page).last().getByRole('button', { name: '重新生成' }).click();
    await expect(msgs(page)).toHaveCount(count);
    await expect(msgs(page).last().locator('.lotus-chat-chatBox-content-loading')).toBeVisible();
    await expect(msgs(page).last()).toContainText('这是回复的完整内容', { timeout: 3000 });
  });

  test('清空上下文：追加分隔线，连续点击只追加一次', async ({ page }) => {
    await page.goto('/');
    const clear = box(page).getByRole('button', { name: '清空上下文' });
    await clear.click();
    await clear.click();
    await expect(box(page).locator('.lotus-chat-divider')).toHaveCount(1);
    await expect(box(page).locator('.lotus-chat-divider')).toContainText('上下文已清除');
    await expect(page.getByLabel('Chat 事件日志')).toHaveText('已清空上下文');
  });

  test('提示：点击后作为用户消息发送', async ({ page }) => {
    await page.goto('/');
    const before = await msgs(page).count();
    await box(page).getByRole('button', { name: '如何开始使用' }).click();
    await expect(msgs(page).nth(before)).toHaveAttribute('data-role', 'user');
    await expect(msgs(page).nth(before)).toContainText('如何开始使用');
    await expect(box(page).locator('.lotus-chat-hints')).toHaveCount(0);
  });

  test('附件：上传后显示在输入区，可移除；发送时组装成多模态内容', async ({ page }) => {
    await page.goto('/');
    await box(page).locator('.lotus-chat-inputBox-upload input[type="file"]').first().setInputFiles({
      name: 'note.txt', mimeType: 'text/plain', buffer: Buffer.from('hello'),
    });
    const item = box(page).locator('.lotus-chat-inputBox .lotus-chat-attachment-item');
    await expect(item).toHaveCount(1);
    await expect(item).toContainText('note.txt');
    // 上传完成前发送按钮禁用
    await expect(box(page).getByRole('button', { name: '发送消息' })).toBeEnabled({ timeout: 3000 });
    await box(page).getByRole('button', { name: '发送消息' }).click();
    await expect(item).toHaveCount(0);
    await expect(msgs(page).filter({ has: page.locator('.lotus-chat-attachment-file') }).last()).toContainText('note.txt');
  });

  test('附件可从输入区移除', async ({ page }) => {
    await page.goto('/');
    await box(page).locator('.lotus-chat-inputBox-upload input[type="file"]').first().setInputFiles({
      name: 'a.txt', mimeType: 'text/plain', buffer: Buffer.from('a'),
    });
    await box(page).getByRole('button', { name: /移除附件 a\.txt/ }).click();
    await expect(box(page).locator('.lotus-chat-inputBox .lotus-chat-attachment-item')).toHaveCount(0);
  });

  test('滚动：离开底部出现"回到底部"，点击后回到底部', async ({ page }) => {
    await page.goto('/');
    for (let i = 0; i < 3; i++) {
      await page.getByRole('button', { name: 'API 发送' }).click();
    }
    const container = box(page).locator('.lotus-chat-container');
    await container.hover();
    await page.mouse.wheel(0, -2000);
    const back = box(page).getByRole('button', { name: '回到底部' });
    await expect(back).toBeVisible();
    await back.click();
    await expect.poll(() => container.evaluate((el) => Math.round(el.scrollHeight - el.scrollTop - el.clientHeight))).toBeLessThanOrEqual(2);
    await expect(back).toHaveCount(0);
  });
});
