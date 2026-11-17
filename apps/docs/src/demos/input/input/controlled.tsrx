import { track } from 'ripple';
import { Input } from '@lotus/ripple';

export function InputControlledDemo() @{
    const value = track<string>('受控初始值');

    <Input value={value} onChange={(next: string) => { value.value = next; }} placeholder="受控组件" />
}
