import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { RatingBasicDemo } from '../../demos/input/rating/basic.tsrx';
import { RatingHalfDemo } from '../../demos/input/rating/half.tsrx';
import { RatingSizeDisabledDemo } from '../../demos/input/rating/size-disabled.tsrx';
import { RatingTooltipsDemo } from '../../demos/input/rating/tooltips.tsrx';
import { RatingApiDemo } from '../../demos/input/rating/rating-api.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('input/rating');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/input/rating/basic.tsrx': RatingBasicDemo,
    '../../src/demos/input/rating/half.tsrx': RatingHalfDemo,
    '../../src/demos/input/rating/size-disabled.tsrx': RatingSizeDisabledDemo,
    '../../src/demos/input/rating/tooltips.tsrx': RatingTooltipsDemo,
    '../../src/demos/input/rating/rating-api.tsrx': RatingApiDemo,
};

export function RatingDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/input/rating"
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
