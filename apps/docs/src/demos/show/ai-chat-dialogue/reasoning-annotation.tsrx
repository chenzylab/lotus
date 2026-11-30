import { track } from 'ripple';
import {
  AiChatReasoningBlock,
  AiChatAnnotation,
  MarkdownRender,
  Button,
  resolveProp,
  type AiReasoningContentItem,
  type MaybeTracked,
  type AiAnnotation,
} from '@lotus/ripple';
import { annotationSources } from './annotation.tsrx';

function ReasoningSources({
  item,
  annotation,
}: {
  item: MaybeTracked<AiReasoningContentItem>;
  annotation: MaybeTracked<AiAnnotation[]>;
}) @{
  const text = track(() => (resolveProp(item).summary ?? []).join('\n\n'));
  const selected = track<AiAnnotation[]>([]);
  <div>
    <AiChatAnnotation
      annotation={annotation}
      maxCount={3}
      description="参考资料"
      onClick={(_event, items) => {
        selected.value = items;
      }}
    />
    <MarkdownRender raw={text} />
    <div class="demo-ai-reasoning-sources">
      @for (const source of selected.value; key source) {
        <p>
          <strong>{source.title}</strong>：{source.detail}
        </p>
      }
    </div>
  </div>
}

export function AiReasoningAnnotationDemo() @{
  const annotation = track<AiAnnotation[]>(annotationSources);
  const item = track<AiReasoningContentItem>({
    type: 'reasoning',
    summary: ['先根据**公开资料**核对各项结论。'],
  });
  <div class="demo-ai-reasoning-annotation">
    <AiChatReasoningBlock
      item={item}
      messageStatus="in_progress"
      customRenderer={({ item: current }) => (
        <ReasoningSources item={current} annotation={annotation} />
      )}
    />
    <Button
      onClick={() => {
        annotation.value = [annotationSources[0]!];
        item.value = { type: 'reasoning', summary: ['已缩小范围，保留最相关的资料。'] };
      }}
    >
      更新推理资料
    </Button>
  </div>
}
