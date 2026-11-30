import { describe, it, expect } from 'vitest';
import { amendEvent, splitEventByDay, groupTimedEventsByDay, extractAllDayEvents, type CalendarEvent } from './foundation.js';

describe('Calendar 缺失端点的同日补全', () => {
  it.each([
    [2026, 0, 1],
    [2026, 0, 31],
    [2028, 1, 29],
    [2026, 11, 31],
  ])('仅 start：%i-%i-%i 的日末不延伸到次日', (year, month, day) => {
    const start = new Date(year, month, day, 23, 30, 15, 123);
    const event: CalendarEvent = { key: 'late', start, children: '日末任务' };
    const result = amendEvent(event);
    expect(result).toEqual({ ...event, end: new Date(year, month, day, 23, 59, 59, 999) });
    expect(result.start).toBe(start);
    expect(event).not.toHaveProperty('end');
    expect(start.getTime()).toBe(new Date(year, month, day, 23, 30, 15, 123).getTime());
  });

  it.each([
    [2026, 0, 1],
    [2026, 1, 1],
    [2028, 2, 1],
  ])('仅 end：%i-%i-%i 的日初不延伸到前一天', (year, month, day) => {
    const end = new Date(year, month, day, 0, 30, 15, 123);
    const event: CalendarEvent = { key: 'early', end, allDay: false };
    const result = amendEvent(event);
    expect(result).toEqual({ ...event, start: new Date(year, month, day) });
    expect(result.end).toBe(end);
    expect(event).not.toHaveProperty('start');
    expect(end.getTime()).toBe(new Date(year, month, day, 0, 30, 15, 123).getTime());
  });

  it('仅 start=23:00 的一小时恰好越过日界时，结束时间也截到当天日末', () => {
    const result = amendEvent({ key: 'exact', start: new Date(2026, 0, 1, 23) });
    expect(result.end).toEqual(new Date(2026, 0, 1, 23, 59, 59, 999));
  });

  it('仅 end=01:00 时保留完整一小时，恰好从当天零点开始', () => {
    const result = amendEvent({ key: 'exact', end: new Date(2026, 0, 1, 1) });
    expect(result.start).toEqual(new Date(2026, 0, 1));
  });

  it('零点结束或最后一毫秒开始时不补出其他日期', () => {
    const midnight = new Date(2026, 0, 1);
    const last = new Date(2026, 0, 1, 23, 59, 59, 999);
    expect(amendEvent({ key: 'zero', end: midnight }).start).toEqual(midnight);
    expect(amendEvent({ key: 'last', start: last }).end).toEqual(last);
  });

  it.each([new Date(2026, 2, 8, 1, 30), new Date(2026, 10, 1, 1, 30)])('DST 切换日 %s：普通时段仍补实际经过的一小时', (date) => {
    const forward = amendEvent({ key: 'forward', start: date });
    const backward = amendEvent({ key: 'backward', end: forward.end });
    expect(forward.end!.getTime() - date.getTime()).toBe(3600000);
    expect(forward.end!.getDate()).toBe(date.getDate());
    expect(backward.start!.getTime()).toBe(date.getTime());
  });

  it('缺端点事件只在当天分组，显式跨日区间仍拆到两天', () => {
    const start = new Date(2026, 0, 1, 23, 30);
    const end = new Date(2026, 0, 2, 0, 30);
    const late = { key: 'late', start };
    const early = { key: 'early', end: new Date(2026, 0, 1, 0, 30) };
    expect(splitEventByDay(late)).toHaveLength(1);
    expect(splitEventByDay(early)).toHaveLength(1);
    const grouped = groupTimedEventsByDay([late, early]);
    expect([...grouped.keys()]).toEqual([new Date(2026, 0, 1).toISOString()]);
    expect(grouped.values().next().value!.map((event) => event.key)).toEqual(['late', 'early']);
    const explicit = { key: 'cross', start, end };
    expect(amendEvent(explicit)).toBe(explicit);
    expect(splitEventByDay(explicit)).toHaveLength(2);
    expect(groupTimedEventsByDay([explicit]).size).toBe(2);
  });

  it('缺少 end 的全天事件不多出第二天', () => {
    const event = { key: 'all-day', allDay: true, start: new Date(2026, 0, 1, 23, 30) };
    const result = extractAllDayEvents([event]);
    expect(result).toHaveLength(1);
    expect(result[0]!.start).toEqual(new Date(2026, 0, 1));
  });
});
