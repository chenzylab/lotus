import { track } from 'ripple';
import { Steps, type StepItemInput, type StepsType } from '@lotus/ripple';

function StepInteractionVariant({ type }: { type: StepsType }) @{
    const events = track<string[]>([]);
    const current = track(10);
    const writeBack = track(true);
    const controlled = type !== 'nav';

    function record(message: string) {
        events.value = [...events.value, message];
    }

    function createItems(): StepItemInput[] {
        return ['准备', '审核', '发布'].map((title, index) => ({
            title,
            description: `第 ${index + 1} 个任务`,
            disabled: index === 2,
            role: index === 1 ? 'link' : undefined,
            'aria-label': `${type} ${title}`,
            class: index === 1 ? 'demo-step-review' : undefined,
            style: index === 1 ? { paddingInline: 'var(--lotus-spacing-tight)' } : undefined,
            onClick: (event) => record(`${event.type}:${10 + index}`),
            onKeyDown: (event) => record(`key:${event.key === ' ' ? 'Space' : event.key}:${10 + index}`),
        }));
    }

    const items = track<StepItemInput[]>(createItems());

    function updateReview() {
        items.value = items.value.map((item, index) => index === 1 ? {
            ...item,
            title: '审核新版',
            'aria-label': `${type} 审核新版`,
            class: 'demo-step-updated',
            style: { paddingInline: 'var(--lotus-spacing-base)' },
            onClick: (event) => record(`updated-${event.type}:11`),
            onKeyDown: (event) => record(`updated-key:${event.key === ' ' ? 'Space' : event.key}:11`),
        } : item);
    }

    <section data-steps-variant={type}>
        <h4>{type}（{controlled ? '受控' : '非受控'}，initial=10）</h4>
        <Steps
            type={type}
            items={items}
            current={controlled ? current : undefined}
            defaultCurrent={10}
            initial={10}
            aria-label={`${type} 单步配置示例`}
            onChange={(next) => {
                record(`change:${next}`);
                if (writeBack.value) current.value = next;
            }}
        />
        <div>
            <button onClick={updateReview}>更新 {type} 配置</button>
            <button onClick={() => {
                items.value = items.value.map((item, index) => index === 2 ? { ...item, disabled: !item.disabled } : item);
            }}>切换 {type} 发布禁用</button>
            @if (controlled) {
                <span>
                    <button onClick={() => { writeBack.value = !writeBack.value; }}>切换 {type} 回写</button>
                    <span>{writeBack.value ? '自动回写' : '暂停回写'}</span>
                </span>
            }
            <button onClick={() => { events.value = []; }}>清空 {type} 记录</button>
        </div>
        <output aria-label={`${type} 事件记录`}>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function StepItemInteractionDemo() @{
    <div data-steps-item-interaction>
        <StepInteractionVariant type="basic" />
        <StepInteractionVariant type="fill" />
        <StepInteractionVariant type="nav" />
    </div>
}
