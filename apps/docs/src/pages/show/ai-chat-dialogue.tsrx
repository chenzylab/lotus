import { AiStepDemo } from '../../demos/show/ai-chat-dialogue/step.tsrx';
import { AiAnnotationDemo } from '../../demos/show/ai-chat-dialogue/annotation.tsrx';
import { AiPlanDemo } from '../../demos/show/ai-chat-dialogue/plan.tsrx';
import { AiReasoningAnnotationDemo } from '../../demos/show/ai-chat-dialogue/reasoning-annotation.tsrx';
import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicAiChatDialogueDemo } from '../../demos/show/ai-chat-dialogue/basic.tsrx';
import { StreamingAiChatDialogueDemo } from '../../demos/show/ai-chat-dialogue/streaming.tsrx';
import { ReasoningComponentDemo } from '../../demos/show/ai-chat-dialogue/reasoning-component.tsrx';

module server {
  import { getDoc } from '../../lib/markdown';
  export async function loadDoc() {
    return getDoc('show/ai-chat-dialogue');
  }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
  '../../src/demos/show/ai-chat-dialogue/step.tsrx': AiStepDemo,
  '../../src/demos/show/ai-chat-dialogue/annotation.tsrx': AiAnnotationDemo,
  '../../src/demos/show/ai-chat-dialogue/plan.tsrx': AiPlanDemo,
  '../../src/demos/show/ai-chat-dialogue/reasoning-annotation.tsrx': AiReasoningAnnotationDemo,
  '../../src/demos/show/ai-chat-dialogue/basic.tsrx': BasicAiChatDialogueDemo,
  '../../src/demos/show/ai-chat-dialogue/streaming.tsrx': StreamingAiChatDialogueDemo,
  '../../src/demos/show/ai-chat-dialogue/reasoning-component.tsrx': ReasoningComponentDemo,
};

export function AiChatDialogueDocPage() @{
  const doc = trackAsync(() => loadDoc());

  @try {
    // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
    @if (doc.value) {
      <DocsLayout
        category={doc.value.frontmatter.category}
        title={doc.value.title}
        toc={doc.value.toc}
        currentPath="/show/ai-chat-dialogue"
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
