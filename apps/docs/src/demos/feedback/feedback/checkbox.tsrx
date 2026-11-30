import { track } from 'ripple';
import { Button, Feedback, type FeedbackValue } from '@lotus/ripple';

export function FeedbackCheckboxDemo() @{
  const visible = track(false);
  const value = track<FeedbackValue | null>(null);
  const events = track<string[]>([]);
  <div class="demo-feedback-checkbox">
    <Button
      onClick={() => {
        visible.value = true;
      }}
    >
      展示反馈: Popup, checkbox
    </Button>
    <Feedback
      type="checkbox"
      visible={visible}
      title="您最常使用以下哪些产品？"
      width={420}
      checkboxGroupProps={{
        options: [
          { value: 'douyin', label: '抖音' },
          { value: 'huoshan', label: '火山' },
          { value: 'doubao', label: '豆包' },
        ],
        onChange: (next) => {
          events.value = [...events.value, `checkbox:${next.join(',')}`];
        },
      }}
      onValueChange={(next) => {
        value.value = next;
        events.value = [...events.value, `feedback:${JSON.stringify(next)}`];
      }}
      onOk={() => {
        visible.value = false;
      }}
      onCancel={() => {
        visible.value = false;
      }}
    />
    <output data-testid="feedback-checkbox-value">{JSON.stringify(value.value)}</output>
    <output data-testid="feedback-checkbox-events">{events.value.join(' / ')}</output>
  </div>
}
