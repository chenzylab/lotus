import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { PinCodeBasicDemo } from '../../demos/input/pin-code/basic.tsrx';
import { PinCodeMixedDemo } from '../../demos/input/pin-code/mixed.tsrx';
import { PinCodeValidateStatusDemo } from '../../demos/input/pin-code/validate-status.tsrx';
import { PinCodeApiDemo } from '../../demos/input/pin-code/pin-code-api.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('input/pin-code');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/input/pin-code/basic.tsrx': PinCodeBasicDemo,
    '../../src/demos/input/pin-code/mixed.tsrx': PinCodeMixedDemo,
    '../../src/demos/input/pin-code/validate-status.tsrx': PinCodeValidateStatusDemo,
    '../../src/demos/input/pin-code/pin-code-api.tsrx': PinCodeApiDemo,
};

export function PinCodeDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/input/pin-code"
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
