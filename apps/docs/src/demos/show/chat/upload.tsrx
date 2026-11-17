import { track } from 'ripple';
import { Chat, type ChatMessage, type CustomRequestArgs } from '@lotus/ripple';

const ROLE_CONFIG = {
    user: { name: '我' },
    assistant: { name: 'lotus 助手' },
    system: { name: '系统' },
};

// 模拟上传：用本地 blob URL 作为上传结果
function mockUpload({ file, onProgress, onSuccess }: CustomRequestArgs) {
    let p = 0;
    const timer = setInterval(() => {
        p += 25;
        onProgress(p);
        if (p >= 100) {
            clearInterval(timer);
            onSuccess({ url: URL.createObjectURL(file) });
        }
    }, 150);
}

export function UploadChatDemo() @{
    const chats = track<ChatMessage[]>([
        { id: 'u-1', role: 'assistant', content: '点击回形针、拖拽文件到聊天区，或直接粘贴图片，都可以添加附件。', status: 'complete' },
    ]);

    <div style={{ height: '420px', border: '1px solid var(--lotus-color-border)', borderRadius: 'var(--lotus-border-radius-medium)' }}>
        <Chat
            chats={chats}
            roleConfig={ROLE_CONFIG}
            uploadProps={{ action: '', customRequest: mockUpload, afterUpload: ({ response }: any) => ({ url: response?.url }) }}
            uploadTipProps={{ content: '上传附件' }}
            onChatsChange={(next) => { chats.value = next; }}
        />
    </div>
}
