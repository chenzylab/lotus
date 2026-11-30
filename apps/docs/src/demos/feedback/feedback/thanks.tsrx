import { track, effect } from 'ripple';
import { Button, Feedback, TextArea, Empty, Space } from '@lotus/ripple';

function FeedbackThanksPanel({ mode }: { mode: 'popup' | 'modal' }) @{
  const visible = track(false);
  const showThanks = track(false);
  const value = track('');
  const title = track(() => (showThanks.value ? ' ' : '感谢您分享建议'));
  const footer = track(() => (showThanks.value ? null : undefined));
  const disabled = track(() => value.value.length === 0);
  let closeTimer: ReturnType<typeof setTimeout> | undefined;
  let resetTimer: ReturnType<typeof setTimeout> | undefined;
  function reset() {
    showThanks.value = false;
    value.value = '';
  }
  function afterClose() {
    resetTimer = setTimeout(reset, 200);
  }
  function submit() {
    showThanks.value = true;
    closeTimer = setTimeout(() => {
      visible.value = false;
    }, 1500);
  }
  function open() {
    clearTimeout(closeTimer);
    clearTimeout(resetTimer);
    reset();
    visible.value = true;
  }
  effect(() => () => {
    clearTimeout(closeTimer);
    clearTimeout(resetTimer);
  });
  const thanks = track(() => (
    <Empty title="感谢您的反馈" description="您的建议将帮助我们持续改进。" />
  ));
  <div class={['demo-feedback-thanks', `demo-feedback-thanks-${mode}`].join(' ')}>
    <Button onClick={open}>展示反馈完成提示: {mode}</Button>
    @if (mode === 'modal') {
      <Feedback
        mode="modal"
        type="custom"
        visible={visible}
        title={title}
        footer={footer}
        okButtonProps={{ disabled }}
        onOk={submit}
        onCancel={() => {
          visible.value = false;
        }}
        afterClose={afterClose}
        renderContent={(content) => (showThanks.value ? thanks.value : content)}
      >
        <TextArea
          value={value}
          aria-label="感谢示例的反馈"
          onChange={(next) => {
            value.value = next;
          }}
        />
      </Feedback>
    } @else {
      <Feedback
        type="custom"
        visible={visible}
        title={title}
        footer={footer}
        width={420}
        okButtonProps={{ disabled }}
        onOk={submit}
        onCancel={() => {
          visible.value = false;
        }}
        afterClose={afterClose}
        renderContent={(content) => (showThanks.value ? thanks.value : content)}
      >
        <TextArea
          value={value}
          aria-label="感谢示例的反馈"
          onChange={(next) => {
            value.value = next;
          }}
        />
      </Feedback>
    }
  </div>
}

export function FeedbackThanksDemo() {
  return (
    <Space>
      <FeedbackThanksPanel mode="popup" />
      <FeedbackThanksPanel mode="modal" />
    </Space>
  );
}
