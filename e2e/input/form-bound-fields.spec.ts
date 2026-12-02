import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const url = process.env.FORM_DOC_URL ?? '/';
test.beforeEach(async ({ page }) => {
  await page.goto(url);
  if (process.env.FORM_DOC_URL) await page.waitForLoadState('networkidle');
});

test('绑定字段：值回流、原事件、失焦校验、禁用、重置与卸载', async ({ page }) => {
  const demo = page.locator('.demo-form-bound-fields');
  const title = demo.locator('[data-field="title"] input');
  await title.focus();
  await title.blur();
  await expect(demo.getByRole('alert')).toBeVisible();
  await title.fill('新的标题');
  await title.blur();
  await expect(demo.getByRole('alert')).toHaveCount(0);
  await expect(demo.locator('.demo-form-values')).toContainText('"title":"新的标题"');
  await expect(demo.locator('.demo-form-event')).toContainText('新的标题:input');
  await demo.getByRole('button', { name: '填充绑定字段', exact: true }).click();
  await expect(title).toHaveValue('外部标题');
  await expect(demo.locator('[data-field="count"] input')).toHaveValue('8');
  await expect(demo.locator('[data-field="agree"] input')).toBeChecked();
  await expect(demo.locator('[data-field="radio"] input')).toBeChecked();
  await expect(demo.getByRole('switch')).toBeChecked();
  await expect(demo.locator('[data-field="teams"] input').first()).toBeChecked();
  await expect(demo.locator('[data-field="choice"] input').first()).toBeChecked();
  await expect(demo.locator('[data-field="role"]')).toContainText('管理员');
  await expect(demo.locator('[data-field="tags"]')).toContainText('外部标签');
  await expect(demo.locator('[data-field="pin"] input').first()).toHaveValue('2');
  await demo.getByRole('button', { name: '切换表单禁用' }).click();
  await expect(title).toBeDisabled();
  await expect(demo.locator('[data-field="agree"] input')).toBeDisabled();
  await demo.getByRole('button', { name: '切换表单禁用' }).click();
  await demo.getByRole('button', { name: '重置绑定字段' }).click();
  await expect(title).toHaveValue('');
  await expect(demo.locator('[data-field="count"] input')).toHaveValue('1');
  await expect(demo.locator('[data-field="agree"] input')).not.toBeChecked();
  await demo.getByRole('button', { name: '切换临时字段' }).click();
  await expect(demo.locator('[data-field="temporary"]')).toHaveCount(0);
  await demo.getByRole('button', { name: '读取绑定字段' }).click();
  await expect(demo.locator('.demo-form-values')).not.toContainText('temporary');
  await expect(demo.locator('.demo-form-values')).toContainText('"retained":"表单初值"');
  await demo.getByRole('button', { name: '切换临时字段' }).click();
  await expect(demo.locator('[data-field="retained"] input')).toHaveValue('表单初值');
});

test('复杂控件：外部值、交互写回和文件列表', async ({ page }) => {
  const demo = page.locator('.demo-form-complex-fields');
  await demo.getByRole('button', { name: '填充复杂字段' }).click();
  await expect(demo.locator('[data-field="date"] input')).toHaveValue('2026-11-17');
  await expect(demo.locator('[data-field="time"] input')).toHaveValue('09:30:00');
  await expect(demo.getByRole('slider')).toHaveAttribute('aria-valuenow', '35');
  await expect(demo.locator('[data-field="tree"]')).toContainText('研发部门');
  await expect(demo.locator('[data-field="region"]')).toContainText('杭州');
  await expect(demo.locator('[data-field="files"]')).toContainText('说明.txt');
  await demo.locator('[data-field="date"] input').click();
  await page
    .locator('.lotus-date-picker-panel .lotus-date-picker-day:not(.lotus-date-picker-day-empty)')
    .filter({ hasText: /^5$/ })
    .first()
    .click();
  await expect(demo.locator('.demo-form-date-event')).toHaveText('等待日期操作|string:5');
  await expect(demo.locator('.demo-form-date-value')).toHaveText('Date:5');
  await demo.locator('[data-field="time"] input').fill('10:15:00');
  await demo.locator('[data-field="time"] input').blur();
  await expect(demo.locator('[data-field="time"] input')).toHaveValue('10:15:00');
  await expect(demo.locator('.demo-form-time-value')).toHaveText('Date:10');
  await demo.locator('[data-field="city"] input').fill('南京');
  await expect(demo.locator('.demo-form-complex-values')).toContainText('"city":"南京"');
  await demo.locator('[data-field="city"] input').press('Escape');
  await demo.locator('[data-field="tree"] [role=combobox]').click();
  await page
    .locator('.lotus-tree-select-panel')
    .getByRole('treeitem', { name: '设计部门' })
    .locator('.lotus-tree-select-node-content')
    .click();
  await expect(demo.locator('.demo-form-complex-values')).toContainText('"tree":"design"');
  await demo.locator('[data-field="treeMany"] [role=combobox]').click();
  await page
    .locator('.lotus-tree-select-panel:visible')
    .getByRole('treeitem', { name: '设计部门' })
    .locator('.lotus-checkbox')
    .click();
  await expect(demo.locator('.demo-form-complex-values')).toContainText('"treeMany":["design"]');
  await page.keyboard.press('Escape');
  await demo.locator('[data-field="treeMany"] .lotus-tree-select-tag-remove').click();
  await expect(demo.locator('.demo-form-complex-values')).toContainText('"treeMany":[]');
  await demo.locator('[data-field="region"] [role=combobox]').click();
  await page.getByRole('menuitem', { name: '华东', exact: true }).click();
  await page.getByRole('menuitem', { name: '杭州', exact: true }).click();
  await expect(demo.locator('.demo-form-complex-values')).toContainText(
    '"region":["east","hangzhou"]',
  );
  await demo.locator('[data-field="rating"] [role=radio]').nth(3).click();
  await expect(demo.locator('.demo-form-complex-values')).toContainText('"rating":4');
  await demo.getByRole('slider').focus();
  await page.keyboard.press('ArrowRight');
  await expect(demo.locator('.demo-form-complex-values')).toContainText('"slider":36');
  await demo
    .locator('[data-field="files"] input[type=file]')
    .first()
    .setInputFiles({ name: '新增.txt', mimeType: 'text/plain', buffer: Buffer.from('form') });
  await expect(demo.locator('.demo-form-complex-values')).toContainText('新增.txt');
  await demo.getByRole('button', { name: '重置复杂字段' }).click();
  await expect(demo.locator('[data-field="date"] input')).toHaveValue('');
  await expect(demo.locator('[data-field="files"] .lotus-upload-file-card')).toHaveCount(0);
});

