import { track } from 'ripple';
import { AiChatStep, Button, Space, type AiChatStepItem } from '@lotus/ripple';
import { IconSearch, IconFile, IconCode } from '@lotus/icons';

export function AiStepDemo() @{
  const steps = track<AiChatStepItem[]>([
    {
      summary: '检索资料',
      status: 'in_progress',
      actions: [{ summary: '搜索组件规范', description: '核对官方公开接口', icon: <IconSearch /> }],
    },
    {
      summary: '整理方案',
      status: 'completed',
      actions: [{ summary: '编写方案', description: '记录实现与验证步骤', icon: <IconFile /> }],
    },
    { summary: '等待确认', actions: [] },
  ]);
  <div class="demo-ai-step">
    <AiChatStep steps={steps} />
    <Space>
      <Button
        onClick={() => {
          steps.value = steps.value.map((step) => ({ ...step, status: 'completed' }));
        }}
      >
        完成全部步骤
      </Button>
      <Button
        onClick={() => {
          steps.value = [
            {
              summary: '执行新计划',
              status: 'in_progress',
              actions: [
                { summary: '验证新实现', description: '运行类型和交互检查', icon: <IconCode /> },
              ],
            },
          ];
        }}
      >
        替换任务步骤
      </Button>
      <Button
        onClick={() => {
          steps.value = [];
        }}
      >
        清空步骤
      </Button>
    </Space>
  </div>
}
