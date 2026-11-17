import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicTimePickerDemo } from '../../demos/input/time-picker/basic.tsrx';
import { RangeTimePickerDemo } from '../../demos/input/time-picker/range.tsrx';
import { DisabledOptionsTimePickerDemo } from '../../demos/input/time-picker/disabled-options.tsrx';
import { TriggerRenderTimePickerDemo } from '../../demos/input/time-picker/trigger-render.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('input/time-picker');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/input/time-picker/basic.tsrx': BasicTimePickerDemo,
    '../../src/demos/input/time-picker/range.tsrx': RangeTimePickerDemo,
    '../../src/demos/input/time-picker/disabled-options.tsrx': DisabledOptionsTimePickerDemo,
    '../../src/demos/input/time-picker/trigger-render.tsrx': TriggerRenderTimePickerDemo,
};

export function TimePickerDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/input/time-picker"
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
