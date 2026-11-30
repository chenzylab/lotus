import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';

module server {
  import { getDoc } from '../../lib/markdown';
  export async function loadDoc() {
    return getDoc('feedback/feedback');
  }
}

import { loadDoc } from server;

import { FeedbackBasicDemo } from '../../demos/feedback/feedback/basic.tsrx';
import { FeedbackTextDemo } from '../../demos/feedback/feedback/text.tsrx';
import { FeedbackRadioDemo } from '../../demos/feedback/feedback/radio.tsrx';
import { FeedbackCheckboxDemo } from '../../demos/feedback/feedback/checkbox.tsrx';
import { FeedbackCustomDemo } from '../../demos/feedback/feedback/custom.tsrx';
import { FeedbackModalDemo } from '../../demos/feedback/feedback/modal.tsrx';
import { FeedbackThanksDemo } from '../../demos/feedback/feedback/thanks.tsrx';

const DEMO_COMPONENTS: Record<string, any> = {
  '../../src/demos/feedback/feedback/basic.tsrx': FeedbackBasicDemo,
  '../../src/demos/feedback/feedback/text.tsrx': FeedbackTextDemo,
  '../../src/demos/feedback/feedback/radio.tsrx': FeedbackRadioDemo,
  '../../src/demos/feedback/feedback/checkbox.tsrx': FeedbackCheckboxDemo,
  '../../src/demos/feedback/feedback/custom.tsrx': FeedbackCustomDemo,
  '../../src/demos/feedback/feedback/modal.tsrx': FeedbackModalDemo,
  '../../src/demos/feedback/feedback/thanks.tsrx': FeedbackThanksDemo,
};

export function FeedbackDocPage() @{
  const doc = trackAsync(() => loadDoc());
  @try {
    @if (doc.value) {
      <DocsLayout
        category={doc.value.frontmatter.category}
        title={doc.value.title}
        toc={doc.value.toc}
        currentPath="/feedback/feedback"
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
