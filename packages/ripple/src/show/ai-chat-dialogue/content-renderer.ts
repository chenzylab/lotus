import type {
  AiChatMessage,
  AiContentItem,
  AiAnnotation,
} from '@lotus/foundation/show/ai-chat-dialogue';
import type { MaybeTracked } from '../../_shared/maybe-tracked.js';

/** 渲染器接收响应式容器，交给自定义子组件时继续保留容器。 */
export type AiDialogueContentRenderer = (
  item: MaybeTracked<AiContentItem>,
  message: MaybeTracked<AiChatMessage>,
) => any;
export type AiDialogueContentRendererMap = Record<
  string,
  AiDialogueContentRenderer | Record<string, AiDialogueContentRenderer> | undefined
>;
export type AiAnnotationClickHandler = (items: AiAnnotation[]) => void;
