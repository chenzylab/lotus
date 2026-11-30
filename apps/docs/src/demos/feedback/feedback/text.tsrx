import { track } from 'ripple';
import { Button, Feedback, ConfigProvider, zhCN, enUS, Space } from '@lotus/ripple';

export function FeedbackTextDemo() @{
  const visible = track(false);
  const english = track(false);
  const locale = track(() => (english.value ? enUS : zhCN));
  const behavior = track<'sync' | 'reject' | 'resolve'>('sync');
  const events = track<string[]>([]);
  const submits = track(0);
  const cancels = track(0);
  function submit() {
    submits.value += 1;
    if (behavior.value === 'sync') return;
    const reject = behavior.value === 'reject';
    return new Promise<void>((resolve, fail) => {
      setTimeout(() => {
        if (reject) fail(new Error('演示提交失败'));
        else resolve();
      }, 400);
    });
  }
  <ConfigProvider locale={locale}>
    <div class="demo-feedback-text">
      <Space>
        <Button
          onClick={() => {
            visible.value = true;
          }}
        >
          展示反馈: Popup, text
        </Button>
        <Button
          onClick={() => {
            english.value = !english.value;
          }}
        >
          切换反馈语言
        </Button>
        <Button
          onClick={() => {
            behavior.value = 'reject';
          }}
        >
          模拟提交失败
        </Button>
        <Button
          onClick={() => {
            behavior.value = 'resolve';
          }}
        >
          模拟提交成功
        </Button>
        <Button
          onClick={() => {
            visible.value = false;
          }}
        >
          外部隐藏反馈
        </Button>
      </Space>
      <Feedback
        type="text"
        visible={visible}
        title="您对本产品的建议是？"
        width={420}
        closeOnEsc={true}
        renderContent={(content) => (
          <div>
            {content}
            <Space>
              <Button
                onClick={() => {
                  english.value = !english.value;
                }}
              >
                切换反馈语言
              </Button>
              <Button
                onClick={() => {
                  behavior.value = 'resolve';
                }}
              >
                模拟提交成功
              </Button>
              <Button
                onClick={() => {
                  visible.value = false;
                }}
              >
                外部隐藏反馈
              </Button>
            </Space>
          </div>
        )}
        textAreaProps={{
          maxCount: 200,
          defaultValue: '希望增加快捷键',
          onChange: (value) => {
            events.value = [...events.value, `text:${value}`];
          },
        }}
        onValueChange={(value) => {
          events.value = [...events.value, `feedback:${value}`];
        }}
        onOk={submit}
        onCancel={() => {
          cancels.value += 1;
          visible.value = false;
        }}
      />
      <output data-testid="feedback-text-events">{events.value.join(' / ')}</output>
      <output data-testid="feedback-text-submits">{submits.value}</output>
      <output data-testid="feedback-text-cancels">{cancels.value}</output>
    </div>
  </ConfigProvider>
}
