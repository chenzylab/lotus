import { track } from 'ripple';
import { Chat, type ChatMessage } from '@lotus/ripple';

const ROLE_CONFIG = {
    user: { name: '我' },
    assistant: { name: 'lotus 助手' },
    system: { name: '系统' },
};

export function BasicChatDemo() @{
    const chats = track<ChatMessage[]>([
        { id: 'b-1', role: 'system', content: '欢迎使用 lotus 聊天组件', status: 'complete' },
        { id: 'b-2', role: 'user', content: '给我一段 **Markdown** 示例', status: 'complete' },
        { id: 'b-3', role: 'assistant', content: '消息内容按 Markdown 渲染：\n\n- 列表项\n- `行内代码`\n\n```ts\nconst greeting = "hello";\n```', status: 'complete' },
    ]);

    <div style={{ height: '480px', border: '1px solid var(--lotus-color-border)', borderRadius: 'var(--lotus-border-radius-medium)' }}>
        <Chat
            chats={chats}
            roleConfig={ROLE_CONFIG}
            onChatsChange={(next) => { chats.value = next; }}
            onMessageSend={() => {
                // 模拟回复
                setTimeout(() => {
                    chats.value = [...chats.value, { id: `b-${Date.now()}`, role: 'assistant', content: '收到！', status: 'complete' }];
                }, 400);
            }}
        />
    </div>
}
