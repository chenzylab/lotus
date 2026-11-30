import { track } from 'ripple';
import { Button, Tooltip, Popover, UserGuide } from '@lotus/ripple';
import type { FloatingPosition, UserGuideStep } from '@lotus/ripple';

const POSITIONS: FloatingPosition[] = [
  'leftTopOver',
  'rightTopOver',
  'leftBottomOver',
  'rightBottomOver',
];

export function OverPositionDemo() @{
  const visible = track(false);
  const steps = track<UserGuideStep[]>([]);
  let target: HTMLElement;

  function open(position: FloatingPosition) {
    steps.value = [
      {
        target: () => target,
        title: position,
        description: '卡片以对应角点覆盖目标区域。',
        position,
        spotlightPadding: 0,
      },
    ];
    visible.value = true;
  }

  <div class="demo-over" data-over-demo>
    <p>Tooltip：聚焦按钮查看覆盖式角对齐，按 Esc 关闭。</p>
    <div class="demo-over-row" data-over-kind="tooltip">
      @for (const position of POSITIONS; key position) {
        <Tooltip
          content={`Tooltip ${position}：浮层从对应角点覆盖目标区域，靠近视口边缘时两轴分别调整。`}
          style={{ width: '240px' }}
          position={position}
          trigger="focus"
          closeOnEsc
          motion={false}
        >
          <Button theme="outline">{`Tooltip ${position}`}</Button>
        </Tooltip>
      }
    </div>
    <p>Popover：点击打开，再点击卡片或按 Esc 关闭。</p>
    <div class="demo-over-row" data-over-kind="popover">
      @for (const position of POSITIONS; key position) {
        <Popover
          content={`Popover ${position}：浮层从对应角点覆盖目标区域，点击卡片即可关闭。`}
          style={{ width: '240px' }}
          position={position}
          trigger="click"
          showArrow
          clickToHide
          motion={false}
          spacing={12}
        >
          <Button theme="outline">{`Popover ${position}`}</Button>
        </Popover>
      }
    </div>
    <p>UserGuide：选择方向后，卡片覆盖下方目标；按 Esc 结束。</p>
    <div class="demo-over-row" data-over-kind="guide">
      @for (const position of POSITIONS; key position) {
        <Button theme="outline" onClick={() => open(position)}>{`引导 ${position}`}</Button>
      }
    </div>
    <div
      class="demo-over-target"
      ref={(node: HTMLElement) => {
        target = node;
      }}
    >
      引导覆盖目标
    </div>
    <UserGuide
      steps={steps}
      visible={visible}
      mask={false}
      aria-label="Over 引导"
      onSkip={() => {
        visible.value = false;
      }}
      onFinish={() => {
        visible.value = false;
      }}
    />
    <style>
      .demo-over-row {
        display: flex;
        flex-wrap: wrap;
        gap: var(--lotus-spacing-base);
      }
      .demo-over-target {
        width: 240px;
        height: 100px;
        margin: var(--lotus-spacing-loose) auto;
        display: flex;
        align-items: center;
        justify-content: center;
        border: var(--lotus-border-width-control) solid var(--lotus-color-border);
        border-radius: var(--lotus-border-radius-medium);
      }
    </style>
  </div>
}
