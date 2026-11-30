import { track } from 'ripple';
import {
  AiChatAnnotation,
  Button,
  Space,
  ConfigProvider,
  zhCN,
  enUS,
  type AiAnnotation,
} from '@lotus/ripple';

export const annotationLogo =
  'data:image/svg+xml,%3Csvg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"%3E%3Crect width="24" height="24" rx="12" fill="%230064fa"/%3E%3Cpath d="M6 12h12M12 6v12" stroke="white" stroke-width="2"/%3E%3C/svg%3E';
export const annotationSources: AiAnnotation[] = [
  {
    type: 'url_citation',
    title: '组件接口',
    url: 'https://example.com/api',
    logo: annotationLogo,
    detail: '公开属性与事件契约',
  },
  {
    title: '交互说明',
    url: 'https://example.com/interaction',
    logo: annotationLogo,
    detail: '键盘和焦点行为',
  },
  {
    title: '主题规范',
    url: 'https://example.com/theme',
    logo: annotationLogo,
    detail: '语义变量与主题切换',
  },
  { title: '无图标资料', url: 'https://example.com/accessibility', detail: '无障碍验收记录' },
];

export function AiAnnotationDemo() @{
  const items = track<AiAnnotation[]>(annotationSources);
  const maxCount = track(2);
  const description = track('');
  const locale = track(zhCN);
  const selected = track<AiAnnotation[]>([]);
  const clicks = track(0);
  <ConfigProvider locale={locale}>
    <div class="demo-ai-annotation">
      <AiChatAnnotation
        annotation={items}
        maxCount={maxCount}
        description={description}
        onClick={(_event, entries) => {
          selected.value = entries;
          clicks.value += 1;
        }}
      />
      <Space wrap>
        <Button
          onClick={() => {
            items.value = [
              ...items.value,
              { title: '新增资料', logo: annotationLogo, detail: '新增内容' },
            ];
          }}
        >
          追加引用资料
        </Button>
        <Button
          onClick={() => {
            maxCount.value = maxCount.value === 2 ? 1 : 2;
          }}
        >
          切换头像上限
        </Button>
        <Button
          onClick={() => {
            description.value = description.value ? '' : '参考资料';
          }}
        >
          切换摘要文案
        </Button>
        <Button
          onClick={() => {
            locale.value = locale.value === zhCN ? enUS : zhCN;
          }}
        >
          切换引用语言
        </Button>
        <Button
          onClick={() => {
            items.value = [];
          }}
        >
          清空引用资料
        </Button>
      </Space>
      <output class="demo-ai-annotation-count">
        {`${clicks.value} 次点击，收到 ${selected.value.length} 篇资料`}
      </output>
      <div class="demo-ai-annotation-preview">
        @for (const item of selected.value; key item) {
          <article>
            <strong>{item.title}</strong>
            <p>{item.detail}</p>
            @if (item.url) {
              <a href={item.url} target="_blank" rel="noopener noreferrer">
                {item.url}
              </a>
            }
          </article>
        }
      </div>
    </div>
  </ConfigProvider>
}
