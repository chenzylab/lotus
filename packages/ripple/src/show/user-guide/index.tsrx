import { track, effect, untrack, Portal } from 'ripple';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { ConfigContext } from '../../other/config-provider/config-context.js';
import { lockBodyScroll, unlockBodyScroll } from '@lotus/foundation/base/scroll-lock';
import {
  resolveStepTarget,
  resolveSpotlightPadding,
  computeSpotlightRect,
  isRectInViewport,
  computeUserGuideFloatingStyle,
  UserGuideFoundation,
  type UserGuideState,
  type UserGuideMode,
  type UserGuideStepData,
} from '@lotus/foundation/show/user-guide';
import type { FloatingPosition, FloatingRect } from '@lotus/foundation/base/floating-position';
import { Button, type ButtonProps } from '../../basic/button/index.tsrx';
import { Modal } from '../modal/index.tsrx';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export type { UserGuideMode };
export type UserGuideStep = UserGuideStepData;

export interface UserGuideProps {
  steps?: MaybeTracked<UserGuideStep[]>;
  visible?: MaybeTracked<boolean>;
  current?: MaybeTracked<number>;
  mode?: UserGuideMode;
  getPopupContainer?: () => HTMLElement;
  mask?: MaybeTracked<boolean>;
  theme?: 'default' | 'primary';
  position?: FloatingPosition;
  spotlightPadding?: number;
  showPrevButton?: boolean;
  showSkipButton?: boolean;
  finishText?: string;
  nextButtonProps?: ButtonProps;
  prevButtonProps?: ButtonProps;
  onChange?: (current: number) => void;
  onNext?: (current: number) => void;
  onPrev?: (current: number) => void;
  onSkip?: () => void;
  onFinish?: () => void;
  zIndex?: number;
  style?: Record<string, any>;
  class?: string;
  'aria-label'?: string;
}

function rectFromElement(el: Element): FloatingRect {
  const r = el.getBoundingClientRect();
  return {
    top: r.top,
    left: r.left,
    right: r.right,
    bottom: r.bottom,
    width: r.width,
    height: r.height,
  };
}

/**
 * UserGuide：分步引导组件。popup 模式用 SVG `<mask>` 做镂空遮罩（对齐 Semi 思路——
 * 比 box-shadow 技巧更干净，支持任意圆角，且能用透明矩形精确分区拦截点击、镂空区域
 * 内部完全穿透），浮层不锚定目标元素本身，而是以"高亮框矩形"作为虚拟锚点传给
 * `calcFloatingStyle`（与 Tooltip/Popover 共享同一定位引擎，不重新实现坐标数学）。
 *
 * 卡片与遮罩共用挂载容器；滚动和窗口尺寸变化只重新定位，打开或换步才滚入视口。
 * 平移容器的原点偏移在 portal 根节点补偿。保留 Foundation 边界钳制与键盘导航。
 */
