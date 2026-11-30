import { track } from 'ripple';
import { Calendar, Button, Space, type CalendarEvent } from '@lotus/ripple';

export function CalendarDayBoundaryDemo() @{
    const explicit = track(false);
    let root: HTMLDivElement;
    const events = track<CalendarEvent[]>(() => [
        {
            key: 'late', children: '日末事件', start: new Date(2026, 0, 1, 23, 30),
            ...(explicit.value ? { end: new Date(2026, 0, 2, 0, 30) } : {}),
        },
        {
            key: 'early', children: '日初事件', end: new Date(2026, 0, 1, 0, 30),
            ...(explicit.value ? { start: new Date(2025, 11, 31, 23, 30) } : {}),
        },
        { key: 'cross', children: '显式跨日对照', start: new Date(2026, 0, 1, 23, 30), end: new Date(2026, 0, 2, 0, 30) },
    ]);

    function scrollToEdge(end: boolean) {
        const body = root.querySelector<HTMLElement>('.lotus-calendar-week-body');
        if (body) body.scrollTop = end ? body.scrollHeight : 0;
    }
    function renderEvent(event: CalendarEvent): string {
        const time = (date: Date) => `${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}:${String(date.getSeconds()).padStart(2, '0')}`;
        return `${event.children}（${time(event.start!)}–${time(event.end!)}）`;
    }

    <div data-calendar-boundary ref={(node: HTMLDivElement) => { root = node; }}>
        <Space wrap>
            <Button onClick={() => scrollToEdge(false)}>查看日初</Button>
            <Button onClick={() => scrollToEdge(true)}>查看日末</Button>
            <Button onClick={() => { explicit.value = true; }}>显式补齐跨日端点</Button>
            <Button onClick={() => { explicit.value = false; }}>恢复自动补全</Button>
        </Space>
        <p role="status">{explicit.value ? '两个端点均已显式提供，允许跨日' : '自动补全缺失端点，限制在已有端点当天'}</p>
        <Calendar
            mode="range"
            range={[new Date(2025, 11, 31), new Date(2026, 0, 2)]}
            events={events}
            height={320}
            scrollTop={0}
            showCurrTime={false}
            renderDateDisplay={(date: Date) => `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`}
            renderEvent={renderEvent}
            aria-label="Calendar 日界补全示例"
        />
    </div>
}
