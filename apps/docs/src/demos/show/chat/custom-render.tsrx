import { track } from 'ripple';
import { Chat, Tag, Button, type ChatMessage, type RenderActionProps, type RenderInputAreaProps } from '@lotus/ripple';

const ROLE_CONFIG = {
    user: { name: '我' },
    assistant: { name: 'lotus 助手' },
    system: { name: '系统' },
};

function TitleWithTime({ name, time }: { name?: string; time?: number }) @{
    <span style={{ display: 'inline-flex', gap: '8px', alignItems: 'center' }}>
        {name}
        <Tag size="small">{time ? new Date(time).toLocaleTimeString() : ''}</Tag>
    </span>
}

function ActionBar({ props }: { props: RenderActionProps }) @{
    // 只保留复制与删除
    <div class={props.className}>
        @if (props.defaultActionsObj.copyNode) {
            <>{props.defaultActionsObj.copyNode}</>
        }
        <>{props.defaultActionsObj.deleteNode}</>
    </div>
}

function InputArea({ props }: { props: RenderInputAreaProps }) @{
    <div style={{ padding: '8px 16px', display: 'flex', gap: '8px', alignItems: 'flex-end' }}>
        <div style={{ flex: 1, border: '1px solid var(--lotus-color-border)', borderRadius: '8px', padding: '4px 8px', display: 'flex' }}>
            @if (props.detailProps.inputNode) {
                <>{props.detailProps.inputNode}</>
            }
        </div>
        <Button theme="solid" onClick={props.onSend}>发送</Button>
    </div>
}

export function CustomRenderChatDemo() @{
    const now = Date.now();
    const chats = track<ChatMessage[]>([
        { id: 'c-1', role: 'user', content: '自定义标题、操作区和输入区', status: 'complete', createAt: now - 60000 },
        { id: 'c-2', role: 'assistant', content: '标题加了时间，操作区只保留复制和删除，输入区换成了文字按钮。', status: 'complete', createAt: now },
    ]);

    <div style={{ height: '400px', border: '1px solid var(--lotus-color-border)', borderRadius: 'var(--lotus-border-radius-medium)' }}>
        <Chat
            chats={chats}
            roleConfig={ROLE_CONFIG}
            enableUpload={false}
            chatBoxRenderConfig={{
                renderChatBoxTitle: ({ role, message }) => <TitleWithTime name={role.name} time={message.createAt} />,
                renderChatBoxAction: (props) => <ActionBar props={props} />,
            }}
            renderInputArea={(props) => <InputArea props={props} />}
            onChatsChange={(next) => { chats.value = next; }}
        />
    </div>
}
