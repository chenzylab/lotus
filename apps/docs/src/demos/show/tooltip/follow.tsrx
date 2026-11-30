import { track } from 'ripple';
import { Button, Tooltip, Popover } from '@lotus/ripple';
import type { FloatingPosition } from '@lotus/ripple';

function FollowExample({
  kind,
  position,
}: {
  kind: 'tooltip' | 'popover';
  position: FloatingPosition;
}) @{
  const visible = track(false);
  const mounted = track(true);
  const content = `跟随 ${kind} ${position}`;

  <>
    <div class="demo-follow-example" data-follow-kind={kind} data-follow-position={position}>
      <p>{`${kind} / ${position}`}</p>
      <div class="demo-follow-actions">
        <Button
          size="small"
          onClick={() => {
            visible.value = true;
          }}
        >
          显示
        </Button>
        <Button
          size="small"
          onClick={() => {
            visible.value = false;
          }}
        >
          关闭
        </Button>
        <Button
          size="small"
          onClick={() => {
            mounted.value = false;
          }}
        >
          卸载
        </Button>
        <Button
          size="small"
          onClick={() => {
            mounted.value = true;
          }}
        >
          重建
        </Button>
      </div>
      <div
        class="demo-follow-outer"
        tabIndex={0}
        role="region"
        aria-label={`${kind} ${position} 外层滚动区`}
      >
        <div class="demo-follow-outer-content">
          <div
            class="demo-follow-inner"
            tabIndex={0}
            role="region"
            aria-label={`${kind} ${position} 内层滚动区`}
          >
            <div class="demo-follow-inner-content">
              <div class="demo-follow-target">
                @if (mounted.value) {
                  @if (kind === 'tooltip') {
                    <Tooltip
                      trigger="custom"
                      visible={visible}
                      content={content}
                      position={position}
                      style={{ width: '200px' }}
                      keepDOM
                      motion={false}
                      onEscKeyDown={() => {
                        visible.value = false;
                      }}
                    >
                      <Button theme="outline">跟随目标</Button>
                    </Tooltip>
                  } @else {
                    <Popover
                      trigger="custom"
                      visible={visible}
                      content={content}
                      position={position}
                      style={{ width: '200px' }}
                      keepDOM
                      motion={false}
                      spacing={8}
                      onEscKeyDown={() => {
                        visible.value = false;
                      }}
                    >
                      <Button theme="outline">跟随目标</Button>
                    </Popover>
                  }
                }
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
    <style>
      .demo-follow-example {
        width: 320px;
        max-width: 100%;
      }
      .demo-follow-actions {
        display: flex;
        gap: var(--lotus-spacing-tight);
        margin-bottom: var(--lotus-spacing-base);
      }
      .demo-follow-outer {
        height: 240px;
        overflow: auto;
        border: var(--lotus-border-width-control) solid var(--lotus-color-border);
      }
      .demo-follow-outer-content {
        height: 600px;
        padding: var(--lotus-spacing-base);
      }
      .demo-follow-inner {
        height: 160px;
        overflow: auto;
        border: var(--lotus-border-width-control) solid var(--lotus-color-border);
      }
      .demo-follow-inner-content {
        position: relative;
        width: 800px;
        height: 600px;
      }
      .demo-follow-target {
        position: absolute;
        left: 80px;
        top: 60px;
      }
    </style>
  </>
}

export function FloatingFollowDemo() @{
  <div class="demo-follow" data-floating-follow>
    <p>
      显示浮层后滚动内外两层容器，或调整窗口大小。浮层会跟随目标并重新判断方向；关闭、卸载后停止跟随。
    </p>
    <div class="demo-follow-grid">
      <FollowExample kind="tooltip" position="bottomLeft" />
      <FollowExample kind="popover" position="bottomLeft" />
      <FollowExample kind="tooltip" position="leftTopOver" />
      <FollowExample kind="popover" position="leftTopOver" />
    </div>
    <style>
      .demo-follow-grid {
        display: flex;
        flex-wrap: wrap;
        gap: var(--lotus-spacing-base);
      }
    </style>
  </div>
}
