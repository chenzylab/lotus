import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { TooltipBasicDemo } from '../../demos/show/tooltip/basic.tsrx';
import { TooltipPositionDemo } from '../../demos/show/tooltip/position.tsrx';
import { OverPositionDemo } from '../../demos/show/tooltip/over.tsrx';
import { FloatingFollowDemo } from '../../demos/show/tooltip/follow.tsrx';
import { TooltipTriggerDemo } from '../../demos/show/tooltip/trigger.tsrx';
import { TooltipConditionDemo } from '../../demos/show/tooltip/condition.tsrx';
import { TooltipCustomDemo } from '../../demos/show/tooltip/custom.tsrx';
import { TooltipNoArrowDemo } from '../../demos/show/tooltip/no-arrow.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('show/tooltip');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/show/tooltip/basic.tsrx': TooltipBasicDemo,
    '../../src/demos/show/tooltip/position.tsrx': TooltipPositionDemo,
    '../../src/demos/show/tooltip/over.tsrx': OverPositionDemo,
    '../../src/demos/show/tooltip/follow.tsrx': FloatingFollowDemo,
    '../../src/demos/show/tooltip/trigger.tsrx': TooltipTriggerDemo,
    '../../src/demos/show/tooltip/condition.tsrx': TooltipConditionDemo,
    '../../src/demos/show/tooltip/custom.tsrx': TooltipCustomDemo,
    '../../src/demos/show/tooltip/no-arrow.tsrx': TooltipNoArrowDemo,
};

// module server 生成的客户端桥接函数是异步 RPC 调用，loadDoc() 不能当同步值
// 直接用，必须走 trackAsync + @try/@pending 异步边界；trackAsync 的声明和对
// 其字段的读取必须都在同一个 @try {} 块的直接子级里（不能再包一层普通组件
// 调用），详见 specs/cross-cutting/foundation-adapter-pattern.md 相关记录。
export function TooltipDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/show/tooltip"
            >
                @for (const fragment of doc.value.fragments; index i) {
                    @if (fragment.type === 'html') {
                        <div class="lotus-docs-markdown" innerHTML={fragment.html} />
                    } @else {
                        const Demo = DEMO_COMPONENTS[fragment.demo.relativePath] ?? MissingDemo;
                        <DocDemoCard highlightedSource={fragment.highlightedSource}>
                            <Demo />
                        </DocDemoCard>
                    }
                }
            </DocsLayout>
        }
    } @pending {
        <p>Loading...</p>
    }
}

function MissingDemo() {
    return <p>Demo 未找到</p>;
}
