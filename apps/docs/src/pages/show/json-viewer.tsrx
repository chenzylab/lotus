import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicJsonViewerDemo } from '../../demos/show/json-viewer/basic.tsrx';
import { ExpandDepthJsonViewerDemo } from '../../demos/show/json-viewer/expand-depth.tsrx';
import { SizeJsonViewerDemo } from '../../demos/show/json-viewer/size.tsrx';
import { EditableJsonViewerDemo } from '../../demos/show/json-viewer/editable.tsrx';
import { SearchJsonViewerDemo } from '../../demos/show/json-viewer/search.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('show/json-viewer');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/show/json-viewer/basic.tsrx': BasicJsonViewerDemo,
    '../../src/demos/show/json-viewer/expand-depth.tsrx': ExpandDepthJsonViewerDemo,
    '../../src/demos/show/json-viewer/size.tsrx': SizeJsonViewerDemo,
    '../../src/demos/show/json-viewer/editable.tsrx': EditableJsonViewerDemo,
    '../../src/demos/show/json-viewer/search.tsrx': SearchJsonViewerDemo,
};

export function JsonViewerDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/show/json-viewer"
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
