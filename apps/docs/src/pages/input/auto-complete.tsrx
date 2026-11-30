import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { AutoCompleteBasicDemo } from '../../demos/input/auto-complete/basic.tsrx';
import { AutoCompleteActiveFirstDemo } from '../../demos/input/auto-complete/active-first.tsrx';
import { AutoCompleteAdvancedDemo } from '../../demos/input/auto-complete/advanced.tsrx';
import { AutoCompleteOptionConfigDemo } from '../../demos/input/auto-complete/option-config.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('input/auto-complete');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/input/auto-complete/basic.tsrx': AutoCompleteBasicDemo,
    '../../src/demos/input/auto-complete/active-first.tsrx': AutoCompleteActiveFirstDemo,
    '../../src/demos/input/auto-complete/advanced.tsrx': AutoCompleteAdvancedDemo,
    '../../src/demos/input/auto-complete/option-config.tsrx': AutoCompleteOptionConfigDemo,
};

export function AutoCompleteDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/input/auto-complete"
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
