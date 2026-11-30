import { track } from 'ripple';
import { Button, Feedback, Space } from '@lotus/ripple';

export function FeedbackModalDemo() @{
  const visible = track(false);
  const value = track('预填的受控建议');
  const useText = track(false);
  const override = track(false);
  const overrideClicks = track(0);
  const submits = track(0);
  const disabled = track(() => !override.value && !value.value);
  function submit() {
    submits.value += 1;
  }
  <div class="demo-feedback-modal">
    <Space>
      <Button
        onClick={() => {
          visible.value = true;
        }}
      >
        展示反馈: Modal, emoji
      </Button>
      <Button
        onClick={() => {
          useText.value = !useText.value;
        }}
      >
        切换受控文字反馈
      </Button>
      <Button
        onClick={() => {
          value.value = '外部更新的建议';
        }}
      >
        更新受控反馈值
      </Button>
      <Button
        onClick={() => {
          value.value = '';
        }}
      >
        清空受控反馈值
      </Button>
      <Button
        onClick={() => {
          override.value = !override.value;
        }}
      >
        切换按钮覆盖
      </Button>
    </Space>
    @if (useText.value) {
      <Feedback
        mode="modal"
        type="text"
        visible={visible}
        title="受控反馈"
        textAreaProps={{
          value,
          onChange: (next) => {
            value.value = next;
          },
        }}
        renderContent={(content) => (
          <div>
            {content}
            <Space>
              <Button
                onClick={() => {
                  value.value = '外部更新的建议';
                }}
              >
                更新受控反馈值
              </Button>
              <Button
                onClick={() => {
                  value.value = '';
                }}
              >
                清空受控反馈值
              </Button>
              <Button
                onClick={() => {
                  override.value = !override.value;
                }}
              >
                切换按钮覆盖
              </Button>
            </Space>
          </div>
        )}
        okButtonProps={{
          disabled,
          onClick: (event) => {
            if (override.value) overrideClicks.value += 1;
            else submit();
          },
        }}
        onOk={submit}
        onCancel={() => {
          visible.value = false;
        }}
      />
    } @else {
      <Feedback
        mode="modal"
        visible={visible}
        title="Why did you choose this rating?"
        onOk={() => {
          visible.value = false;
        }}
        onCancel={() => {
          visible.value = false;
        }}
      />
    }
    <output data-testid="feedback-modal-value">{value.value}</output>
    <output data-testid="feedback-modal-override">{overrideClicks.value}</output>
    <output data-testid="feedback-modal-submits">{submits.value}</output>
  </div>
}
