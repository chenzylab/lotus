import { track } from 'ripple';
import { IconArrowRight } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type RenderHintBox = (props: { content: string; index: number; onHintClick: () => void }) => any;

function CustomHintBox({ render, content, index, onHintClick }: { render: RenderHintBox; content: string; index: number; onHintClick: (hint: string) => void }) @{
    const node = track<any>(() => render({ content, index, onHintClick: () => onHintClick(content) }));
    <>{node.value}</>
}

/** 提示区（对齐 Semi Hint）：每条提示点击后作为用户消息发送。默认项用原生按钮，可键盘操作。 */
export function Hint({ hints: hintsProp, onHintClick, renderHintBox, class: className, style }: {
    hints: MaybeTracked<string[]>;
    onHintClick: (hint: string) => void;
    renderHintBox?: RenderHintBox;
    class?: string;
    style?: Record<string, any>;
}) @{
    const hints = track(() => resolveProp(hintsProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);
    const items = track(() => hints.value.map((content, index) => ({ content, index, key: `${index}-${content}` })));

    <section class={['lotus-chat-hints', className ?? ''].filter(Boolean).join(' ')} style={style} aria-label={locale.value.Chat.quickHints}>
        @for (const item of items.value; key item.key) {
            @if (renderHintBox) {
                <CustomHintBox render={renderHintBox} content={item.content} index={item.index} onHintClick={onHintClick} />
            } @else {
                <button type="button" class="lotus-chat-hint-item" onClick={() => onHintClick(item.content)}>
                    <span class="lotus-chat-hint-content">{item.content}</span>
                    <IconArrowRight class="lotus-chat-hint-icon" />
                </button>
            }
        }
    </section>
}
