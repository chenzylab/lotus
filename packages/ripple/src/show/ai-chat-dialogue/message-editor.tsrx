import { track, untrack } from 'ripple';
import { extractPlainText, type AiChatMessage } from '@lotus/foundation/show/ai-chat-dialogue';
import { TextArea } from '../../input/text-area/index.tsrx';
import { Button } from '../../basic/button/index.tsrx';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface MessageEditorProps {
    message: MaybeTracked<AiChatMessage>;
    onSave: (content: string) => void;
    onCancel: () => void;
}

/**
 * 消息编辑态的默认 UI：TextArea + 保存/取消。`messageEditRender` 传入时由
 * 调用方完全接管这块渲染（用于对接 AIChatInput 这类富编辑器），本组件只是
 * 未传时的默认回退实现。
 */
export function MessageEditor({ message: messageProp, onSave, onCancel }: MessageEditorProps) @{
    const message = track(() => resolveProp(messageProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const draft = track<string>(() => extractPlainText(message.value.content), undefined, true);

    function handleSave() {
        onSave(untrack(() => draft.value));
    }

    <>
        <div class="lotus-ai-message-editor">
            <TextArea value={draft} autosize={true} onChange={(value: string) => { draft.value = value; }} />
            <div class="lotus-ai-message-editor-actions">
                <Button theme="light" size="small" onClick={onCancel}>{locale.value.AiChatDialogue.cancel}</Button>
                <Button theme="solid" size="small" onClick={handleSave}>{locale.value.AiChatDialogue.save}</Button>
            </div>
        </div>

        <style>
            .lotus-ai-message-editor {
                display: flex;
                flex-direction: column;
                gap: 8px;
            }

            .lotus-ai-message-editor-actions {
                display: flex;
                justify-content: flex-end;
                gap: 8px;
            }
        </style>
    </>
}
