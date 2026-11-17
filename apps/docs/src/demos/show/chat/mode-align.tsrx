import { track } from 'ripple';
import { Chat, RadioGroup, Radio, Space, type ChatMessage } from '@lotus/ripple';

const ROLE_CONFIG = {
    user: { name: '我' },
    assistant: { name: 'lotus 助手' },
    system: { name: '系统' },
};

export function ModeAlignChatDemo() @{
    const mode = track<'bubble' | 'noBubble' | 'userBubble'>('bubble');
    const align = track<'leftRight' | 'leftAlign'>('leftRight');
    const chats = track<ChatMessage[]>([
        { id: 'm-1', role: 'user', content: '左右对齐和左对齐有什么区别？', status: 'complete' },
        { id: 'm-2', role: 'assistant', content: 'leftRight 时用户消息在右侧；leftAlign 时所有消息都在左侧。', status: 'complete' },
    ]);

    <div>
        <Space vertical align="start" style={{ marginBottom: '12px' }}>
            <RadioGroup type="button" value={mode} onChange={(v) => { mode.value = v as typeof mode.value; }} aria-label="气泡模式">
                <Radio value="bubble">bubble</Radio>
                <Radio value="noBubble">noBubble</Radio>
                <Radio value="userBubble">userBubble</Radio>
            </RadioGroup>
            <RadioGroup type="button" value={align} onChange={(v) => { align.value = v as typeof align.value; }} aria-label="对齐方式">
                <Radio value="leftRight">leftRight</Radio>
                <Radio value="leftAlign">leftAlign</Radio>
            </RadioGroup>
        </Space>
        <div style={{ height: '320px', border: '1px solid var(--lotus-color-border)', borderRadius: 'var(--lotus-border-radius-medium)' }}>
            @for (const key of [`${mode.value}-${align.value}`]; key key) {
                <Chat chats={chats} mode={mode.value} align={align.value} roleConfig={ROLE_CONFIG} onChatsChange={(next) => { chats.value = next; }} />
            }
        </div>
    </div>
}
