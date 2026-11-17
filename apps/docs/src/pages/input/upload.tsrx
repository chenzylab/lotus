import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicUploadDemo } from '../../demos/input/upload/basic.tsrx';
import { PictureUploadDemo } from '../../demos/input/upload/picture.tsrx';
import { LimitUploadDemo } from '../../demos/input/upload/limit.tsrx';
import { AdvancedHooksUploadDemo } from '../../demos/input/upload/advanced-hooks.tsrx';
import { UploadCustomTriggerDemo } from '../../demos/input/upload/custom-trigger.tsrx';
import { UploadCropDemo } from '../../demos/input/upload/crop.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('input/upload');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/input/upload/basic.tsrx': BasicUploadDemo,
    '../../src/demos/input/upload/picture.tsrx': PictureUploadDemo,
    '../../src/demos/input/upload/limit.tsrx': LimitUploadDemo,
    '../../src/demos/input/upload/advanced-hooks.tsrx': AdvancedHooksUploadDemo,
    '../../src/demos/input/upload/custom-trigger.tsrx': UploadCustomTriggerDemo,
    '../../src/demos/input/upload/crop.tsrx': UploadCropDemo,
};

export function UploadDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/input/upload"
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