export function UserGuide({
  steps: stepsProp = [],
  visible: visibleProp = false,
  current: currentProp,
  mode = 'popup',
  getPopupContainer,
  mask = true,
  theme = 'default',
  position = 'bottom',
  spotlightPadding,
  showPrevButton = true,
  showSkipButton = true,
  finishText,
  nextButtonProps = {},
  prevButtonProps = {},
  onChange,
  onNext,
  onPrev,
  onSkip,
  onFinish,
  zIndex = 1030,
  style,
  class: className,
  'aria-label': ariaLabel,
}: UserGuideProps) @{
  const visible = track(() => !!resolveProp(visibleProp));
  const steps = track(() => resolveProp(stepsProp));
  const isControlled = currentProp !== undefined;
  const localeTracked = LocaleContext.get();
  const locale = track(() => localeTracked?.value ?? zhCN);

  const state = track<UserGuideState>({
    current: isControlled ? (untrack(() => resolveProp(currentProp)) ?? 0) : 0,
  });
  const spotlightRect = track<FloatingRect | null>(null);
  const floatingSize = track<{ width: number; height: number }>({ width: 0, height: 0 });
  const portalRoot = track<HTMLElement | null>(null);
  const configTracked = ConfigContext.get();

  function resolvePortalTarget(): HTMLElement | null {
    const configured = getPopupContainer ?? configTracked?.value.getPopupContainer;
    return configured ? configured() : typeof document !== 'undefined' ? document.body : null;
  }

  effect(() => {
    if (mode !== 'popup' || !visible.value || !steps.value.length || getPopupContainer) return;
    lockBodyScroll();
    return () => unlockBodyScroll();
  });

  const foundation = new UserGuideFoundation({
    getState: () => untrack(() => state.value),
    setState: (patch: Partial<UserGuideState>) => {
      state.value = { ...untrack(() => state.value), ...patch };
    },
  });

  // 受控模式下展示的 current 直接跟随外部 prop；非受控走内部 state。
  const displayCurrent = track<number>(() =>
    isControlled ? (resolveProp(currentProp) ?? 0) : state.value.current,
  );

  // 受控模式下 Foundation 读写的 state.current 必须跟随外部 prop 同步——否则
  // foundation.next()/prev() 每次都基于挂载时的陈旧初值计算，第二次及以后的
  // 推进会算出错误结果（如 stepCount=3 时 current=1 再次 next() 会得到 1 而非 2，
  // 因为 state.current 从未更新过，一直停在初始快照）。同 Resizable/Tooltip 等
  // 既有组件的受控值同步模式，effect 内读写同一 state 需要 untrack 避免死循环。
  effect(() => {
    if (!isControlled) return;
    const next = resolveProp(currentProp) ?? 0;
    const current = untrack(() => state.value).current;
    if (current === next) return;
    untrack(() => {
      state.value = { ...state.value, current: next };
    });
  });

  // visible 从 false -> true 时强制回到第一步（对齐 Semi：每次重新打开引导都从头开始）。
  const prevVisible = track<boolean>(untrack(() => visible.value));
  effect(() => {
    if (visible.value && !untrack(() => prevVisible.value)) {
      untrack(() => foundation.reset());
    }
    untrack(() => {
      prevVisible.value = visible.value;
    });
  });

  const currentStep = track<UserGuideStep | undefined>(() => steps.value[displayCurrent.value]);
  const isFirst = track<boolean>(() => displayCurrent.value <= 0);
  const isLast = track<boolean>(() => displayCurrent.value >= steps.value.length - 1);

  effect(() => {
    const step = currentStep.value;
    const root = portalRoot.value;
    if (mode !== 'popup' || !visible.value || !step || !root) {
      untrack(() => {
        spotlightRect.value = null;
      });
      return;
    }
    let frame = 0;
    function measure() {
      const target = resolveStepTarget(step);
      // fixed 元素可能以平移祖先为包含块；补偿原点后，内部统一使用视口坐标。
      const origin = root!.getBoundingClientRect();
      root!.style.left = `${(parseFloat(root!.style.left) || 0) - origin.left}px`;
      root!.style.top = `${(parseFloat(root!.style.top) || 0) - origin.top}px`;
      untrack(() => {
        spotlightRect.value = target
          ? computeSpotlightRect(
              rectFromElement(target),
              resolveSpotlightPadding(step, spotlightPadding),
            )
          : null;
      });
    }
    function scheduleMeasure() {
      cancelAnimationFrame(frame);
      frame = requestAnimationFrame(measure);
    }
    const target = resolveStepTarget(step);
    if (target) {
      // 目标可能仍在窗口范围内，却已被嵌套滚动区域裁剪；nearest 也会校正该祖先。
      const inViewport = isRectInViewport(
        rectFromElement(target),
        window.innerWidth,
        window.innerHeight,
      );
      target.scrollIntoView({
        behavior: 'auto',
        block: inViewport ? 'nearest' : 'center',
        inline: 'nearest',
      });
    }
    measure();
    scheduleMeasure();
    window.addEventListener('resize', scheduleMeasure);
    window.addEventListener('scroll', scheduleMeasure, true);
    return () => {
      cancelAnimationFrame(frame);
      window.removeEventListener('resize', scheduleMeasure);
      window.removeEventListener('scroll', scheduleMeasure, true);
    };
  });

  // 键盘支持：ESC 触发 Skip，方向键左右触发上一步/下一步（Semi 完全空白，主动增强）。
  effect(() => {
    if (!visible.value) return;
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        onSkip && onSkip();
        return;
      }
      if (event.key === 'ArrowRight') {
        untrack(() => handleNext());
        return;
      }
      if (event.key === 'ArrowLeft') {
        untrack(() => handlePrev());
        return;
      }
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  });

  function handlePrev() {
    const next = foundation.prev(isControlled);
    if (next !== untrack(() => displayCurrent.value)) onChange?.(next);
    onPrev?.(next);
  }

  function handleNext() {
    const result = foundation.next(steps.value.length, isControlled);
    if (result.finished) {
      if (onFinish) onFinish();
      return;
    }
    onChange?.(result.current);
    onNext?.(result.current);
  }

  function handleSkip() {
    if (onSkip) onSkip();
  }

  const floatingStyle = track(() => {
    const rect = spotlightRect.value;
    const step = currentStep.value;
    if (!rect || !step) return null;
    return computeUserGuideFloatingStyle({
      spotlightRect: rect,
      position: step.position ?? position,
      floatingSize: floatingSize.value,
    });
  });

  function handleFloatingRef(node: HTMLElement | null) {
    if (!node) return;
    if (typeof ResizeObserver === 'undefined') return;
    const observer = new ResizeObserver((entries) => {
      const entry = entries[0];
      if (!entry) return;
      const next = { width: entry.contentRect.width, height: entry.contentRect.height };
      const current = untrack(() => floatingSize.value);
      if (current.width === next.width && current.height === next.height) return;
      floatingSize.value = next;
    });
    observer.observe(node);
    return () => observer.disconnect();
  }

  const maskPathId = track<string>(`lotus-user-guide-mask-${Math.random().toString(36).slice(2)}`);

  const showPrev = track<boolean>(() => showPrevButton && !isFirst.value);
  const showSkip = track<boolean>(() => showSkipButton && !isLast.value);
  const nextLabel = track(() =>
    isLast.value
      ? finishText || locale.value.UserGuide.finish
      : nextButtonProps.children || locale.value.UserGuide.next,
  );
  const showMask = track(() => currentStep.value?.mask ?? resolveProp(mask));
  const isPrimaryTheme = track<boolean>(
    () => theme === 'primary' || currentStep.value?.theme === 'primary',
  );

  const popupCardClasses = track<string>(() =>
    [
      'lotus-user-guide-card',
      `lotus-user-guide-card-theme-${isPrimaryTheme.value ? 'primary' : 'default'}`,
      className ?? '',
      currentStep.value?.class ?? '',
    ]
      .filter(Boolean)
      .join(' '),
  );

  const modalDotClasses = track<(index: number) => string>(
    () => (index: number) =>
      [
        'lotus-user-guide-modal-dot',
        index === displayCurrent.value ? 'lotus-user-guide-modal-dot-active' : '',
      ]
        .filter(Boolean)
        .join(' '),
  );

  <>
    @if (visible.value && mode === 'popup' && currentStep.value) {
      <Portal target={resolvePortalTarget()}>
        <div
          class="lotus-user-guide-portal"
          style={{ zIndex }}
          ref={(node: HTMLElement | null) => {
            portalRoot.value = node;
          }}
        >
          <svg class="lotus-user-guide-spotlight" style={{ zIndex }} aria-hidden="true">
            <defs>
              <mask id={maskPathId.value}>
                <rect width="100%" height="100%" fill="white" />
                @if (spotlightRect.value) {
                  <rect
                    x={spotlightRect.value.left}
                    y={spotlightRect.value.top}
                    width={spotlightRect.value.width}
                    height={spotlightRect.value.height}
                    rx={4}
                    fill="black"
                  />
                }
              </mask>
            </defs>
            @if (showMask.value && spotlightRect.value) {
              <g class="lotus-user-guide-spotlight-block">
                <rect
                  width="100%"
                  height="100%"
                  fill="var(--lotus-color-overlay-bg)"
                  mask={`url(#${maskPathId.value})`}
                  class="lotus-user-guide-spotlight-fill"
                />
                @if (spotlightRect.value) {
                  <>
                    <rect
                      x={0}
                      y={0}
                      width="100%"
                      height={Math.max(0, spotlightRect.value.top)}
                      fill="transparent"
                    />
                    <rect
                      x={0}
                      y={Math.max(0, spotlightRect.value.bottom)}
                      width="100%"
                      height="100%"
                      fill="transparent"
                    />
                    <rect
                      x={0}
                      y={Math.max(0, spotlightRect.value.top)}
                      width={Math.max(0, spotlightRect.value.left)}
                      height={Math.max(
                        0,
                        spotlightRect.value.bottom - Math.max(0, spotlightRect.value.top),
                      )}
                      fill="transparent"
                    />
                    <rect
                      x={Math.max(0, spotlightRect.value.right)}
                      y={Math.max(0, spotlightRect.value.top)}
                      width="100%"
                      height={Math.max(
                        0,
                        spotlightRect.value.bottom - Math.max(0, spotlightRect.value.top),
                      )}
                      fill="transparent"
                    />
                  </>
                } @else {
                  <rect width="100%" height="100%" fill="transparent" />
                }
              </g>
            }
          </svg>

          @if (spotlightRect.value) {
            <div
              class={popupCardClasses.value}
              style={{
                ...style,
                position: 'absolute',
                left: `${floatingStyle.value?.left ?? 0}px`,
                top: `${floatingStyle.value?.top ?? 0}px`,
                transform: floatingStyle.value?.transform ?? '',
                zIndex: zIndex + 1,
              }}
              role="dialog"
              aria-label={ariaLabel}
              aria-live="polite"
              ref={handleFloatingRef}
            >
              @if (currentStep.value!.showArrow !== false && !(floatingStyle.value?.position ?? currentStep.value!.position ?? position).endsWith('Over')) {
                <div
                  class={`lotus-user-guide-arrow lotus-user-guide-arrow-${floatingStyle.value?.position ?? position}`}
                />
              }
              @if (currentStep.value!.cover !== undefined) {
                <div class="lotus-user-guide-cover">{currentStep.value!.cover}</div>
              }
              <div class="lotus-user-guide-body">
                @if (currentStep.value!.title !== undefined) {
                  <div class="lotus-user-guide-title">{currentStep.value!.title}</div>
                }
                @if (currentStep.value!.description !== undefined) {
                  <div class="lotus-user-guide-description">{currentStep.value!.description}</div>
                }
              </div>
              <div class="lotus-user-guide-footer">
                <div class="lotus-user-guide-footer-left">
                  @if (steps.value.length > 1) {
                    <span class="lotus-user-guide-indicator">
                      {displayCurrent.value + 1}/{steps.value.length}
                    </span>
                  }
                </div>
                <div class="lotus-user-guide-footer-right">
                  @if (showSkip.value) {
                    <Button
                      theme={track(() => (isPrimaryTheme.value ? 'solid' : 'light'))}
                      type={track(() => (isPrimaryTheme.value ? 'primary' : 'tertiary'))}
                      size="small"
                      style={track(() =>
                        isPrimaryTheme.value
                          ? { backgroundColor: 'var(--lotus-color-fill-2)' }
                          : {},
                      )}
                      onClick={handleSkip}
                    >
                      {locale.value.UserGuide.skip}
                    </Button>
                  }
                  @if (showPrev.value) {
                    <Button
                      theme={track(() => (isPrimaryTheme.value ? 'solid' : 'light'))}
                      type={track(() => (isPrimaryTheme.value ? 'primary' : 'tertiary'))}
                      size="small"
                      style={track(() =>
                        isPrimaryTheme.value
                          ? { backgroundColor: 'var(--lotus-color-fill-2)' }
                          : {},
                      )}
                      {...prevButtonProps}
                      onClick={prevButtonProps.onClick ?? handlePrev}
                    >
                      {prevButtonProps.children ?? locale.value.UserGuide.prev}
                    </Button>
                  }
                  <Button
                    theme={track(() => (isPrimaryTheme.value ? 'borderless' : 'solid'))}
                    type="primary"
                    size="small"
                    style={track(() =>
                      isPrimaryTheme.value ? { backgroundColor: 'var(--lotus-color-bg-0)' } : {},
                    )}
                    {...nextButtonProps}
                    onClick={nextButtonProps.onClick ?? handleNext}
                  >
                    {nextLabel.value}
                  </Button>
                </div>
              </div>
            </div>
          }
        </div>
      </Portal>
    }

    @if (mode === 'modal' && steps.value.length > 0) {
      <Modal
        visible={visible}
        mask={showMask}
        getPopupContainer={getPopupContainer}
        maskClosable={false}
        closable={false}
        closeOnEsc={false}
        header={null}
        footer={null}
        centered
        zIndex={zIndex}
        class={track(() =>
          ['lotus-user-guide-modal', className ?? '', currentStep.value?.class ?? '']
            .filter(Boolean)
            .join(' '),
        )}
        style={style}
        aria-label={ariaLabel}
      >
        @if (currentStep.value) {
          <>
            @if (currentStep.value!.cover !== undefined) {
              <>
                <div class="lotus-user-guide-modal-cover">{currentStep.value!.cover}</div>
                @if (steps.value.length > 1) {
                  <div
                    class="lotus-user-guide-modal-dots"
                    role="tablist"
                    aria-label={locale.value.UserGuide.stepIndicator}
                  >
                    @for (const _step of steps.value; index i) {
                      <span class={modalDotClasses.value(i)} />
                    }
                  </div>
                }
              </>
            }
            @if (
              currentStep.value!.title !== undefined ||
              currentStep.value!.description !== undefined
            ) {
              <div class="lotus-user-guide-modal-body">
                @if (currentStep.value!.title !== undefined) {
                  <div class="lotus-user-guide-title">{currentStep.value!.title}</div>
                }
                @if (currentStep.value!.description !== undefined) {
                  <div class="lotus-user-guide-description">{currentStep.value!.description}</div>
                }
              </div>
            }
            <div class="lotus-user-guide-footer">
              <div class="lotus-user-guide-footer-left">
                @if (showSkip.value) {
                  <Button theme="borderless" size="small" onClick={handleSkip}>
                    {locale.value.UserGuide.skip}
                  </Button>
                }
              </div>
              <div class="lotus-user-guide-footer-right">
                @if (showPrev.value) {
                  <Button
                    theme="light"
                    size="small"
                    {...prevButtonProps}
                    onClick={prevButtonProps.onClick ?? handlePrev}
                  >
                    {prevButtonProps.children ?? locale.value.UserGuide.prev}
                  </Button>
                }
                <Button
                  theme="solid"
                  type="primary"
                  size="small"
                  {...nextButtonProps}
                  onClick={nextButtonProps.onClick ?? handleNext}
                >
                  {nextLabel.value}
                </Button>
              </div>
            </div>
          </>
        }
      </Modal>
    }

    <style>
      .lotus-user-guide-portal {
        position: fixed;
        top: 0;
        left: 0;
        width: 100vw;
        height: 100vh;
        pointer-events: none;
      }

      .lotus-user-guide-spotlight {
        position: absolute;
        top: 0;
        inset-inline-start: 0;
        width: 100vw;
        height: 100vh;
        pointer-events: none;
      }

      .lotus-user-guide-spotlight-block {
        pointer-events: auto;
      }

      .lotus-user-guide-spotlight-fill {
        pointer-events: none;
      }

      .lotus-user-guide-card {
        pointer-events: auto;
        box-sizing: border-box;
        width: 320px;
        max-width: calc(100vw - 32px);
        border-radius: var(--lotus-border-radius-medium);
        background: var(--lotus-color-bg-1);
        box-shadow: var(--lotus-shadow-elevated);
        overflow: hidden;
      }

      .lotus-user-guide-card-theme-primary {
        background: var(--lotus-color-primary);
        color: var(--lotus-color-bg-0);
      }

      .lotus-user-guide-arrow {
        position: absolute;
        width: 10px;
        height: 10px;
        background: inherit;
        transform: rotate(45deg);
      }

      .lotus-user-guide-arrow-top,
      .lotus-user-guide-arrow-topLeft,
      .lotus-user-guide-arrow-topRight {
        bottom: -5px;
        left: calc(50% - 5px);
      }

      .lotus-user-guide-arrow-bottom,
      .lotus-user-guide-arrow-bottomLeft,
      .lotus-user-guide-arrow-bottomRight {
        top: -5px;
        left: calc(50% - 5px);
      }

      .lotus-user-guide-arrow-left,
      .lotus-user-guide-arrow-leftTop,
      .lotus-user-guide-arrow-leftBottom {
        right: -5px;
        top: calc(50% - 5px);
      }

      .lotus-user-guide-arrow-right,
      .lotus-user-guide-arrow-rightTop,
      .lotus-user-guide-arrow-rightBottom {
        left: -5px;
        top: calc(50% - 5px);
      }

      .lotus-user-guide-cover {
        width: 100%;
      }

      .lotus-user-guide-body {
        padding: var(--lotus-spacing-base) var(--lotus-spacing-base) 0;
      }

      .lotus-user-guide-title {
        font-size: var(--lotus-font-h6-size);
        font-weight: 600;
        margin-bottom: var(--lotus-spacing-tight);
      }

      .lotus-user-guide-description {
        font-size: var(--lotus-font-body-size);
        color: var(--lotus-color-text-1);
        line-height: 1.6;
      }

      .lotus-user-guide-card-theme-primary .lotus-user-guide-description {
        color: var(--lotus-color-bg-0);
        opacity: 0.85;
      }

      .lotus-user-guide-indicator {
        font-size: var(--lotus-font-body-size);
        color: var(--lotus-color-text-2);
      }

      .lotus-user-guide-card-theme-primary .lotus-user-guide-indicator {
        color: var(--lotus-color-bg-0);
        opacity: 0.85;
      }

      .lotus-user-guide-footer {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: var(--lotus-spacing-base);
        gap: var(--lotus-spacing-tight);
      }

      .lotus-user-guide-footer-right {
        display: flex;
        align-items: center;
        gap: var(--lotus-spacing-tight);
      }

      .lotus-user-guide-modal-cover {
        width: 100%;
      }

      .lotus-user-guide-modal-body {
        padding: var(--lotus-spacing-base) 0;
        text-align: center;
      }

      .lotus-user-guide-modal-dots {
        display: flex;
        align-items: center;
        justify-content: center;
        gap: var(--lotus-spacing-tight);
        padding-bottom: var(--lotus-spacing-base);
      }

      .lotus-user-guide-modal-dot {
        width: 6px;
        height: 6px;
        border-radius: 50%;
        background: var(--lotus-color-fill-2);
      }

      .lotus-user-guide-modal-dot-active {
        background: var(--lotus-color-primary);
      }
    </style>
  </>
}
