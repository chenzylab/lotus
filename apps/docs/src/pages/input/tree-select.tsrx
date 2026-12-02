import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicTreeSelectDemo } from '../../demos/input/tree-select/basic.tsrx';
import { MultipleTreeSelectDemo } from '../../demos/input/tree-select/multiple.tsrx';
import { SearchTreeSelectDemo } from '../../demos/input/tree-select/search.tsrx';
import { RenderCustomTreeSelectDemo } from '../../demos/input/tree-select/render-custom.tsrx';
import { KeyMapsTreeSelectDemo } from '../../demos/input/tree-select/key-maps.tsrx';
import { TreeSelectFilterFieldDemo } from '../../demos/input/tree-select/filter-field.tsrx';
import { TreeSelectLabelSearchDemo } from '../../demos/input/tree-select/label-search.tsrx';
import { TreeSelectTriggerSearchDemo } from '../../demos/input/tree-select/trigger-search.tsrx';
import { TreeSelectFullLabelSearchDemo } from '../../demos/input/tree-select/full-label-search.tsrx';
import { TreeSelectFullLabelIconDemo } from '../../demos/input/tree-select/full-label-icon.tsrx';
import { TreeSelectDoubleClickDemo } from '../../demos/input/tree-select/double-click.tsrx';
import { TreeSelectFullLabelStableDemo } from '../../demos/input/tree-select/full-label-stable.tsrx';
import { TreeSelectFullLabelExpandDemo } from '../../demos/input/tree-select/full-label-expand.tsrx';
import { TreeSelectFullLabelCheckDemo } from '../../demos/input/tree-select/full-label-check.tsrx';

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
    '../../src/demos/input/tree-select/full-label-check.tsrx': TreeSelectFullLabelCheckDemo,
    '../../src/demos/input/tree-select/full-label-expand.tsrx': TreeSelectFullLabelExpandDemo,
    '../../src/demos/input/tree-select/full-label-stable.tsrx': TreeSelectFullLabelStableDemo,
    '../../src/demos/input/tree-select/double-click.tsrx': TreeSelectDoubleClickDemo,
    '../../src/demos/input/tree-select/full-label-icon.tsrx': TreeSelectFullLabelIconDemo,
    '../../src/demos/input/tree-select/full-label-search.tsrx': TreeSelectFullLabelSearchDemo,
    '../../src/demos/input/tree-select/trigger-search.tsrx': TreeSelectTriggerSearchDemo,
    '../../src/demos/input/tree-select/label-search.tsrx': TreeSelectLabelSearchDemo,
    '../../src/demos/input/tree-select/filter-field.tsrx': TreeSelectFilterFieldDemo,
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
