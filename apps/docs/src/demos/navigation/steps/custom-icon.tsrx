import { Steps } from '@lotus/ripple';
import { IconUser, IconCreditCard, IconTickCircle } from '@lotus/icons';

export function CustomIconStepsDemo() @{
    <Steps
        current={1}
        items={[
            { title: '登录', description: '已完成', icon: <IconUser /> },
            { title: '支付', description: '进行中', icon: <IconCreditCard /> },
            { title: '完成', description: '待开始', icon: <IconTickCircle /> },
        ]}
        aria-label="自定义图标步骤条"
    />
}
