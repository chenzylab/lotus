import { cpSync, mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

// 保持 Markdown 中相对 demo 引用的目录关系，供生产 SSR 读取和高亮源码。
const root = new URL('../', import.meta.url);
for (const directory of ['docs', 'src/demos']) {
  const destination = new URL(`dist/${directory}/`, root);
  mkdirSync(fileURLToPath(destination), { recursive: true });
  cpSync(new URL(`${directory}/`, root), destination, { recursive: true });
}
