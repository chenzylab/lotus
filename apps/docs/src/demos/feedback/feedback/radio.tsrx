import { track } from 'ripple';
import { Button, Feedback, type FeedbackValue } from '@lotus/ripple';

export function FeedbackRadioDemo() @{
  const visible = track(false);
  const value = track<FeedbackValue | null>(null);
  const events = track<string[]>([]);
  <div class="demo-feedback-radio">
    <Button
      onClick={() => {
        visible.value = true;
      }}
    >
      展示反馈: Popup, radio
    </Button>
    <Feedback
      type="radio"
      visible={visible}
      title="您的身份是"
      width={420}
      radioGroupProps={{
        defaultValue: 0,
        'aria-label': '身份',
        options: [
          { value: 0, label: '访客' },
          { value: 'developer', label: '开发者' },
          { value: 'maintainer', label: '维护者' },
        ],
        onChange: (next) => {
          events.value = [...events.value, `radio:${next}`];
        },
      }}
      onValueChange={(next) => {
        value.value = next;
        events.value = [...events.value, `feedback:${next}`];
      }}
      onOk={() => {
        visible.value = false;
      }}
      onCancel={() => {
        visible.value = false;
      }}
    />
    <output data-testid="feedback-radio-value">{JSON.stringify(value.value)}</output>
    <output data-testid="feedback-radio-events">{events.value.join(' / ')}</output>
  </div>
}
