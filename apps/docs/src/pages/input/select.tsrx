import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { SelectBasicDemo } from '../../demos/input/select/basic.tsrx';
import { SelectSizeDemo } from '../../demos/input/select/size.tsrx';
import { SelectDisabledDemo } from '../../demos/input/select/disabled.tsrx';
import { SelectValidateStatusDemo } from '../../demos/input/select/validate-status.tsrx';
import { SelectClearDemo } from '../../demos/input/select/clear.tsrx';
import { SelectMultipleDemo } from '../../demos/input/select/multiple.tsrx';
import { SelectControlledDemo } from '../../demos/input/select/controlled.tsrx';
import { SelectFilterDemo } from '../../demos/input/select/filter.tsrx';
import { SelectFilterDropdownDemo } from '../../demos/input/select/filter-dropdown.tsrx';
import { SelectGroupDemo } from '../../demos/input/select/group.tsrx';
import { SelectGroupJsxDemo } from '../../demos/input/select/group-jsx.tsrx';
import { SelectMaxDemo } from '../../demos/input/select/max.tsrx';
import { SelectMaxTagCountDemo } from '../../demos/input/select/max-tag-count.tsrx';
import { SelectLoadingDemo } from '../../demos/input/select/loading.tsrx';
import { SelectEmptyContentDemo } from '../../demos/input/select/empty-content.tsrx';
import { SelectChangeWithObjectDemo } from '../../demos/input/select/change-with-object.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('input/select');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/input/select/basic.tsrx': SelectBasicDemo,
    '../../src/demos/input/select/size.tsrx': SelectSizeDemo,
    '../../src/demos/input/select/disabled.tsrx': SelectDisabledDemo,
    '../../src/demos/input/select/validate-status.tsrx': SelectValidateStatusDemo,
    '../../src/demos/input/select/clear.tsrx': SelectClearDemo,
    '../../src/demos/input/select/multiple.tsrx': SelectMultipleDemo,
    '../../src/demos/input/select/controlled.tsrx': SelectControlledDemo,
    '../../src/demos/input/select/filter.tsrx': SelectFilterDemo,
    '../../src/demos/input/select/filter-dropdown.tsrx': SelectFilterDropdownDemo,
    '../../src/demos/input/select/group.tsrx': SelectGroupDemo,
    '../../src/demos/input/select/group-jsx.tsrx': SelectGroupJsxDemo,
    '../../src/demos/input/select/max.tsrx': SelectMaxDemo,
    '../../src/demos/input/select/max-tag-count.tsrx': SelectMaxTagCountDemo,
    '../../src/demos/input/select/loading.tsrx': SelectLoadingDemo,
    '../../src/demos/input/select/empty-content.tsrx': SelectEmptyContentDemo,
    '../../src/demos/input/select/change-with-object.tsrx': SelectChangeWithObjectDemo,
};

// module server 生成的客户端桥接函数是异步 RPC 调用，loadDoc() 不能当同步值
// 直接用，必须走 trackAsync + @try/@pending 异步边界；trackAsync 的声明和对
// 其字段的读取必须都在同一个 @try {} 块的直接子级里（不能再包一层普通组件
// 调用），详见 specs/cross-cutting/foundation-adapter-pattern.md 相关记录。
export function SelectDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/input/select"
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
