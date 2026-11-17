import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicTreeSelectDemo } from '../../demos/input/tree-select/basic.tsrx';
import { MultipleTreeSelectDemo } from '../../demos/input/tree-select/multiple.tsrx';
import { SearchTreeSelectDemo } from '../../demos/input/tree-select/search.tsrx';
import { RenderCustomTreeSelectDemo } from '../../demos/input/tree-select/render-custom.tsrx';
import { KeyMapsTreeSelectDemo } from '../../demos/input/tree-select/key-maps.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('input/tree-select');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/input/tree-select/basic.tsrx': BasicTreeSelectDemo,
    '../../src/demos/input/tree-select/multiple.tsrx': MultipleTreeSelectDemo,
    '../../src/demos/input/tree-select/search.tsrx': SearchTreeSelectDemo,
    '../../src/demos/input/tree-select/render-custom.tsrx': RenderCustomTreeSelectDemo,
    '../../src/demos/input/tree-select/key-maps.tsrx': KeyMapsTreeSelectDemo,
};

export function TreeSelectDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/input/tree-select"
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
