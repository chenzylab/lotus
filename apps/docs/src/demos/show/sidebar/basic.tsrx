import { track } from 'ripple';
import { Sidebar, Button, Space } from '@lotus/ripple';

export function BasicSidebarDemo() @{
    const visible = track<boolean>(false);
    const mode = track<'main' | 'code'>('main');

    <>
        <Space>
            <Button onClick={() => { mode.value = 'main'; visible.value = true; }}>打开主视图</Button>
            <Button onClick={() => { mode.value = 'code'; visible.value = true; }}>打开详情视图</Button>
        </Space>

        <Sidebar
            visible={visible}
            mode={mode}
            title="AI 助手"
            options={[
                { key: 'mcp', name: 'MCP 工具配置' },
                { key: 'annotation', name: '引用溯源' },
            ]}
            renderMainContent={() => <div style={{ padding: '8px 0' }}>主视图内容区域</div>}
            renderDetailContent={() => <div style={{ padding: '8px 0' }}>详情视图内容区域</div>}
            onBackWard={() => { mode.value = 'main'; }}
            onCancel={() => { visible.value = false; }}
        />
    </>
}
