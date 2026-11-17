import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicProgressDemo } from '../../demos/feedback/progress/basic.tsrx';
import { CircleProgressDemo } from '../../demos/feedback/progress/circle.tsrx';
import { ControlledProgressDemo } from '../../demos/feedback/progress/controlled.tsrx';
import { IndeterminateProgressDemo } from '../../demos/feedback/progress/indeterminate.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('feedback/progress');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/feedback/progress/basic.tsrx': BasicProgressDemo,
    '../../src/demos/feedback/progress/circle.tsrx': CircleProgressDemo,
    '../../src/demos/feedback/progress/controlled.tsrx': ControlledProgressDemo,
    '../../src/demos/feedback/progress/indeterminate.tsrx': IndeterminateProgressDemo,
};

export function ProgressDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/feedback/progress"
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