test('字段实际交互：布尔、分组、文本、标签与验证码写回', async ({ page }) => {
  const demo = page.locator('.demo-form-bound-fields');
  const output = demo.locator('.demo-form-values');
  await demo.locator('[data-field="notes"] textarea').fill('备注内容');
  await expect(output).toContainText('"notes":"备注内容"');
  await demo.locator('[data-field="count"] input').fill('12');
  await demo.locator('[data-field="count"] input').blur();
  await expect(output).toContainText('"count":12');
  await demo.locator('[data-field="agree"] .lotus-checkbox').click();
  await expect(output).toContainText('"agree":true');
  await demo.locator('[data-field="radio"] .lotus-radio').click();
  await expect(output).toContainText('"radio":true');
  await demo.getByRole('switch').click();
  await expect(output).toContainText('"enabled":true');
  await demo.locator('[data-field="teams"] .lotus-checkbox').first().click();
  await expect(output).toContainText('"teams":["dev"]');
  await demo.locator('[data-field="choice"] .lotus-radio').first().click();
  await expect(output).toContainText('"choice":"a"');
  await demo.locator('[data-field="role"] [role=combobox]').click();
  await page
    .locator('.lotus-popover:not(.lotus-popover-leave)')
    .getByRole('option', { name: '管理员', exact: true })
    .click();
  await expect(output).toContainText('"role":"admin"');
  await demo.locator('[data-field="tags"] input').fill('新标签');
  await demo.locator('[data-field="tags"] input').press('Enter');
  await expect(output).toContainText('"tags":["新标签"]');
  await demo.locator('[data-field="pin"] input').first().fill('1');
  await expect(output).toContainText('"pin":"1"');
});

test('辅助组件：组合错误聚合、卸载清理与独立帮助文本', async ({ page }) => {
  const demo = page.locator('.demo-form-helpers');
  await expect(demo.getByRole('alert')).toHaveText('独立错误一, 独立错误二');
  await expect(demo.locator('.lotus-form-label-optional')).toContainText('可选');
  await demo.getByRole('button', { name: '切换标签语言' }).click();
  await expect(demo.locator('.lotus-form-label-optional')).toContainText('optional');
  await demo.getByRole('button', { name: '显示帮助信息' }).click();
  await expect(demo.getByText('独立帮助信息')).toBeVisible();
  await demo.getByRole('button', { name: '校验组合字段' }).click();
  await expect(demo.getByRole('alert')).toContainText('请输入联系人');
  await expect(demo.getByRole('alert')).toContainText('请输入联系电话');
  const contact = demo.getByPlaceholder('联系人', { exact: true });
  const errorId = await demo.getByRole('alert').getAttribute('id');
  await expect(contact).toHaveAttribute('aria-errormessage', errorId!);
  await contact.fill('某位联系人');
  await contact.blur();
  await expect(demo.getByRole('alert')).not.toContainText('请输入联系人,');
  await demo.getByRole('button', { name: '切换组合字段' }).click();
  await expect(demo.getByRole('alert')).toHaveCount(0);
});

test('默认外观与无障碍', async ({ page }) => {
  const demo = page.locator('.demo-form-bound-fields');
  await expect(demo.locator('.demo-form-note-label')).toHaveCSS('font-weight', '600');
  await expect(demo.locator('.demo-form-note-label')).toHaveCSS('width', '160px');
  await expect(demo.locator('.demo-form-note-label')).toHaveCSS('text-align', 'end');
  await demo.locator('[data-field="pin"] input').first().focus();
  // 全页固定 BackTop 不属于表单；长元素截图调整视口时会把它截入右下角。
  await page.addStyleTag({ content: '.lotus-back-top { visibility: hidden !important; }' });
  await expect(demo).toHaveScreenshot('form-bound-fields-default.png');
  const results = await new AxeBuilder({ page })
    .include('.demo-form-bound-fields')
    .include('.demo-form-complex-fields')
    .include('.demo-form-helpers')
    .disableRules(['color-contrast'])
    .analyze();
  expect(results.violations).toEqual([]);
});
