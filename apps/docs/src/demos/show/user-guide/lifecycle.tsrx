import { track } from 'ripple';
import { Button, Modal, UserGuide } from '@lotus/ripple';

export function UserGuideLifecycleDemo() @{
  const visible = track(false);
  const mounted = track(true);
  const nested = track(false);
  const current = track(0);
  const mask = track(false);
  const log = track('等待按钮操作');
  let target: HTMLButtonElement;
  function close() {
    visible.value = false;
  }
  const initialSteps = [
    {
      target: () => target,
      title: '自定义推进',
      description: '按钮点击由业务接管；方向键仍可切换步骤。',
    },
    {
      target: () => target,
      title: '完成文案优先',
      description: '最后一步使用 finishText。',
    },
  ];
  const steps = track(initialSteps);

  <section class="demo-guide-lifecycle">
    <div class="demo-guide-lifecycle-actions">
      <Button
        onClick={() => {
          mounted.value = true;
          current.value = 0;
          steps.value = initialSteps;
          mask.value = false;
          visible.value = true;
        }}
      >
        打开生命周期引导
      </Button>
      <Button onClick={close}>关闭生命周期引导</Button>
      <Button
        onClick={() => {
          mounted.value = false;
        }}
      >
        卸载生命周期引导
      </Button>
      <Button
        onClick={() => {
          nested.value = true;
        }}
      >
        叠加普通弹窗
      </Button>
      <Button
        onClick={() => {
          steps.value = initialSteps.map((step) => ({ ...step, title: `${step.title}（已更新）` }));
        }}
      >
        替换生命周期步骤
      </Button>
      <Button
        onClick={() => {
          steps.value = [];
        }}
      >
        清空生命周期步骤
      </Button>
      <Button
        onClick={() => {
          steps.value = initialSteps;
        }}
      >
        恢复生命周期步骤
      </Button>
      <Button
        onClick={() => {
          mask.value = !mask.value;
        }}
      >
        切换生命周期遮罩
      </Button>
    </div>
    <button
      ref={(node: HTMLButtonElement) => {
        target = node;
      }}
    >
      生命周期目标
    </button>
    <output class="demo-guide-lifecycle-log">{log.value}</output>
    @if (mounted.value) {
      <UserGuide
        visible={visible}
        current={current}
        steps={steps}
        mask={mask}
        onChange={(next: number) => {
          current.value = next;
        }}
        onFinish={close}
        onSkip={close}
        nextButtonProps={{
          children: '业务接管下一步',
          onClick: () => {
            if (current.value === steps.value.length - 1) close();
            else log.value = '业务点击，未自动推进';
          },
        }}
        prevButtonProps={{
          onClick: () => {
            log.value = '业务点击，未自动回退';
          },
        }}
        finishText="业务完成"
        aria-label="生命周期 UserGuide"
      />
    }
    <Modal
      visible={nested}
      title="叠加的普通弹窗"
      zIndex={1100}
      motion={false}
      onCancel={() => {
        nested.value = false;
      }}
      onOk={() => {
        nested.value = false;
      }}
    >
      <Button onClick={close}>在弹窗中关闭引导</Button>
    </Modal>
    <style>
      .demo-guide-lifecycle-actions {
        display: flex;
        flex-wrap: wrap;
        gap: var(--lotus-spacing-tight);
        margin-bottom: var(--lotus-spacing-base);
      }
      .demo-guide-lifecycle-log {
        display: block;
        margin-top: var(--lotus-spacing-tight);
      }
    </style>
  </section>
}
