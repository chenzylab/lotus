import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicModalDemo } from '../../demos/show/modal/basic.tsrx';
import { ImperativeModalDemo } from '../../demos/show/modal/imperative.tsrx';
import { CustomFooterModalDemo } from '../../demos/show/modal/custom-footer.tsrx';
import { IconFooterFillModalDemo } from '../../demos/show/modal/icon-footer-fill.tsrx';
import { MotionKeepDomModalDemo } from '../../demos/show/modal/motion-keep-dom.tsrx';
import { PopupContainerModalDemo } from '../../demos/show/modal/popup-container.tsrx';
import { ButtonPropsModalDemo } from '../../demos/show/modal/button-props.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('show/modal');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/show/modal/imperative.tsrx': ImperativeModalDemo,
    '../../src/demos/show/modal/basic.tsrx': BasicModalDemo,
    '../../src/demos/show/modal/custom-footer.tsrx': CustomFooterModalDemo,
    '../../src/demos/show/modal/icon-footer-fill.tsrx': IconFooterFillModalDemo,
    '../../src/demos/show/modal/motion-keep-dom.tsrx': MotionKeepDomModalDemo,
    '../../src/demos/show/modal/popup-container.tsrx': PopupContainerModalDemo,
    '../../src/demos/show/modal/button-props.tsrx': ButtonPropsModalDemo,
};

export function ModalDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/show/modal"
            >
                @for (const fragment of doc.value.fragments; index i) {
                    @if (fragment.type === 'html') {
                        <div class="lotus-docs-markdown" innerHTML={fragment.html} />
                    } @else {
                        const Demo = DEMO_COMPONENTS[fragment.demo.relativePath] ?? MissingDemo;
                        <DocDemoCard highlightedSource={fragment.highlightedSource}>
                            <Demo />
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
