import { track, untrack, effect } from 'ripple';
import {
  FeedbackFoundation,
  initialFeedbackState,
  canSubmitFeedback,
  type FeedbackState,
  type FeedbackValue,
  type FeedbackEmojiResult,
} from '@lotus/foundation/feedback/feedback';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp } from '../../_shared/maybe-tracked.js';
import { Modal, type ModalProps } from '../../show/modal/index.tsrx';
import { SideSheet, type SideSheetProps } from '../../show/side-sheet/index.tsrx';
import { TextArea, type TextAreaProps } from '../../input/text-area/index.tsrx';
import { RadioGroup, type RadioGroupProps } from '../../input/radio/group.tsrx';
import { CheckboxGroup, type CheckboxGroupProps } from '../../input/checkbox/group.tsrx';
import { Button, type ButtonProps } from '../../basic/button/index.tsrx';

export type { FeedbackValue, FeedbackEmojiResult } from '@lotus/foundation/feedback/feedback';

export interface BasicFeedbackProps {
  type?: 'text' | 'emoji' | 'radio' | 'checkbox' | 'custom';
  onValueChange?: (value: FeedbackValue) => void;
  textAreaProps?: TextAreaProps;
  radioGroupProps?: RadioGroupProps;
  checkboxGroupProps?: CheckboxGroupProps;
  renderContent?: (content: any) => any;
  onOk?: (event: MouseEvent) => void | Promise<any>;
  onCancel?: (event: MouseEvent | KeyboardEvent) => void | Promise<any>;
  okButtonProps?: Partial<ButtonProps>;
  cancelButtonProps?: Partial<ButtonProps>;
}

export interface FeedbackModalProps
  extends
    Omit<ModalProps, 'onOk' | 'onCancel' | 'okButtonProps' | 'cancelButtonProps'>,
    BasicFeedbackProps {
  mode: 'modal';
}

export interface FeedbackSideSheetProps
  extends Omit<SideSheetProps, 'onCancel'>, BasicFeedbackProps {
  mode?: 'popup';
  afterClose?: () => void;
}

export type FeedbackProps = FeedbackModalProps | FeedbackSideSheetProps;

