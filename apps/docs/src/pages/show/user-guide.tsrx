import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { PopupUserGuideDemo } from '../../demos/show/user-guide/popup.tsrx';
import { ContainerUserGuideDemo } from '../../demos/show/user-guide/container.tsrx';
import { UserGuideLifecycleDemo } from '../../demos/show/user-guide/lifecycle.tsrx';
import { ModalUserGuideDemo } from '../../demos/show/user-guide/modal.tsrx';

module server {
  import { getDoc } from '../../lib/markdown';
  export async function loadDoc() {
    return getDoc('show/user-guide');
  }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
  '../../src/demos/show/user-guide/container.tsrx': ContainerUserGuideDemo,
  '../../src/demos/show/user-guide/lifecycle.tsrx': UserGuideLifecycleDemo,
  '../../src/demos/show/user-guide/popup.tsrx': PopupUserGuideDemo,
  '../../src/demos/show/user-guide/modal.tsrx': ModalUserGuideDemo,
};

export function UserGuideDocPage() @{
  const doc = trackAsync(() => loadDoc());

  @try {
    // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
    @if (doc.value) {
      <DocsLayout
        category={doc.value.frontmatter.category}
        title={doc.value.title}
        toc={doc.value.toc}
        currentPath="/show/user-guide"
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
