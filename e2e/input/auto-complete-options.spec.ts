import { test, expect, type Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

const productionUrl = process.env.AUTOCOMPLETE_OPTIONS_DOC_URL;
const pageErrors = new WeakMap<Page, string[]>();

test.beforeEach(async ({ page }) => {
  const errors: string[] = [];
  pageErrors.set(page, errors);
  page.on('pageerror', error => errors.push(error.message));
  await page.goto(productionUrl || '/');
  if (productionUrl) await page.waitForLoadState('networkidle');
});

test.afterEach(async ({ page }) => {
  expect(pageErrors.get(page)).toEqual([]);
});

async function expectFocusedVisible(page: Page, mode: string) {
  const focused = page.locator(`.demo-autocomplete-panel-${mode} .lotus-auto-complete-option-focused`);
  await expect.poll(() => focused.evaluate(el => {
    const row = el.getBoundingClientRect();
    const list = el.parentElement!.getBoundingClientRect();
    return row.top >= list.top - 1 && row.bottom <= list.bottom + 1;
  })).toBe(true);
}

for (const mode of ['default', 'custom']) {
  test(`${mode} 单项外壳样式可更新和移除，保留选项节点与内置状态`, async ({ page }) => {
    const demo = page.locator(`[data-autocomplete-variant="${mode}"]`);
    await demo.getByRole('textbox').click();
    const panel = page.locator(`.demo-autocomplete-panel-${mode}`);
    const first = panel.getByRole('option').first();
    await expect(first).toHaveClass(/demo-autocomplete-option/);
    await expect(first).toHaveCSS('padding-inline-start', '16px');
    await expect(first).toHaveClass(/lotus-auto-complete-option-focused/);
    await first.evaluate(el => el.setAttribute('data-retained', 'true'));
    await demo.getByRole('button', { name: `更新 ${mode} 配置`, exact: true }).click();
    await expect(first).toContainText('候选 00 新版');
    await expect(first).toHaveClass(/demo-autocomplete-option-updated/);
    await expect(first).toHaveCSS('padding-inline-start', '32px');
    await expect(first).toHaveAttribute('data-retained', 'true');
    await demo.getByRole('button', { name: `移除 ${mode} 样式`, exact: true }).click();
    await expect(first).not.toHaveClass(/demo-autocomplete-option/);
    await expect(first).toHaveCSS('padding-inline-start', '8px');
    await expect(first).toHaveClass(/lotus-auto-complete-option-focused/);
    await expect(panel.getByRole('option').nth(1)).toHaveAttribute('aria-disabled', 'true');
    await expect(panel.getByRole('option').nth(1)).toHaveClass(/lotus-auto-complete-option-disabled/);
    await first.click();
    await expect(demo.getByRole('textbox')).toHaveValue('已选：候选 00 新版');
    await expect(demo.locator('output')).toHaveText('visible:true → select:value-00:true → change:已选：候选 00 新版 → visible:false');
  });

  test(`${mode} 长列表上下键、禁用跳过及首尾回绕始终可见`, async ({ page }) => {
    const demo = page.locator(`[data-autocomplete-variant="${mode}"]`);
    const input = demo.getByRole('textbox');
    await input.click();
    const panel = page.locator(`.demo-autocomplete-panel-${mode}`);
    await expect(panel.locator('ul')).toHaveCSS('max-height', '120px');
    const pageScroll = await page.evaluate(() => window.scrollY);
    for (let index = 0; index < 16; index++) await input.press('ArrowDown');
    await expect(panel.locator('[aria-selected="true"]')).toContainText('候选 17');
    await expectFocusedVisible(page, mode);
    expect(await panel.locator('ul').evaluate(el => el.scrollTop)).toBeGreaterThan(0);
    await input.press('ArrowDown');
    await expect(panel.locator('[aria-selected="true"]')).toContainText('候选 00');
    await expectFocusedVisible(page, mode);
    await input.press('ArrowUp');
    await expect(panel.locator('[aria-selected="true"]')).toContainText('候选 17');
    await expectFocusedVisible(page, mode);
    expect(await page.evaluate(() => window.scrollY)).toBe(pageScroll);
    await input.press('Enter');
    await expect(input).toHaveValue('已选：候选 17');
    await expect(panel).toHaveCount(0);
    await expect(demo.locator('output')).toHaveText('visible:true → select:value-17:true → change:已选：候选 17 → visible:false');
    await input.click();
    await expect(panel.locator('[aria-selected="true"]')).toContainText('候选 17');
    await expectFocusedVisible(page, mode);
  });

  test(`${mode} 数据缩短、当前项禁用与空列表恢复后没有陈旧焦点`, async ({ page }) => {
    const demo = page.locator(`[data-autocomplete-variant="${mode}"]`);
    const input = demo.getByRole('textbox');
    await input.click();
    const panel = page.locator(`.demo-autocomplete-panel-${mode}`);
    for (let index = 0; index < 5; index++) await input.press('ArrowDown');
    await demo.getByRole('button', { name: `缩短 ${mode} 候选`, exact: true }).click();
    await expect(panel.getByRole('option')).toHaveCount(2);
    await expect(panel.locator('[aria-selected="true"]')).toContainText('候选 00');
    await demo.getByRole('button', { name: `恢复 ${mode} 候选`, exact: true }).click();
    await demo.getByRole('button', { name: `禁用 ${mode} 首项`, exact: true }).click();
    await expect(panel.locator('[aria-selected="true"]')).toContainText('候选 02');
    await panel.getByRole('option').first().click({ force: true });
    await expect(panel).toBeVisible();
    await expect(demo.locator('output')).toHaveText('visible:true');
    await demo.getByRole('button', { name: `清空 ${mode} 候选`, exact: true }).click();
    await expect(panel).toHaveCount(0);
    await demo.getByRole('button', { name: `恢复 ${mode} 候选`, exact: true }).click();
    await expect(panel.locator('[aria-selected="true"]')).toContainText('候选 00');
    await input.press('Enter');
    await expect(input).toHaveValue('已选：候选 00');
  });
}

test('列表有可访问名称，获得焦点后仍可用方向键与 Enter 选择', async ({ page }) => {
  const demo = page.locator('[data-autocomplete-variant="default"]');
  await demo.getByRole('textbox').click();
  const list = page.getByRole('listbox', { name: 'default 候选配置 候选建议', exact: true });
  await list.focus();
  await expect(list).toBeFocused();
  await list.press('ArrowDown');
  await expect(list.locator('[aria-selected="true"]')).toHaveText('候选 02');
  await list.press('Enter');
  await expect(demo.getByRole('textbox')).toHaveValue('已选：候选 02');
  await expect(demo.locator('output')).toHaveText('visible:true → select:value-02:true → change:已选：候选 02 → visible:false');
});

for (const mode of ['default', 'custom']) {
  test(`${mode} 候选面板视觉基线`, async ({ page }) => {
    test.skip(!!productionUrl, '生产专项不比较不同应用背景');
    await page.locator(`[data-autocomplete-variant="${mode}"]`).getByRole('textbox').click();
    await page.addStyleTag({ content: '.lotus-back-top { display: none !important; }' });
    await expect(page.locator(`.demo-autocomplete-panel-${mode}`)).toHaveScreenshot(`auto-complete-options-${mode}.png`);
  });
}

test('数据重排后按自定义回填值匹配，滚动到新的索引', async ({ page }) => {
  const demo = page.locator('[data-autocomplete-variant="default"]');
  const input = demo.getByRole('textbox');
  await input.click();
  const panel = page.locator('.demo-autocomplete-panel-default');
  await panel.getByRole('option').first().click();
  await input.click();
  await demo.getByRole('button', { name: '重排 default 候选', exact: true }).click();
  await expect(panel.getByRole('option').last()).toHaveAttribute('aria-selected', 'true');
  await expectFocusedVisible(page, 'default');
  await input.press('Enter');
  await expect(input).toHaveValue('已选：候选 00');
});

for (const mode of ['first', 'none']) {
  test(`异步 ${mode} 候选默认焦点与选择关闭通知`, async ({ page }) => {
    const demo = page.locator(`[data-autocomplete-async="${mode}"]`);
    const input = demo.getByRole('textbox');
    await input.fill('查询');
    const panel = page.locator(`.demo-autocomplete-async-${mode}`);
    await expect(panel.getByRole('option')).toHaveCount(2);
    if (mode === 'first') {
      await expect(panel.getByRole('option').nth(1)).toHaveAttribute('aria-selected', 'true');
      await panel.getByRole('option').first().click({ force: true });
      await expect(demo.locator('output')).toHaveText('visible:true → change:查询');
      await input.press('Enter');
      await expect(input).toHaveValue('查询-result');
      await expect(demo.locator('output')).toHaveText('visible:true → change:查询 → select:查询-result → change:查询-result → visible:false');
    } else {
      await expect(panel.locator('[aria-selected="true"]')).toHaveCount(0);
      await input.press('Enter');
      await expect(input).toHaveValue('查询');
      await expect(demo.locator('output')).toHaveText('visible:true → change:查询 → visible:false');
    }
    await expect(panel).toHaveCount(0);
  });
}

test('候选列表名称随 locale 更新，不与输入框标签混淆', async ({ page }) => {
  const demo = page.locator('[data-autocomplete-option-config]');
  const input = page.getByLabel('default 候选配置', { exact: true });
  await input.click();
  const list = page.locator('.demo-autocomplete-panel-default').getByRole('listbox');
  await expect(list).toHaveAccessibleName('default 候选配置 候选建议');
  await list.evaluate(el => el.setAttribute('data-retained', 'true'));
  await demo.getByRole('button', { name: '切换候选列表语言', exact: true }).click();
  await expect(list).toHaveAccessibleName('default 候选配置 Suggestions');
  await expect(list).toHaveAttribute('data-retained', 'true');
  await expect(input).toHaveValue('');
  await demo.getByRole('button', { name: '切换候选列表语言', exact: true }).click();
  await expect(list).toHaveAccessibleName('default 候选配置 候选建议');
});

test('候选面板区域 axe', async ({ page }) => {
  await page.locator('[data-autocomplete-variant="default"]').getByRole('textbox').click();
  const result = await new AxeBuilder({ page }).include('[data-autocomplete-option-config]').include('.demo-autocomplete-panel-default').disableRules(['color-contrast']).analyze();
  expect(result.violations).toEqual([]);
});

test('候选配置默认视觉基线', async ({ page }) => {
  test.skip(!!productionUrl, '生产专项不比较不同应用背景');
  const demo = page.locator('[data-autocomplete-option-config]');
  await demo.scrollIntoViewIfNeeded();
  await page.addStyleTag({ content: '.lotus-back-top { display: none !important; }' });
  await expect(demo).toHaveScreenshot('auto-complete-option-config-default.png');
});
