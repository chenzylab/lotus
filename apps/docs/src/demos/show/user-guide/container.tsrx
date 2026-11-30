import { track } from 'ripple';
import { Button, ConfigProvider, UserGuide } from '@lotus/ripple';

export function ContainerUserGuideDemo() @{
  const visible = track(false);
  const current = track(0);
  const kind = track<'global' | 'explicit' | 'modal'>('global');
  let frame: HTMLDivElement;
  let explicitHost: HTMLDivElement;
  let firstTarget: HTMLButtonElement;
  let secondTarget: HTMLButtonElement;
  const steps = [
    {
      target: () => firstTarget,
      title: '滚动容器中的第一步',
      class: 'demo-guide-step-one',
      description: '滚动下方内容，高亮框与卡片会跟随目标。',
      mask: false,
      theme: 'default' as const,
    },
    {
      target: () => secondTarget,
      title: '滚动容器中的第二步',
      class: 'demo-guide-step-two',
      description: '换步时自动滚入视口，并使用本步骤的遮罩。',
      mask: true,
    },
  ];
  function open(next: 'global' | 'explicit' | 'modal') {
    frame.scrollIntoView({ block: 'center', behavior: 'instant' });
    kind.value = next;
    current.value = 0;
    visible.value = true;
  }
  function close() {
    visible.value = false;
  }

  function Guide({ explicit = false, modal = false }: { explicit?: boolean; modal?: boolean }) @{
    <UserGuide
      steps={steps}
      visible={visible}
      current={current}
      onChange={(next: number) => {
        current.value = next;
      }}
      onFinish={close}
      onSkip={close}
      mode={modal ? 'modal' : 'popup'}
      getPopupContainer={explicit ? () => explicitHost : undefined}
      theme="primary"
      nextButtonProps={{ children: '继续容器引导' }}
      finishText="结束容器引导"
      aria-label="容器 UserGuide"
    />
  }

  <section class="demo-guide-container">
    <div class="demo-guide-actions">
      <Button onClick={() => open('global')}>使用全局容器引导</Button>
      <Button onClick={() => open('explicit')}>使用显式容器引导</Button>
      <Button onClick={() => open('modal')}>使用容器弹窗引导</Button>
    </div>
    <div
      class="demo-guide-frame"
      ref={(node: HTMLDivElement) => {
        frame = node;
      }}
    >
      <div class="demo-guide-scroller" aria-label="引导滚动区域">
        <div class="demo-guide-content">
          <button
            class="demo-guide-target demo-guide-first"
            ref={(node: HTMLButtonElement) => {
              firstTarget = node;
            }}
          >
            容器中的目标一
          </button>
          <button
            class="demo-guide-target demo-guide-second"
            ref={(node: HTMLButtonElement) => {
              secondTarget = node;
            }}
          >
            容器中的目标二
          </button>
        </div>
      </div>
      <div
        class="demo-guide-explicit-host"
        ref={(node: HTMLDivElement) => {
          explicitHost = node;
        }}
      />
      <ConfigProvider getPopupContainer={() => frame}>
        @if (visible.value) {
          @if (kind.value === 'global') {
            <Guide />
          } @else if (kind.value === 'explicit') {
            <Guide explicit />
          } @else {
            <Guide explicit modal />
          }
        }
      </ConfigProvider>
    </div>
    <style>
      .demo-guide-actions {
        display: flex;
        flex-wrap: wrap;
        gap: var(--lotus-spacing-tight);
        margin-bottom: var(--lotus-spacing-base);
      }
      .demo-guide-frame {
        position: relative;
        isolation: isolate;
        transform: translate(12px, 4px);
      }
      .demo-guide-scroller {
        height: 240px;
        overflow: auto;
        border: var(--lotus-border-width-control) solid var(--lotus-color-border);
      }
      .demo-guide-content {
        position: relative;
        height: 1100px;
      }
      .demo-guide-target {
        position: absolute;
        left: 50%;
        transform: translateX(-50%);
        padding: var(--lotus-spacing-tight);
        background: var(--lotus-color-bg-1);
        color: var(--lotus-color-text-0);
        border: var(--lotus-border-width-control) solid var(--lotus-color-border);
        border-radius: var(--lotus-border-radius-small);
      }
      .demo-guide-first {
        top: 80px;
      }
      .demo-guide-second {
        top: 800px;
      }
      .demo-guide-explicit-host {
        position: absolute;
        inset: 0;
        transform: translate(6px, 3px);
        pointer-events: none;
      }
      .demo-guide-explicit-host :global(.lotus-modal-wrapper) {
        pointer-events: auto;
      }
    </style>
  </section>
}
