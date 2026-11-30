import { track } from 'ripple';
import { Button, Feedback, TextArea } from '@lotus/ripple';

export function FeedbackCustomDemo() @{
  const visible = track(false);
  const value = track('');
  const disabled = track(() => value.value.length === 0);
  const submitted = track('');
  <div class="demo-feedback-custom">
    <Button
      onClick={() => {
        visible.value = true;
      }}
    >
      展示反馈: Popup, custom
    </Button>
    <Feedback
      type="custom"
      visible={visible}
      title="自定义反馈内容"
      width={420}
      okButtonProps={{ disabled }}
      onOk={() => {
        submitted.value = value.value;
        value.value = '';
        visible.value = false;
      }}
      onCancel={() => {
        visible.value = false;
      }}
    >
      <p>请告诉我们您的使用体验。</p>
      <TextArea
        value={value}
        onChange={(next) => {
          value.value = next;
        }}
        aria-label="自定义反馈"
      />
    </Feedback>
    <output data-testid="feedback-custom-value">{submitted.value}</output>
  </div>
}
