import { track } from 'ripple';
import { Radio, Button, Space } from '@lotus/ripple';

export function RadioControlledDemo() @{
    const checked = track<boolean>(false);

    <Space>
        <Radio checked={checked} onChange={(next: boolean) => { checked.value = next; }}>受控 Radio</Radio>
        <Button onClick={() => { checked.value = !checked.value; }}>切换</Button>
    </Space>
}
