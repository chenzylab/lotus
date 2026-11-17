import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicAnchorDemo } from '../../demos/navigation/anchor/basic.tsrx';
import { NestedAnchorDemo } from '../../demos/navigation/anchor/nested.tsrx';
import { DeclarativeAnchorDemo } from '../../demos/navigation/anchor/declarative.tsrx';
import { AdvancedAnchorDemo } from '../../demos/navigation/anchor/advanced.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('navigation/anchor');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/navigation/anchor/basic.tsrx': BasicAnchorDemo,
    '../../src/demos/navigation/anchor/nested.tsrx': NestedAnchorDemo,
    '../../src/demos/navigation/anchor/declarative.tsrx': DeclarativeAnchorDemo,
    '../../src/demos/navigation/anchor/advanced.tsrx': AdvancedAnchorDemo,
};

export function AnchorDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/navigation/anchor"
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
