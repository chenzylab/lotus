import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { BasicBreadcrumbDemo } from '../../demos/navigation/breadcrumb/basic.tsrx';
import { WithIconBreadcrumbDemo } from '../../demos/navigation/breadcrumb/with-icon.tsrx';
import { SizeBreadcrumbDemo } from '../../demos/navigation/breadcrumb/size.tsrx';
import { SeparatorBreadcrumbDemo } from '../../demos/navigation/breadcrumb/separator.tsrx';
import { TruncateBreadcrumbDemo } from '../../demos/navigation/breadcrumb/truncate.tsrx';
import { CollapseBreadcrumbDemo } from '../../demos/navigation/breadcrumb/collapse.tsrx';
import { MoreTypeBreadcrumbDemo } from '../../demos/navigation/breadcrumb/more-type.tsrx';
import { RenderMoreBreadcrumbDemo } from '../../demos/navigation/breadcrumb/render-more.tsrx';
import { RouteObjectBreadcrumbDemo } from '../../demos/navigation/breadcrumb/route-object.tsrx';
import { ActiveIndexBreadcrumbDemo } from '../../demos/navigation/breadcrumb/active-index.tsrx';
import { BreadcrumbItemConfigDemo } from '../../demos/navigation/breadcrumb/item-config.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('navigation/breadcrumb');
    }
}

import { loadDoc } from server;

/** demo 引用路径（markdown.ts extractDemoRefs 产出的 relativePath）→ 真实 demo 组件的静态映射。 */
const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/navigation/breadcrumb/basic.tsrx': BasicBreadcrumbDemo,
    '../../src/demos/navigation/breadcrumb/with-icon.tsrx': WithIconBreadcrumbDemo,
    '../../src/demos/navigation/breadcrumb/size.tsrx': SizeBreadcrumbDemo,
    '../../src/demos/navigation/breadcrumb/separator.tsrx': SeparatorBreadcrumbDemo,
    '../../src/demos/navigation/breadcrumb/truncate.tsrx': TruncateBreadcrumbDemo,
    '../../src/demos/navigation/breadcrumb/collapse.tsrx': CollapseBreadcrumbDemo,
    '../../src/demos/navigation/breadcrumb/more-type.tsrx': MoreTypeBreadcrumbDemo,
    '../../src/demos/navigation/breadcrumb/render-more.tsrx': RenderMoreBreadcrumbDemo,
    '../../src/demos/navigation/breadcrumb/route-object.tsrx': RouteObjectBreadcrumbDemo,
    '../../src/demos/navigation/breadcrumb/active-index.tsrx': ActiveIndexBreadcrumbDemo,
    '../../src/demos/navigation/breadcrumb/item-config.tsrx': BreadcrumbItemConfigDemo,
};

// module server 生成的客户端桥接函数是异步 RPC 调用，loadDoc() 不能当同步值
// 直接用，必须走 trackAsync + @try/@pending 异步边界；trackAsync 的声明和对
// 其字段的读取必须都在同一个 @try {} 块的直接子级里（不能再包一层普通组件
// 调用），详见 specs/cross-cutting/foundation-adapter-pattern.md 相关记录。
export function BreadcrumbDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/navigation/breadcrumb"
            >
                @for (const fragment of doc.value.fragments; index i) {
                    @if (fragment.type === 'html') {
                        <div class="lotus-docs-markdown" innerHTML={fragment.html} />
                    } @else {
                        <DocDemoCard highlightedSource={fragment.highlightedSource}>
                            <{DEMO_COMPONENTS[fragment.demo.relativePath] ?? MissingDemo} />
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
