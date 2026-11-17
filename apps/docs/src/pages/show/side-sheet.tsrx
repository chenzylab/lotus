import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicSideSheetDemo } from '../../demos/show/side-sheet/basic.tsrx';
import { PlacementLeftSideSheetDemo } from '../../demos/show/side-sheet/placement-left.tsrx';
import { CloseIconMotionSideSheetDemo } from '../../demos/show/side-sheet/close-icon-motion.tsrx';
import { PopupContainerSideSheetDemo } from '../../demos/show/side-sheet/popup-container.tsrx';
import { VerticalWidthSideSheetDemo } from '../../demos/show/side-sheet/vertical-width.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('show/side-sheet');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/show/side-sheet/basic.tsrx': BasicSideSheetDemo,
    '../../src/demos/show/side-sheet/placement-left.tsrx': PlacementLeftSideSheetDemo,
    '../../src/demos/show/side-sheet/close-icon-motion.tsrx': CloseIconMotionSideSheetDemo,
    '../../src/demos/show/side-sheet/popup-container.tsrx': PopupContainerSideSheetDemo,
    '../../src/demos/show/side-sheet/vertical-width.tsrx': VerticalWidthSideSheetDemo,
};

export function SideSheetDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/show/side-sheet"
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
