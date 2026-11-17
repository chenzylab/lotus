import { track } from 'ripple';
import type { AiInputSkill } from '@lotus/foundation/show/ai-chat-input';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface TemplatePanelProps {
    skill: MaybeTracked<AiInputSkill>;
    renderTemplate: (skill: AiInputSkill, onTemplateClick: (content: string) => void) => any;
    onTemplateClick: (content: string) => void;
}

/**
 * 模版面板容器：内容完全由消费方通过 `renderTemplate` 提供（对齐 Semi 语义——
 * 模版本身是业务定制内容，lotus 不内置任何模版数据），本组件只负责承载浮层
 * 布局与把 `onTemplateClick` 回调转发给消费方渲染出的模版项。
 */
export function TemplatePanel({ skill, renderTemplate, onTemplateClick }: TemplatePanelProps) @{
    // 在 track 回调内调用 renderTemplate，skill 切换时重新渲染（模板里独立 {fn()} 插值不会响应更新）
    const content = track(() => {
        const current = resolveProp(skill);
        return current ? renderTemplate(current, onTemplateClick) : null;
    });
    <>
        <div class="lotus-ai-input-template-panel">
            {content.value}
        </div>

        <style>
            .lotus-ai-input-template-panel {
                min-width: 240px;
                max-height: 320px;
                overflow-y: auto;
            }
        </style>
    </>
}
