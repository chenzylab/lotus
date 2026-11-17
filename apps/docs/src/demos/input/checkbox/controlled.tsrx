import { track } from 'ripple';
import { Checkbox, Button, Space } from '@lotus/ripple';

export function CheckboxControlledDemo() @{
    const checked = track<boolean>(false);

    <Space>
        <Checkbox checked={checked} onChange={(next: boolean) => { checked.value = next; }}>受控 Checkbox</Checkbox>
        <Button onClick={() => { checked.value = !checked.value; }}>切换</Button>
    </Space>
}
