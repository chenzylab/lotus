import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { DatePickerBasicDemo } from '../../demos/input/date-picker/basic.tsrx';
import { DatePickerRangeDemo } from '../../demos/input/date-picker/range.tsrx';
import { DatePickerTypeVariantsDemo } from '../../demos/input/date-picker/type-variants.tsrx';
import { DatePickerDisabledDatePresetsDemo } from '../../demos/input/date-picker/disabled-date-presets.tsrx';
import { DatePickerInsetInputDemo } from '../../demos/input/date-picker/inset-input.tsrx';
import { DatePickerSlotsDemo } from '../../demos/input/date-picker/slots.tsrx';
import { DatePickerNeedConfirmDemo } from '../../demos/input/date-picker/need-confirm.tsrx';
import { DatePickerTriggerRenderDemo } from '../../demos/input/date-picker/trigger-render.tsrx';
import { DatePickerOffsetDemo } from '../../demos/input/date-picker/offset.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('input/date-picker');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/input/date-picker/basic.tsrx': DatePickerBasicDemo,
    '../../src/demos/input/date-picker/range.tsrx': DatePickerRangeDemo,
    '../../src/demos/input/date-picker/type-variants.tsrx': DatePickerTypeVariantsDemo,
    '../../src/demos/input/date-picker/disabled-date-presets.tsrx': DatePickerDisabledDatePresetsDemo,
    '../../src/demos/input/date-picker/inset-input.tsrx': DatePickerInsetInputDemo,
    '../../src/demos/input/date-picker/slots.tsrx': DatePickerSlotsDemo,
    '../../src/demos/input/date-picker/need-confirm.tsrx': DatePickerNeedConfirmDemo,
    '../../src/demos/input/date-picker/trigger-render.tsrx': DatePickerTriggerRenderDemo,
    '../../src/demos/input/date-picker/offset.tsrx': DatePickerOffsetDemo,
};

export function DatePickerDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/input/date-picker"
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
