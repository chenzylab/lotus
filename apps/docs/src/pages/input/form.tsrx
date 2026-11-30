import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { FormBoundFieldsDemo } from '../../demos/input/form/bound-fields.tsrx';
import { FormComplexFieldsDemo } from '../../demos/input/form/complex-fields.tsrx';
import { FormHelpersDemo } from '../../demos/input/form/helpers.tsrx';
import { FormBasicDemo } from '../../demos/input/form/basic.tsrx';
import { FormRulesDemo } from '../../demos/input/form/rules.tsrx';
import { FormApiDemo } from '../../demos/input/form/form-api.tsrx';
import { FormArrayFieldDemo } from '../../demos/input/form/array-field.tsrx';

module server {
  import { getDoc } from '../../lib/markdown';
  export async function loadDoc() {
    return getDoc('input/form');
  }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
  '../../src/demos/input/form/bound-fields.tsrx': FormBoundFieldsDemo,
  '../../src/demos/input/form/complex-fields.tsrx': FormComplexFieldsDemo,
  '../../src/demos/input/form/helpers.tsrx': FormHelpersDemo,
  '../../src/demos/input/form/basic.tsrx': FormBasicDemo,
  '../../src/demos/input/form/rules.tsrx': FormRulesDemo,
  '../../src/demos/input/form/form-api.tsrx': FormApiDemo,
  '../../src/demos/input/form/array-field.tsrx': FormArrayFieldDemo,
};

// module server 生成的客户端桥接函数是异步 RPC 调用，loadDoc() 不能当同步值
// 直接用，必须走 trackAsync + @try/@pending 异步边界；trackAsync 的声明和对
// 其字段的读取必须都在同一个 @try {} 块的直接子级里（不能再包一层普通组件
// 调用），详见 specs/cross-cutting/foundation-adapter-pattern.md 相关记录。
export function FormDocPage() @{
  const doc = trackAsync(() => loadDoc());

  @try {
    // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
    @if (doc.value) {
      <DocsLayout
        category={doc.value.frontmatter.category}
        title={doc.value.title}
        toc={doc.value.toc}
        currentPath="/input/form"
      >
        @for (const fragment of doc.value.fragments; index i) {
          @if (fragment.type === 'html') {
            <div class="lotus-docs-markdown" innerHTML={fragment.html} />
          } @else {
            const Demo = DEMO_COMPONENTS[fragment.demo.relativePath] ?? MissingDemo;
            <DocDemoCard highlightedSource={fragment.highlightedSource}>
              <Demo />
            </DocDemoCard>
          }
        }
      </DocsLayout>
    }
  } @pending {
    <p>Loading...</p>
  }
}

function MissingDemo() {
  return <p>Demo 未找到</p>;
}
