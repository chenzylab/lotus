import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicResizableDemo } from '../../demos/basic/resizable/basic.tsrx';
import { EnableResizableDemo } from '../../demos/basic/resizable/enable.tsrx';
import { ConstraintsResizableDemo } from '../../demos/basic/resizable/constraints.tsrx';
import { GroupResizableDemo } from '../../demos/basic/resizable/group.tsrx';
import { GroupItemsResizableDemo } from '../../demos/basic/resizable/group-items.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('basic/resizable');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/basic/resizable/basic.tsrx': BasicResizableDemo,
    '../../src/demos/basic/resizable/enable.tsrx': EnableResizableDemo,
    '../../src/demos/basic/resizable/constraints.tsrx': ConstraintsResizableDemo,
    '../../src/demos/basic/resizable/group.tsrx': GroupResizableDemo,
    '../../src/demos/basic/resizable/group-items.tsrx': GroupItemsResizableDemo,
};

export function ResizableDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/basic/resizable"
            >
                @for (const fragment of doc.value.fragments; index i) {
                    @if (fragment.type === 'html') {
                        <div class="lotus-docs-markdown" innerHTML={fragment.html} />
                    } @else {
                        <DocDemoCard highlightedSource={fragment.highlightedSource}>
                            <{DEMO_COMPONENTS[fragment.demo.relativePath] ?? MissingDemo} />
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
