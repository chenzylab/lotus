import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test.describe('Feedback 用户反馈', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/');
  });

  test('表情键盘、差评原因、重选清空和关闭生命周期', async ({ page }) => {
    const trigger = page.getByRole('button', { name: '展示反馈: Popup, emoji', exact: true });
    await trigger.click();
    const dialog = page.getByRole('dialog', { name: '您对本产品的评分是？', exact: true });
    await expect(dialog.getByRole('button', { name: '提交', exact: true })).toBeDisabled();
    await expect(dialog.getByRole('button', { name: '不满意', exact: true })).toHaveCSS('font-size', '32px');
    await expect(dialog.locator('.lotus-feedback-emojis')).toHaveCSS('display', 'flex');
    await expect(dialog).toHaveScreenshot('feedback-popup.png');
    await dialog.getByRole('button', { name: '不满意', exact: true }).press('Enter');
    await expect(dialog.getByRole('button', { name: '不满意', exact: true })).toHaveAttribute(
      'aria-pressed',
      'true',
    );
    await dialog.getByRole('textbox').fill('响应很慢');
    await expect(page.getByTestId('feedback-basic-value')).toHaveText(
      JSON.stringify({ emoji: '😞', text: '响应很慢' }),
    );
    await dialog.getByRole('button', { name: '一般', exact: true }).press('Space');
    await expect(dialog.getByRole('textbox')).toHaveCount(0);
    await dialog.getByRole('button', { name: '不满意', exact: true }).click();
    await expect(dialog.getByRole('textbox')).toHaveValue('');
    await dialog.press('Escape');
    await expect(dialog).toBeHidden();
    await expect(trigger).toBeFocused();
    await expect(page.getByTestId('feedback-basic-events')).toHaveText(
      'visible:false / afterClose',
    );
    await trigger.click();
    await expect(dialog.getByRole('button', { name: '提交', exact: true })).toBeDisabled();
  });

  test('文字预填、事件顺序、同步清空与外部隐藏保留', async ({ page }) => {
    const demo = page.locator('.demo-feedback-text');
    await demo.getByRole('button', { name: '展示反馈: Popup, text', exact: true }).click();
    const dialog = page.getByRole('dialog', { name: '您对本产品的建议是？', exact: true });
    await expect(dialog.getByRole('textbox')).toHaveValue('希望增加快捷键');
    await expect(dialog.getByRole('button', { name: '提交', exact: true })).toBeEnabled();
    await dialog.getByRole('textbox').fill('建议');
    await expect(demo.getByTestId('feedback-text-events')).toHaveText('text:建议 / feedback:建议');
    await dialog.getByRole('button', { name: '外部隐藏反馈', exact: true }).click();
    await expect(dialog).toBeHidden();
    await demo.getByRole('button', { name: '展示反馈: Popup, text', exact: true }).click();
    await expect(dialog.getByRole('textbox')).toHaveValue('建议');
    await dialog.getByRole('button', { name: '提交', exact: true }).click();
    await expect(dialog).toBeVisible();
    await expect(dialog.getByRole('textbox')).toHaveValue('');
    await expect(dialog.getByRole('button', { name: '提交', exact: true })).toBeDisabled();
    await expect(demo.getByTestId('feedback-text-events')).toHaveText('text:建议 / feedback:建议');
  });

  test('异步失败保留输入，等待中禁止取消，成功可重试且无未处理拒绝', async ({ page }) => {
    const errors: string[] = [];
    page.on('pageerror', (error) => errors.push(error.message));
    const demo = page.locator('.demo-feedback-text');
    await demo.getByRole('button', { name: '模拟提交失败', exact: true }).click();
    await demo.getByRole('button', { name: '展示反馈: Popup, text', exact: true }).click();
    const dialog = page.getByRole('dialog', { name: '您对本产品的建议是？', exact: true });
    const submit = dialog.getByRole('button', { name: '提交', exact: true });
    await submit.click();
    await expect(dialog.getByRole('textbox')).toBeDisabled();
    await expect(dialog.getByRole('button', { name: '取消', exact: true })).toBeDisabled();
    await dialog.press('Escape');
    await expect(demo.getByTestId('feedback-text-cancels')).toHaveText('0');
    await expect(submit).toBeEnabled();
    await expect(dialog.getByRole('textbox')).toHaveValue('希望增加快捷键');
    await expect(demo.getByTestId('feedback-text-submits')).toHaveText('1');
    await dialog.getByRole('button', { name: '模拟提交成功', exact: true }).click();
    await submit.click();
    await expect(dialog.getByRole('textbox')).toHaveValue('');
    await expect(submit).toBeDisabled();
    await expect(demo.getByTestId('feedback-text-submits')).toHaveText('2');
    expect(errors).toEqual([]);
  });

  test('单选数字零预填、方向键和多选累积，子回调先执行', async ({ page }) => {
    await page.getByRole('button', { name: '展示反馈: Popup, radio', exact: true }).click();
    const radio = page.getByRole('dialog', { name: '您的身份是', exact: true });
    await expect(radio.getByRole('radio', { name: '访客', exact: true })).toBeChecked();
    await expect(radio.getByRole('button', { name: '提交', exact: true })).toBeEnabled();
    await radio.getByRole('radio', { name: '访客', exact: true }).press('ArrowDown');
    await expect(radio.getByRole('radio', { name: '开发者', exact: true })).toBeChecked();
    await expect(page.getByTestId('feedback-radio-events')).toHaveText(
      'radio:developer / feedback:developer',
    );
    await radio.getByRole('button', { name: '取消', exact: true }).click();
    await expect(radio).toBeHidden();
    await page.getByRole('button', { name: '展示反馈: Popup, checkbox', exact: true }).click();
    const checkbox = page.getByRole('dialog', { name: '您最常使用以下哪些产品？', exact: true });
    await expect(checkbox.getByRole('button', { name: '提交', exact: true })).toBeDisabled();
    await checkbox.getByText('抖音', { exact: true }).click();
    await checkbox.getByRole('checkbox', { name: '豆包', exact: true }).press('Space');
    await expect(checkbox.getByRole('checkbox', { name: '抖音', exact: true })).toBeChecked();
    await expect(checkbox.getByRole('checkbox', { name: '豆包', exact: true })).toBeChecked();
    await expect(page.getByTestId('feedback-checkbox-value')).toHaveText('["douyin","doubao"]');
    await expect(page.getByTestId('feedback-checkbox-events')).toHaveText(
      'checkbox:douyin / feedback:["douyin"] / checkbox:douyin,doubao / feedback:["douyin","doubao"]',
    );
    const axe = await new AxeBuilder({ page })
      .include('.lotus-feedback[role="dialog"]')
      .disableRules(['color-contrast'])
      .analyze();
    expect(axe.violations).toEqual([]);
  });

  test('自定义内容、Modal 受控更新与按钮覆盖', async ({ page }) => {
    await page.getByRole('button', { name: '展示反馈: Popup, custom', exact: true }).click();
    const custom = page.getByRole('dialog', { name: '自定义反馈内容', exact: true });
    await expect(custom.getByRole('button', { name: '提交', exact: true })).toBeDisabled();
    await custom.getByRole('textbox', { name: '自定义反馈', exact: true }).fill('自定义建议');
    await custom.getByRole('button', { name: '提交', exact: true }).click();
    await expect(page.getByTestId('feedback-custom-value')).toHaveText('自定义建议');
    await expect(custom).toBeHidden();
    const demo = page.locator('.demo-feedback-modal');
    await demo.getByRole('button', { name: '切换受控文字反馈', exact: true }).click();
    await demo.getByRole('button', { name: '展示反馈: Modal, emoji', exact: true }).click();
    const modal = page.getByRole('dialog', { name: '受控反馈', exact: true });
    await expect(modal.getByRole('textbox')).toHaveValue('预填的受控建议');
    await modal.getByRole('button', { name: '更新受控反馈值', exact: true }).click();
    await expect(modal.getByRole('textbox')).toHaveValue('外部更新的建议');
    await modal.getByRole('textbox').fill('修改建议');
    await expect(demo.getByTestId('feedback-modal-value')).toHaveText('修改建议');
    await modal.getByRole('button', { name: '清空受控反馈值', exact: true }).click();
    await expect(modal.getByRole('button', { name: '提交', exact: true })).toBeDisabled();
    await modal.getByRole('button', { name: '切换按钮覆盖', exact: true }).click();
    await modal.getByRole('button', { name: '提交', exact: true }).click();
    await expect(demo.getByTestId('feedback-modal-override')).toHaveText('1');
    await expect(demo.getByTestId('feedback-modal-submits')).toHaveText('0');
    await modal.press('Escape');
    await expect(modal).toBeHidden();
  });

  test('Modal 默认外观、焦点陷阱与表情语义', async ({ page }) => {
    const trigger = page.getByRole('button', { name: '展示反馈: Modal, emoji', exact: true });
    await trigger.click();
    const modal = page.getByRole('dialog', {
      name: 'Why did you choose this rating?',
      exact: true,
    });
    // 固定截图遮罩，避免圆角和半像素边缘采入背后长页面的文字/按钮。
    await expect(modal).toHaveScreenshot('feedback-modal.png', {
      style: '.lotus-modal-mask { background: rgb(102, 102, 102) !important; }',
    });
    await modal.getByRole('button', { name: '满意', exact: true }).press('Space');
    const submit = modal.getByRole('button', { name: '提交', exact: true });
    await submit.focus();
    await page.keyboard.press('Tab');
    await expect(modal.getByRole('button', { name: '关闭', exact: true })).toBeFocused();
    const axe = await new AxeBuilder({ page })
      .include('.lotus-feedback')
      .disableRules(['color-contrast'])
      .analyze();
    expect(axe.violations).toEqual([]);
    await modal.press('Escape');
    await expect(modal).toBeHidden();
    await expect(trigger).toBeFocused();
  });

  test('语言切换更新按钮、占位和输入框名称', async ({ page }) => {
    const demo = page.locator('.demo-feedback-text');
    await demo.getByRole('button', { name: '展示反馈: Popup, text', exact: true }).click();
    const dialog = page.getByRole('dialog', { name: '您对本产品的建议是？', exact: true });
    await expect(dialog.getByRole('textbox')).toHaveAttribute('placeholder', '请提供更多反馈');
    await dialog.getByRole('button', { name: '切换反馈语言', exact: true }).click();
    await expect(dialog.getByRole('button', { name: 'Submit', exact: true })).toBeVisible();
    await expect(
      dialog.getByRole('textbox', { name: 'Provide additional feedback', exact: true }),
    ).toHaveAttribute('placeholder', 'Provide additional feedback');
    await expect(dialog.getByRole('textbox')).toHaveValue('希望增加快捷键');
  });

  for (const mode of ['popup', 'modal']) {
    test(`${mode} 感谢内容动态替换、隐藏按钮及定时关闭后重置`, async ({ page }) => {
      const trigger = page.getByRole('button', { name: `展示反馈完成提示: ${mode}`, exact: true });
      await trigger.click();
      const dialog = page.getByRole('dialog', { name: '感谢您分享建议', exact: true });
      await dialog.getByRole('textbox').fill('感谢示例');
      await dialog.getByRole('button', { name: '提交', exact: true }).click();
      const thanks = page.getByRole('dialog').filter({ hasText: '感谢您的反馈' });
      await expect(thanks.getByText('感谢您的反馈', { exact: true })).toBeVisible();
      await expect(thanks.getByRole('button', { name: '提交', exact: true })).toHaveCount(0);
      await expect(thanks).toBeHidden();
      await trigger.click();
      await expect(dialog.getByRole('textbox')).toHaveValue('');
      await expect(dialog.getByRole('button', { name: '提交', exact: true })).toBeDisabled();
    });
  }
});
