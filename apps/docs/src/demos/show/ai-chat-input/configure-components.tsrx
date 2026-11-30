import { track } from 'ripple';
import {
    AiChatInputConfigureButton,
    AiChatInputConfigureSelect,
    AiChatInputConfigureRadioButton,
    AiChatInputConfigureMcp,
    Button,
    Space,
    type AiChatInputMcpOption,
} from '@lotus/ripple';
import { IconPin, IconPinOff, IconPinStroked, IconPinOffStroked } from '@lotus/icons';

export function ConfigureComponentsDemo() @{
    const disabled = track(true);
    const loading = track(false);
    const clicks = track(0);
    const submissions = track(0);
    const model = track<string | number>('swift');
    const mode = track<string | number>('fast');
    const options = track<AiChatInputMcpOption[]>([{ value: 'search', label: '资料搜索', active: true }]);
    const configureClicks = track(0);
    const showConfigure = track(true);

    <Space vertical align="start" class="demo-public-configure">
        <form onSubmit={(event) => { event.preventDefault(); submissions.value++; }}>
            <AiChatInputConfigureButton
                disabled={disabled}
                loading={loading}
                htmlType="submit"
                aria-label="独立配置操作"
                data-testid="public-configure-action"
                onClick={() => { clicks.value++; }}
                icon={<IconPin />}
            >固定配置</AiChatInputConfigureButton>
        </form>
        <Space>
            <Button onClick={() => { disabled.value = !disabled.value; }}>切换配置禁用</Button>
            <Button onClick={() => { loading.value = !loading.value; }}>切换配置加载</Button>
        </Space>
        <output data-testid="public-configure-events">{`点击 ${clicks.value} / 提交 ${submissions.value}`}</output>
        <AiChatInputConfigureSelect
            aria-label="独立模型配置"
            optionList={[{ value: 'swift', label: '快速模型' }, { value: 'deep', label: '深度模型' }]}
            value={model}
            onChange={(value) => { if (value !== undefined && !Array.isArray(value)) model.value = value; }}
        />
        <AiChatInputConfigureRadioButton
            aria-label="独立模式配置"
            options={[{ value: 'fast', label: '快速模式' }, { value: 'reason', label: '推理模式' }]}
            value={mode}
            onChange={(value) => { mode.value = value; }}
        />
        <output data-testid="public-configure-values">{`${model.value} / ${mode.value}`}</output>
        <AiChatInputConfigureMcp
            options={options}
            showConfigure={showConfigure}
            onConfigureButtonClick={() => { configureClicks.value++; }}
        />
        <Space>
            <Button onClick={() => { options.value = [...options.value, { value: 'notes', label: '笔记检索', active: true }]; }}>添加配置工具</Button>
            <Button onClick={() => { showConfigure.value = !showConfigure.value; }}>切换配置入口</Button>
        </Space>
        <output data-testid="public-mcp-events">{`配置 ${configureClicks.value}`}</output>
        <Space>
            <span data-testid="public-pin"><IconPin /></span>
            <span data-testid="public-pin-off"><IconPinOff /></span>
            <span data-testid="public-pin-stroked"><IconPinStroked /></span>
            <span data-testid="public-pin-off-stroked"><IconPinOffStroked /></span>
        </Space>
    </Space>
}
