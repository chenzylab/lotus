import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { ColorPickerBasicDemo } from '../../demos/input/color-picker/basic.tsrx';
import { ColorPickerPopoverDemo } from '../../demos/input/color-picker/popover.tsrx';
import { ColorPickerNoAlphaDemo } from '../../demos/input/color-picker/no-alpha.tsrx';
import { ColorPickerSlotsDemo } from '../../demos/input/color-picker/slots.tsrx';
import { ColorPickerPopoverPropsDemo } from '../../demos/input/color-picker/popover-props.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('input/color-picker');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/input/color-picker/basic.tsrx': ColorPickerBasicDemo,
    '../../src/demos/input/color-picker/popover.tsrx': ColorPickerPopoverDemo,
    '../../src/demos/input/color-picker/no-alpha.tsrx': ColorPickerNoAlphaDemo,
    '../../src/demos/input/color-picker/slots.tsrx': ColorPickerSlotsDemo,
    '../../src/demos/input/color-picker/popover-props.tsrx': ColorPickerPopoverPropsDemo,
};

export function ColorPickerDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/input/color-picker"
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
