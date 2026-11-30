import { trackAsync } from 'ripple';
import { DocsLayout } from '../../components/docs-layout.tsrx';
import { DocDemoCard } from '../../components/doc-demo-card.tsrx';
import { WeekCalendarDemo } from '../../demos/show/calendar/week.tsrx';
import { MonthCalendarDemo } from '../../demos/show/calendar/month.tsrx';
import { CalendarDayBoundaryDemo } from '../../demos/show/calendar/day-boundary.tsrx';

module server {
    import { getDoc } from '../../lib/markdown';
    export async function loadDoc() {
        return getDoc('show/calendar');
    }
}

import { loadDoc } from server;

const DEMO_COMPONENTS: Record<string, any> = {
    '../../src/demos/show/calendar/week.tsrx': WeekCalendarDemo,
    '../../src/demos/show/calendar/month.tsrx': MonthCalendarDemo,
    '../../src/demos/show/calendar/day-boundary.tsrx': CalendarDayBoundaryDemo,
};

export function CalendarDocPage() @{
    const doc = trackAsync(() => loadDoc());

    @try {
        // 0.4 起禁止在 @try 主体直接读取挂起中的异步值作为组件 prop，放进嵌套 @if 块读取
        @if (doc.value) {
            <DocsLayout
                category={doc.value.frontmatter.category}
                title={doc.value.title}
                toc={doc.value.toc}
                currentPath="/show/calendar"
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
