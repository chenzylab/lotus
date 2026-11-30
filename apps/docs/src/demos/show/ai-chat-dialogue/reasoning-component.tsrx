import { track } from 'ripple';
import { AiChatReasoningBlock, Button, Space, type AiReasoningContentItem, type AiMessageStatus } from '@lotus/ripple';

export function ReasoningComponentDemo() @{
    const item = track<AiReasoningContentItem>({ type: 'reasoning', summary: ['先核对需求，再比较可行方案。'] });
    const status = track<AiMessageStatus>('in_progress');

    <Space vertical align="start" class="demo-public-reasoning">
        <AiChatReasoningBlock item={item} messageStatus={status} />
        <Button onClick={() => {
            item.value = { type: 'reasoning', summary: ['核对完成，已选择适合当前需求的方案。'] };
            status.value = 'completed';
        }}>完成独立推理</Button>
    </Space>
}
