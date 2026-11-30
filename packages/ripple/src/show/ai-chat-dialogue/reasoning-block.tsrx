import { track } from 'ripple';
import type { AiReasoningContentItem, AiMessageStatus } from '@lotus/foundation/show/ai-chat-dialogue';
import { Collapse } from '../collapse/index.tsrx';
import { CollapsePanel } from '../collapse/panel.tsrx';
import { MarkdownRender } from '../markdown-render/index.tsrx';
import { IconAiSearchLevel2, IconAiLoading } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface ReasoningBlockProps {
    item: MaybeTracked<AiReasoningContentItem>;
    /** 消息整体状态：非 completed 时默认展开（AI 仍在"思考中"，过程可感知原则）。 */
    messageStatus?: MaybeTracked<AiMessageStatus>;
    customRenderer?: (props: Omit<ReasoningBlockProps, 'customRenderer'>) => any;
}

/**
 * AI 推理（thinking）过程折叠块，直接复用已有 Collapse 承载展开/折叠语义
 * （对齐 Semi ReasoningWidget：默认展开条件是 `status !== 'completed'`）。
 */
export function ReasoningBlock({ item: itemProp, messageStatus: messageStatusProp, customRenderer }: ReasoningBlockProps) @{
    const item = track(() => resolveProp(itemProp));
    const messageStatus = track(() => resolveProp(messageStatusProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const isThinking = track<boolean>(() => messageStatus.value !== undefined && messageStatus.value !== 'completed');
    const text = track<string>(() => (item.value.summary ?? item.value.content ?? []).join('\n\n'));
    const custom = track(() => customRenderer ? customRenderer({ item, messageStatus }) : undefined);

    <>
        <div class="lotus-ai-reasoning">
            <Collapse defaultActiveKey={isThinking.value ? 'reasoning' : undefined}>
                <CollapsePanel itemKey="reasoning" header={
                    <span class="lotus-ai-reasoning-header">
                        {isThinking.value ? <IconAiLoading /> : <IconAiSearchLevel2 />}
                        <span>{isThinking.value ? locale.value.AiChatDialogue.thinking : locale.value.AiChatDialogue.thoughtCompleted}</span>
                    </span>
                }>
                    <div class="lotus-ai-reasoning-content">
                        @if (customRenderer) {
                            <div class="lotus-ai-reasoning-custom">{custom.value}</div>
                        } @else {
                            <MarkdownRender raw={text} />
                        }
                    </div>
                </CollapsePanel>
            </Collapse>
        </div>

        <style>
            .lotus-ai-reasoning {
                margin-bottom: 8px;
            }

            .lotus-ai-reasoning-header {
                display: inline-flex;
                align-items: center;
                gap: 6px;
                color: var(--lotus-color-text-2);
                font-size: 13px;
            }

            .lotus-ai-reasoning-content {
                color: var(--lotus-color-text-2);
                font-size: 13px;
                padding-inline-start: 4px;
                border-inline-start: 2px solid var(--lotus-color-border);
            }
        </style>
    </>
}