export function Feedback({
  mode = 'popup',
  type = 'emoji',
  onValueChange,
  textAreaProps = {},
  radioGroupProps = {},
  checkboxGroupProps = {},
  renderContent,
  onOk,
  onCancel,
  okButtonProps = {},
  cancelButtonProps = {},
  afterClose,
  footer,
  children,
  class: className,
  ...containerProps
}: FeedbackProps) @{
  const localeContext = LocaleContext.get();
  const locale = track(() => (localeContext?.value ?? zhCN).Feedback);
  const initialValue =
    type === 'text'
      ? (resolveProp(textAreaProps.value) ?? textAreaProps.defaultValue ?? null)
      : type === 'radio'
        ? (resolveProp(radioGroupProps.value) ?? radioGroupProps.defaultValue ?? null)
        : type === 'checkbox'
          ? (resolveProp(checkboxGroupProps.value) ?? checkboxGroupProps.defaultValue ?? null)
          : null;
  const state = track<FeedbackState>(initialFeedbackState(initialValue));
  const value = track<FeedbackValue | null>(() => {
    if (type === 'text') return resolveProp(textAreaProps.value) ?? state.value.value;
    if (type === 'radio') return resolveProp(radioGroupProps.value) ?? state.value.value;
    if (type === 'checkbox') return resolveProp(checkboxGroupProps.value) ?? state.value.value;
    return state.value.value;
  });
  const foundation = new FeedbackFoundation({
    getState: () => untrack(() => ({ ...state.value, value: value.value })),
    setState: (patch) => {
      state.value = { ...untrack(() => state.value), ...patch };
    },
  });
  effect(() => () => foundation.destroy());
  const pending = track(() => state.value.confirmLoading || state.value.cancelLoading);
  const emoji = track(() => {
    const current = value.value;
    return current && typeof current === 'object' && !Array.isArray(current) ? current : null;
  });
  const textValue = track(() => {
    if (type === 'emoji') return resolveProp(textAreaProps.value) ?? emoji.value?.text ?? '';
    return typeof value.value === 'string' ? value.value : '';
  });
  const radioValue = track(() =>
    typeof value.value === 'string' || typeof value.value === 'number' ? value.value : undefined,
  );
  const checkboxValue = track(() => (Array.isArray(value.value) ? value.value : []));
  const placeholder = track(
    () =>
      resolveProp(textAreaProps.placeholder) ??
      (type === 'emoji' ? locale.value.optionalPlaceholder : locale.value.placeholder),
  );
  const textLabel = track(() => resolveProp(textAreaProps['aria-label']) ?? placeholder.value);
  const textDisabled = track(() => pending.value || !!resolveProp(textAreaProps.disabled));
  const radioDisabled = track(() => pending.value || !!resolveProp(radioGroupProps.disabled));
  const checkboxDisabled = track(() => pending.value || !!resolveProp(checkboxGroupProps.disabled));

  function handleTextChange(next: string, event: Event) {
    textAreaProps.onChange?.(next, event);
    if (type === 'emoji') foundation.changeReason(next, onValueChange);
    else foundation.change(next, resolveProp(textAreaProps.value) !== undefined, onValueChange);
  }
  function handleRadioChange(next: string | number) {
    radioGroupProps.onChange?.(next);
    foundation.change(next, resolveProp(radioGroupProps.value) !== undefined, onValueChange);
  }
  function handleCheckboxChange(next: Array<string | number>) {
    checkboxGroupProps.onChange?.(next);
    foundation.change(next, resolveProp(checkboxGroupProps.value) !== undefined, onValueChange);
  }
  function invoke(kind: 'confirm' | 'cancel', event: MouseEvent | KeyboardEvent) {
    const action = kind === 'confirm' ? () => onOk?.(event as MouseEvent) : () => onCancel?.(event);
    const result = foundation.invoke(kind, action);
    // 拒绝表示业务校验或提交失败；状态层保留输入，事件入口消费拒绝以允许重试。
    if (result) result.catch(() => {});
  }
  function handleOk(event: MouseEvent) {
    invoke('confirm', event);
  }
  function handleCancel(event: MouseEvent | KeyboardEvent) {
    invoke('cancel', event);
  }
  function handleVisibleChange(visible: boolean) {
    (containerProps as SideSheetProps).afterVisibleChange?.(visible);
    if (!visible && afterClose) afterClose();
  }

  const content = track(() => (
    <div class="lotus-feedback-content" aria-busy={pending.value ? 'true' : 'false'}>
      @if (type === 'emoji') {
        <>
          <div class="lotus-feedback-emojis">
            @for (
              const item of [
                { emoji: '😞', label: 'dissatisfied' },
                { emoji: '😐', label: 'neutral' },
                { emoji: '😃', label: 'satisfied' },
              ] as const;
              key item.emoji
            ) {
              <button
                type="button"
                class={[
                  'lotus-feedback-emoji',
                  emoji.value?.emoji === item.emoji ? 'lotus-feedback-emoji-selected' : '',
                ]
                  .filter(Boolean)
                  .join(' ')}
                aria-label={locale.value[item.label]}
                aria-pressed={emoji.value?.emoji === item.emoji ? 'true' : 'false'}
                disabled={pending.value}
                onClick={() => foundation.change({ emoji: item.emoji }, false, onValueChange)}
              >
                <span aria-hidden="true">{item.emoji}</span>
              </button>
            }
          </div>
          @if (emoji.value?.emoji === '😞') {
            <TextArea
              {...textAreaProps}
              value={textValue}
              disabled={textDisabled}
              placeholder={placeholder}
              aria-label={textLabel}
              onChange={handleTextChange}
            />
          }
        </>
      } @else if (type === 'text') {
        <TextArea
          {...textAreaProps}
          value={textValue}
          disabled={textDisabled}
          placeholder={placeholder}
          aria-label={textLabel}
          onChange={handleTextChange}
        />
      } @else if (type === 'radio') {
        <RadioGroup
          direction="vertical"
          {...radioGroupProps}
          value={radioValue}
          disabled={radioDisabled}
          onChange={handleRadioChange}
        />
      } @else if (type === 'checkbox') {
        <CheckboxGroup
          direction="vertical"
          {...checkboxGroupProps}
          value={checkboxValue}
          disabled={checkboxDisabled}
          onChange={handleCheckboxChange}
        />
      } @else {
        <div class="lotus-feedback-custom">{children}</div>
      }
    </div>
  ));
  const renderedContent = track(() =>
    renderContent ? renderContent(content.value) : content.value,
  );
  const modalProps = containerProps as ModalProps;
  const confirmLoading = track(() => modalProps.confirmLoading ?? state.value.confirmLoading);
  const cancelLoading = track(() => modalProps.cancelLoading ?? state.value.cancelLoading);
  const submitDisabled = track(() => pending.value || !canSubmitFeedback(value.value));
  const actions = track(() => (
    <div
      class={[
        'lotus-feedback-actions',
        mode === 'modal' && modalProps.footerFill ? 'lotus-feedback-actions-fill' : '',
      ]
        .filter(Boolean)
        .join(' ')}
    >
      @if (mode !== 'modal' || modalProps.hasCancel !== false) {
        <Button
          theme="light"
          type="tertiary"
          disabled={pending}
          loading={cancelLoading}
          onClick={handleCancel}
          {...cancelButtonProps}
        >
          {mode === 'modal' ? (modalProps.cancelText ?? locale.value.cancel) : locale.value.cancel}
        </Button>
      }
      <Button
        theme="solid"
        type={mode === 'modal' ? (modalProps.okType ?? 'primary') : 'primary'}
        disabled={submitDisabled}
        loading={confirmLoading}
        onClick={handleOk}
        {...okButtonProps}
      >
        {mode === 'modal' ? (modalProps.okText ?? locale.value.submit) : locale.value.submit}
      </Button>
    </div>
  ));
  const displayFooter = track(() => {
    const customFooter = resolveProp(footer);
    return customFooter === undefined ? actions.value : customFooter;
  });

  <>
    @if (mode === 'modal') {
      <Modal
        {...(containerProps as ModalProps)}
        class={['lotus-feedback', className].filter(Boolean).join(' ')}
        onCancel={handleCancel}
        afterClose={afterClose}
        footer={displayFooter}
      >
        {renderedContent.value}
      </Modal>
    } @else {
      <SideSheet
        placement="bottom"
        mask={false}
        disableScroll={false}
        canVerticalSetWidth={true}
        height="auto"
        {...(containerProps as SideSheetProps)}
        class={['lotus-feedback', className].filter(Boolean).join(' ')}
        onCancel={handleCancel}
        afterVisibleChange={handleVisibleChange}
        footer={displayFooter}
      >
        {renderedContent.value}
      </SideSheet>
    }
    <style>
      :global(.lotus-feedback-content) {
        display: flex;
        flex-direction: column;
        gap: var(--lotus-spacing-base);
      }
      :global(.lotus-feedback-emojis) {
        display: flex;
        align-items: center;
        justify-content: center;
        gap: var(--lotus-spacing-loose);
      }
      :global(.lotus-feedback-emoji) {
        appearance: none;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        border: var(--lotus-border-width-control) solid transparent;
        border-radius: var(--lotus-border-radius-medium);
        padding: var(--lotus-spacing-tight);
        background: transparent;
        font-size: var(--lotus-font-h1-size);
        line-height: var(--lotus-font-h1-line-height);
        cursor: pointer;
      }
      :global(.lotus-feedback-emoji:hover) {
        background: var(--lotus-color-fill-0);
      }
      :global(.lotus-feedback-emoji-selected) {
        border-color: var(--lotus-color-primary);
        background: var(--lotus-color-primary-light-default);
      }
      :global(.lotus-feedback-emoji:focus-visible) {
        outline: var(--lotus-border-width-control) solid var(--lotus-color-focus-border);
        outline-offset: var(--lotus-border-width-control);
      }
      :global(.lotus-feedback-emoji:disabled) {
        cursor: not-allowed;
        background: var(--lotus-color-disabled-fill);
        border-color: var(--lotus-color-disabled-border);
      }
      :global(.lotus-feedback-actions) {
        display: flex;
        justify-content: flex-end;
        gap: var(--lotus-spacing-base);
      }
      :global(.lotus-feedback-actions-fill) > :global(.lotus-button) {
        flex: 1;
      }
    </style>
  </>
}
