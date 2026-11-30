import { track } from 'ripple';
import { SidebarCodeItemView, Button, Space, type SidebarCodeItem } from '@lotus/ripple';

export function CodeItemComponentDemo() @{
    const item = track<SidebarCodeItem>({ key: 'snippet', language: 'typescript', content: 'const ready = true;' });

    <Space vertical align="start" class="demo-public-code-item">
        <SidebarCodeItemView item={item} />
        <Button onClick={() => {
            item.value = { key: 'result', isJson: true, content: '{"ready":true,"source":"local"}' };
        }}>切换独立代码为 JSON</Button>
    </Space>
}
