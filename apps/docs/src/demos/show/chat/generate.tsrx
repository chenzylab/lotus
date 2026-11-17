import { track } from 'ripple';
import { Chat, type ChatMessage } from '@lotus/ripple';

const ROLE_CONFIG = {
    user: { name: '我' },
    assistant: { name: 'lotus 助手' },
    system: { name: '系统' },
};

export function GenerateChatDemo() @{
    const chats = track<ChatMessage[]>([
        { id: 'g-1', role: 'assistant', content: '试试发送一条消息，回复会分段生成；生成中可以点"停止"。', status: 'complete' },
    ]);
    const hints = track<string[]>(['lotus 有哪些组件？', '如何定制主题？']);
    let timers: ReturnType<typeof setTimeout>[] = [];

    function patchLast(patch: Partial<ChatMessage>) {
        const list = chats.value;
        const last = list[list.length - 1];
        if (last?.role === 'assistant') chats.value = [...list.slice(0, -1), { ...last, ...patch }];
    }
    function reply(append: boolean) {
        timers.forEach(clearTimeout);
        if (append) chats.value = [...chats.value, { id: `g-${Date.now()}`, role: 'assistant', content: '', status: 'loading' }];
        const full = '这是一段逐步生成的回复，生成过程中最后一条消息处于 incomplete 状态。';
        [8, 16, full.length].forEach((n, i) => {
            timers.push(setTimeout(() => patchLast({ content: full.slice(0, n), status: n === full.length ? 'complete' : 'incomplete' }), 400 * (i + 1)));
        });
    }
    function stop() {
        timers.forEach(clearTimeout);
        patchLast({ status: 'complete' });
    }

    <div style={{ height: '480px', border: '1px solid var(--lotus-color-border)', borderRadius: 'var(--lotus-border-radius-medium)' }}>
        <Chat
            chats={chats}
            hints={hints}
            roleConfig={ROLE_CONFIG}
            showStopGenerate={true}
            showClearContext={true}
            onChatsChange={(next) => { chats.value = next; }}
            onHintClick={() => { hints.value = []; }}
            onMessageSend={() => reply(true)}
            onMessageReset={() => reply(false)}
            onStopGenerator={stop}
        />
    </div>
}
