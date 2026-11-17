import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicTagInputDemo } from '../../demos/input/tag-input/basic.tsrx';
import { FoldTagInputDemo } from '../../demos/input/tag-input/fold.tsrx';
import { DraggableTagInputDemo } from '../../demos/input/tag-input/draggable.tsrx';
import { MaxLengthTagInputDemo } from '../../demos/input/tag-input/max-length.tsrx';
import { RenderTagItemTagInputDemo } from '../../demos/input/tag-input/render-tag-item.tsrx';
import { TagInputInsetLabelDemo } from '../../demos/input/tag-input/inset-label.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('input/tag-input');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/input/tag-input/basic.tsrx': BasicTagInputDemo,
    '../../src/demos/input/tag-input/fold.tsrx': FoldTagInputDemo,
    '../../src/demos/input/tag-input/draggable.tsrx': DraggableTagInputDemo,
    '../../src/demos/input/tag-input/max-length.tsrx': MaxLengthTagInputDemo,
    '../../src/demos/input/tag-input/render-tag-item.tsrx': RenderTagItemTagInputDemo,
    '../../src/demos/input/tag-input/inset-label.tsrx': TagInputInsetLabelDemo,
};

export function TagInputDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/input/tag-input"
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
