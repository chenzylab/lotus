import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { LocaleConfigProviderDemo } from '../../demos/other/config-provider/locale.tsrx';
import { ModeConfigProviderDemo } from '../../demos/other/config-provider/mode.tsrx';
import { DirectionConfigProviderDemo } from '../../demos/other/config-provider/direction.tsrx';
import { PopupContainerConfigProviderDemo } from '../../demos/other/config-provider/popup-container.tsrx';
import { TimeZoneConfigProviderDemo } from '../../demos/other/config-provider/time-zone.tsrx';
import { ResponsiveConfigProviderDemo } from '../../demos/other/config-provider/responsive.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('other/config-provider');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/other/config-provider/locale.tsrx': LocaleConfigProviderDemo,
    '../../src/demos/other/config-provider/mode.tsrx': ModeConfigProviderDemo,
    '../../src/demos/other/config-provider/direction.tsrx': DirectionConfigProviderDemo,
    '../../src/demos/other/config-provider/popup-container.tsrx': PopupContainerConfigProviderDemo,
    '../../src/demos/other/config-provider/time-zone.tsrx': TimeZoneConfigProviderDemo,
    '../../src/demos/other/config-provider/responsive.tsrx': ResponsiveConfigProviderDemo,
};

export function ConfigProviderDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/other/config-provider"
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
