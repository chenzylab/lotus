import { track } from 'ripple';
import { Button, Feedback, type FeedbackValue } from '@lotus/ripple';

export function FeedbackBasicDemo() @{
  const visible = track(false);
  const value = track<FeedbackValue | null>(null);
  const events = track<string[]>([]);
  <div class="demo-feedback-basic">
    <Button
      onClick={() => {
        visible.value = true;
      }}
    >
      展示反馈: Popup, emoji
    </Button>
    <Feedback
      visible={visible}
      title="您对本产品的评分是？"
      width={420}
      closeOnEsc={true}
      onValueChange={(next) => {
        value.value = next;
      }}
      onOk={() => {
        visible.value = false;
      }}
      onCancel={() => {
        visible.value = false;
      }}
      afterVisibleChange={(next) => {
        if (!next) events.value = [...events.value, 'visible:false'];
      }}
      afterClose={() => {
        events.value = [...events.value, 'afterClose'];
      }}
    />
    <output data-testid="feedback-basic-value">{JSON.stringify(value.value)}</output>
    <output data-testid="feedback-basic-events">{events.value.join(' / ')}</output>
  </div>
}
