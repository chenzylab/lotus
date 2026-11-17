import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicTreeDemo } from '../../demos/navigation/tree/basic.tsrx';
import { MultipleTreeDemo } from '../../demos/navigation/tree/multiple.tsrx';
import { SearchTreeDemo } from '../../demos/navigation/tree/search.tsrx';
import { LazyTreeDemo } from '../../demos/navigation/tree/lazy.tsrx';
import { AdvancedTreeDemo } from '../../demos/navigation/tree/advanced.tsrx';
import { DragTreeDemo } from '../../demos/navigation/tree/drag.tsrx';
import { KeyMapsTreeDemo } from '../../demos/navigation/tree/key-maps.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('navigation/tree');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/navigation/tree/basic.tsrx': BasicTreeDemo,
    '../../src/demos/navigation/tree/multiple.tsrx': MultipleTreeDemo,
    '../../src/demos/navigation/tree/search.tsrx': SearchTreeDemo,
    '../../src/demos/navigation/tree/lazy.tsrx': LazyTreeDemo,
    '../../src/demos/navigation/tree/advanced.tsrx': AdvancedTreeDemo,
    '../../src/demos/navigation/tree/drag.tsrx': DragTreeDemo,
    '../../src/demos/navigation/tree/key-maps.tsrx': KeyMapsTreeDemo,
};

export function TreeDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/navigation/tree"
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
