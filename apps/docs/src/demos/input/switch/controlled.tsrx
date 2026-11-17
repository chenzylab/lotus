import { track } from 'ripple';
import { Switch, Button, Space } from '@lotus/ripple';

export function SwitchControlledDemo() @{
    const checked = track<boolean>(false);

    <Space>
        <Switch checked={checked} onChange={(next: boolean) => { checked.value = next; }} />
        <Button onClick={() => { checked.value = !checked.value; }}>切换</Button>
    </Space>
}
