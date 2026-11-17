import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicChatDemo } from '../../demos/show/chat/basic.tsrx';
import { ModeAlignChatDemo } from '../../demos/show/chat/mode-align.tsrx';
import { GenerateChatDemo } from '../../demos/show/chat/generate.tsrx';
import { CustomRenderChatDemo } from '../../demos/show/chat/custom-render.tsrx';
import { UploadChatDemo } from '../../demos/show/chat/upload.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('show/chat');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/show/chat/basic.tsrx': BasicChatDemo,
    '../../src/demos/show/chat/mode-align.tsrx': ModeAlignChatDemo,
    '../../src/demos/show/chat/generate.tsrx': GenerateChatDemo,
    '../../src/demos/show/chat/custom-render.tsrx': CustomRenderChatDemo,
    '../../src/demos/show/chat/upload.tsrx': UploadChatDemo,
};

export function ChatDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/show/chat"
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
