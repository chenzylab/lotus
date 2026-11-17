import { test, expect } from '@playwright/test';

// 回归防护：tsrx 的 scoped style 只给"本组件模板里写出的元素"加作用域 hash。
// 样式写在父组件、元素却由同文件子组件 / 其它组件 / 图标渲染时，规则形如 `.lotus-x.tsrx-abc`
// 而元素上没有 tsrx-abc，样式静默失效（2026-10-16 修了 Tree/Tabs/Nav/Steps/Table/Spin 等十余处）。
// 这里收集页面样式表中所有 `.lotus-*.tsrx-*` 组合，找出带该 class 却不带对应 hash 的元素。
test('playground 上所有带作用域规则的 lotus class 都命中了对应元素', async ({ page }) => {
  await page.goto('/');
  const mismatched = await page.evaluate(() => {
    // 复合选择器（如 `.a.b.tsrx-x`）：元素带齐 a、b 才算目标，缺 tsrx-x 即未命中
    const compounds = new Map<string, { classes: string[]; hashes: Set<string> }>();
    const visit = (rules: CSSRuleList) => {
      for (const rule of Array.from(rules)) {
        const grouping = rule as CSSGroupingRule;
        const style = rule as CSSStyleRule;
        if (grouping.cssRules && !style.selectorText) { visit(grouping.cssRules); continue; }
        if (!style.selectorText) continue;
        for (const m of style.selectorText.matchAll(/((?:\.lotus-[\w-]+)+)\.(tsrx-\w+)/g)) {
          const classes = m[1].split('.').filter(Boolean);
          const key = classes.join('.');
          if (!compounds.has(key)) compounds.set(key, { classes, hashes: new Set() });
          compounds.get(key)!.hashes.add(m[2]);
        }
      }
    };
    for (const sheet of Array.from(document.styleSheets)) {
      try { visit(sheet.cssRules); } catch { /* 跨域样式表不可读 */ }
    }
    const bad = new Set<string>();
    for (const [key, { classes, hashes }] of compounds) {
      for (const el of Array.from(document.getElementsByClassName(classes.join(' ')))) {
        if (!Array.from(el.classList).some((x) => hashes.has(x))) { bad.add(key); break; }
      }
    }
    return [...bad].sort();
  });
  expect(mismatched).toEqual([]);
});
