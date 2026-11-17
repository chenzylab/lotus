import { test, expect } from '@playwright/test';

test.describe('MarkdownRender', () => {
  test('标题渲染为对应的 h1 元素', async ({ page }) => {
    await page.goto('/');
    const root = page.locator('.demo-markdown-render');
    await expect(root.locator('h1')).toHaveText('标题一');
  });

  test('加粗/斜体/链接渲染为 strong/em/a 元素', async ({ page }) => {
    await page.goto('/');
    const root = page.locator('.demo-markdown-render');
    await expect(root.locator('strong')).toHaveText('加粗');
    await expect(root.locator('em')).toHaveText('斜体');
    const link = root.locator('a');
    await expect(link).toHaveText('链接');
    await expect(link).toHaveAttribute('href', 'https://example.com');
  });

  test('无序列表渲染为 ul > li', async ({ page }) => {
    await page.goto('/');
    const root = page.locator('.demo-markdown-render');
    const items = root.locator('ul > li');
    // compileToHast 异步编译（unified/remark 生态动态 import + 编译耗时），
    // 先等待列表项数量达到预期再读取文本快照——allTextContents() 本身不带
    // Playwright 的 auto-retry 轮询，在编译尚未完成时会立即返回空数组，
    // 必须先用 toHaveCount 这类会重试的断言等编译结果落地。
    await expect(items).toHaveCount(2);
    await expect(items.nth(0)).toHaveText('列表项一');
    await expect(items.nth(1)).toHaveText('列表项二');
  });

  test('GFM 表格语法渲染为完整 Table 组件（对齐 Semi markdownRender/components/table.tsx，非原生 table+CSS）', async ({ page }) => {
    await page.goto('/');
    const root = page.locator('.demo-markdown-render');
    const table = root.locator('table');
    await expect(table).toBeVisible();
    await expect(table).toHaveClass(/lotus-table/);
    await expect(table.locator('th').nth(0)).toHaveText('姓名');
    await expect(table.locator('th').nth(1)).toHaveText('年龄');
    const rows = table.locator('tbody tr');
    await expect(rows).toHaveCount(2);
    await expect(rows.nth(0).locator('td').nth(0)).toHaveText('张三');
  });

  test('标题/段落/链接复用 Typography 组件渲染（对齐 Semi markdownRender/components 设计）', async ({ page }) => {
    await page.goto('/');
    const root = page.locator('.demo-markdown-render');
    await expect(root.locator('h1')).toHaveClass(/lotus-typography-title-h1/);
    await expect(root.locator('a').first()).toHaveClass(/lotus-typography-link/);
  });

  test('图片渲染为 Image 组件并展示 alt 文案（对齐 Semi markdownRender/components/img.tsx）', async ({ page }) => {
    await page.goto('/');
    const root = page.locator('.demo-markdown-render');
    const imageWrap = root.locator('.lotus-markdown-render-image');
    await expect(imageWrap).toBeVisible();
    const image = imageWrap.locator('img');
    await expect(image).toHaveAttribute('src', '/images/markdown-example.svg');
    await expect.poll(() => image.evaluate((el: HTMLImageElement) => el.complete && el.naturalWidth > 0)).toBe(true);
    await expect(imageWrap.locator('.lotus-markdown-render-image-alt')).toHaveText('示例图片');
  });

  test('围栏代码块复用 CodeHighlight 组件渲染语法高亮（含 language-* 类与 token）', async ({ page }) => {
    await page.goto('/');
    const root = page.locator('.demo-markdown-render');
    const code = root.locator('.lotus-code-highlight pre > code');
    await expect(code).toHaveClass(/language-ts/);
    await expect(code).toContainText('function greet');
    const tokenCount = await code.locator('.token').count();
    expect(tokenCount).toBeGreaterThan(0);
  });

  test('行内代码渲染为 span.lotus-markdown-render-simple-code（不经过 CodeHighlight）', async ({ page }) => {
    await page.goto('/');
    const root = page.locator('.demo-markdown-render');
    const inlineCode = root.locator('.lotus-markdown-render-simple-code');
    await expect(inlineCode).toHaveText('const a = 1');
  });

  test('引用块渲染为 blockquote', async ({ page }) => {
    await page.goto('/');
    const root = page.locator('.demo-markdown-render');
    await expect(root.locator('blockquote')).toContainText('引用文本示例');
  });

  test('markdown 源码内嵌的 <script> 标签被架构级丢弃，不出现在 DOM 里也不执行（XSS 防护核心行为）', async ({ page }) => {
    const dialogs: string[] = [];
    page.on('dialog', (dialog) => {
      dialogs.push(dialog.message());
      void dialog.dismiss();
    });
    await page.goto('/');
    const root = page.locator('.demo-markdown-render');
    await expect(root.locator('h1')).toBeVisible();

    const scriptCount = await root.locator('script').count();
    expect(scriptCount).toBe(0);
    const html = await root.innerHTML();
    expect(html).not.toContain('<script');
    expect(html.toLowerCase()).not.toContain('alert(');
    expect(dialogs).toEqual([]);
  });

  test('components 按标签名覆盖渲染：a 收到 href 与子内容，code 收到 className 与纯文本（含 pre>code 代码块）', async ({ page }) => {
    await page.goto('/');
    const md = page.locator('.demo-markdown-components');
    const link = md.locator('a.demo-md-custom-link');
    await expect(link).toHaveAttribute('href', 'https://example.com/x');
    await expect(link).toHaveText('链接');
    const codes = md.locator('code.demo-md-custom-code');
    await expect(codes).toHaveCount(2);
    await expect(codes.nth(0)).toHaveText('inline');
    await expect(codes.nth(1)).toHaveAttribute('data-lang', 'language-js');
    await expect(codes.nth(1)).toHaveText('const x = 1;');
    // 覆盖 code 时跳过外层 pre 与内置 CodeHighlight
    await expect(md.locator('pre')).toHaveCount(0);
  });
});
