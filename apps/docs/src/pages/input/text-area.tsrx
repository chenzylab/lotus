import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicTextAreaDemo } from '../../demos/input/text-area/basic.tsrx';
import { AutosizeTextAreaDemo } from '../../demos/input/text-area/autosize.tsrx';
import { CountClearTextAreaDemo } from '../../demos/input/text-area/count-clear.tsrx';
import { LineNumberTextAreaDemo } from '../../demos/input/text-area/line-number.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('input/text-area');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/input/text-area/basic.tsrx': BasicTextAreaDemo,
    '../../src/demos/input/text-area/autosize.tsrx': AutosizeTextAreaDemo,
    '../../src/demos/input/text-area/count-clear.tsrx': CountClearTextAreaDemo,
    '../../src/demos/input/text-area/line-number.tsrx': LineNumberTextAreaDemo,
};

export function TextAreaDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/input/text-area"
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
