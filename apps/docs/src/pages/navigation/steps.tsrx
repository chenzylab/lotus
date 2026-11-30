import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicStepsDemo } from '../../demos/navigation/steps/basic.tsrx';
import { FillStepsDemo } from '../../demos/navigation/steps/fill.tsrx';
import { VerticalErrorStepsDemo } from '../../demos/navigation/steps/vertical-error.tsrx';
import { NavStepsDemo } from '../../demos/navigation/steps/nav.tsrx';
import { CustomIconStepsDemo } from '../../demos/navigation/steps/custom-icon.tsrx';
import { StepItemInteractionDemo } from '../../demos/navigation/steps/item-interaction.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('navigation/steps');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/navigation/steps/basic.tsrx': BasicStepsDemo,
    '../../src/demos/navigation/steps/fill.tsrx': FillStepsDemo,
    '../../src/demos/navigation/steps/vertical-error.tsrx': VerticalErrorStepsDemo,
    '../../src/demos/navigation/steps/nav.tsrx': NavStepsDemo,
    '../../src/demos/navigation/steps/custom-icon.tsrx': CustomIconStepsDemo,
    '../../src/demos/navigation/steps/item-interaction.tsrx': StepItemInteractionDemo,
};

export function StepsDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/navigation/steps"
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
