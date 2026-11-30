import { track } from 'ripple';
import {
  AiChatDialogue,
  AiChatStep,
  Button,
  Space,
  resolveProp,
  responseToMessage,
  type AiChatMessage,
  type AiChatStepItem,
  type AiContentItem,
  type MaybeTracked,
  type AiAnnotation,
  type AiDialogueContentRendererMap,
} from '@lotus/ripple';
import { IconSearch, IconCode } from '@lotus/icons';
import { annotationSources } from './annotation.tsrx';

function PlanContent({ item }: { item: MaybeTracked<AiContentItem> }) @{
  const steps = track(() => {
    const current = resolveProp(item);
    return ('steps' in current ? current.steps : []) as AiChatStepItem[];
  });
  <AiChatStep steps={steps} />
}

export function AiPlanDemo() @{
  const message = responseToMessage(
    {
      output: [
        {
          type: 'message',
          content: [
            {
              type: 'output_text',
              text: '已结合资料整理以下执行计划。',
              annotations: [
                ...annotationSources,
                { type: 'file_citation', title: '不在聚合入口显示' },
                { type: 'container_file_citation', title: '容器文件' },
              ],
            },
          ],
        },
      ],
    },
    'plan-message',
  );
  const chats = track<AiChatMessage[]>([
    {
      ...message,
      content: [
        ...(message.content as AiContentItem[]),
        {
          type: 'plan',
          steps: [
            {
              summary: '核实公开契约',
              status: 'in_progress',
              actions: [
                { summary: '检索源码', description: '比较属性与默认行为', icon: <IconSearch /> },
              ],
            },
          ],
        },
      ],
    },
  ]);
  const selected = track<AiAnnotation[]>([]);
  const renderers: AiDialogueContentRendererMap = { plan: (item) => <PlanContent item={item} /> };
  <div class="demo-ai-plan">
    <AiChatDialogue
      chats={chats}
      renderDialogueContentItem={renderers}
      onAnnotationClick={(items) => {
        selected.value = items;
      }}
    />
    <Space>
      <Button
        onClick={() => {
          chats.value = chats.value.map((chat) => ({
            ...chat,
            content: [
              {
                type: 'output_text',
                text: '计划已完成，以下是新的资料。',
                annotations: [annotationSources[0]!],
              },
              {
                type: 'plan',
                steps: [
                  {
                    summary: '完成实现验证',
                    status: 'completed',
                    actions: [
                      {
                        summary: '运行交互回归',
                        description: '检查实际渲染结果',
                        icon: <IconCode />,
                      },
                    ],
                  },
                ],
              },
            ],
          }));
        }}
      >
        更新对话计划
      </Button>
      <Button
        onClick={() => {
          chats.value = [
            {
              id: 'plan-message',
              role: 'assistant',
              content: [
                {
                  type: 'message',
                  content: [
                    {
                      type: 'output_text',
                      text: '嵌套流式文本',
                      annotations: [annotationSources[1]!],
                    },
                  ],
                },
              ],
              status: 'in_progress',
            },
          ];
        }}
      >
        切换嵌套资料
      </Button>
    </Space>
    <output class="demo-ai-plan-selected">
      {`已选择 ${selected.value.length} 篇资料：${selected.value.map((item) => item.title).join('、')}`}
    </output>
  </div>
}
