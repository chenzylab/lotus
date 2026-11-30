import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicAiChatInputDemo } from '../../demos/show/ai-chat-input/basic.tsrx';
import { SkillsAiChatInputDemo } from '../../demos/show/ai-chat-input/skills.tsrx';
import { ConfigureComponentsDemo } from '../../demos/show/ai-chat-input/configure-components.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('show/ai-chat-input');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/show/ai-chat-input/basic.tsrx': BasicAiChatInputDemo,
    '../../src/demos/show/ai-chat-input/skills.tsrx': SkillsAiChatInputDemo,
    '../../src/demos/show/ai-chat-input/configure-components.tsrx': ConfigureComponentsDemo,
};

export function AiChatInputDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/show/ai-chat-input"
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
