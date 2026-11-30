import { describe, it, expect } from 'vitest';
import {
  streamingResponseToMessage,
  streamingChatCompletionToMessage,
  type ResponseStreamChunk,
  type ChatCompletionStreamChunk,
} from './adapter-streaming.js';

describe('streamingResponseToMessage', () => {
  it('无块 → null', () => {
    expect(streamingResponseToMessage([])).toBeNull();
    expect(streamingResponseToMessage(null)).toBeNull();
  });

  it('快速路径：末块 response.completed 直接返回完整消息', () => {
    const chunks: ResponseStreamChunk[] = [
      {
        type: 'response.completed',
        response: {
          id: 'r1',
          model: 'gpt-5',
          status: 'completed',
          output: [{ type: 'message', content: [{ type: 'output_text', text: 'hi' }] }],
          output_text: 'hi',
          created_at: 123,
        },
      },
    ];
    const res = streamingResponseToMessage(chunks)!;
    expect(res.nextState).toBeNull();
    expect(res.message?.id).toBe('r1');
    expect(res.message?.output_text).toBe('hi');
    expect(res.message?.status).toBe('completed');
  });

  it('顺序 delta 累积 output_text（含 created + item.added）', () => {
    const chunks: ResponseStreamChunk[] = [
      { type: 'response.created', sequence_number: 0, response: { id: 'r2', model: 'm', created_at: 1 } },
      { type: 'response.output_item.added', sequence_number: 1, output_index: 0, item: { type: 'message' } },
      { type: 'response.output_text.delta', sequence_number: 2, output_index: 0, content_index: 0, delta: '你' },
      { type: 'response.output_text.delta', sequence_number: 3, output_index: 0, content_index: 0, delta: '好' },
    ];
    const res = streamingResponseToMessage(chunks)!;
    expect(res.message?.id).toBe('r2');
    const inner = (res.message?.content as any[])[0].content[0];
    expect(inner.text).toBe('你好');
    expect(res.message?.status).toBe('in_progress');
  });

  it('增量：分两次调用累积（第二次传 nextState）', () => {
    const first = streamingResponseToMessage([
      { type: 'response.output_item.added', sequence_number: 0, output_index: 0, item: { type: 'message' } },
      { type: 'response.output_text.delta', sequence_number: 1, output_index: 0, content_index: 0, delta: 'a' },
    ])!;
    const second = streamingResponseToMessage(
      [{ type: 'response.output_text.delta', sequence_number: 2, output_index: 0, content_index: 0, delta: 'b' }],
      first.nextState,
    )!;
    expect((second.message?.content as any[])[0].content[0].text).toBe('ab');
  });

  it('不带 output 的 response.completed 只标记完成，保留已累积内容', () => {
    const first = streamingResponseToMessage([
      { type: 'response.output_item.added', sequence_number: 0, output_index: 0, item: { type: 'message' } },
      { type: 'response.output_text.delta', sequence_number: 1, output_index: 0, content_index: 0, delta: 'hi' },
    ])!;
    const done = streamingResponseToMessage([{ type: 'response.completed', sequence_number: 2, response: { status: 'completed' } }], first.nextState)!;
    expect(done.message?.status).toBe('completed');
    expect((done.message?.content as any[])[0].content[0].text).toBe('hi');
  });

  it('纯函数：增量调用不改动上一次的消息/状态，变化的输出项获得新引用', () => {
    const first = streamingResponseToMessage([
      { type: 'response.output_item.added', sequence_number: 0, output_index: 0, item: { type: 'message' } },
      { type: 'response.output_item.added', sequence_number: 1, output_index: 1, item: { type: 'function_call', arguments: '' } },
      { type: 'response.output_text.delta', sequence_number: 2, output_index: 0, content_index: 0, delta: 'a' },
    ])!;
    const firstItems = first.message!.content as any[];
    const second = streamingResponseToMessage(
      [{ type: 'response.output_text.delta', sequence_number: 3, output_index: 0, content_index: 0, delta: 'b' }],
      first.nextState,
    )!;
    const secondItems = second.message!.content as any[];
    // 上一次的结果保持不变
    expect(firstItems[0].content[0].text).toBe('a');
    expect(first.nextState!.outputs.get(0).content[0].text).toBe('a');
    // 变化项新引用，未变化项保持原引用
    expect(secondItems[0]).not.toBe(firstItems[0]);
    expect(secondItems[0].content[0]).not.toBe(firstItems[0].content[0]);
    expect(secondItems[1]).toBe(firstItems[1]);
  });

  it('无序缓冲：块 [0,2] 先到缓冲 2，[1] 补齐后按序处理 0,1,2', () => {
    const s1 = streamingResponseToMessage([
      { type: 'response.output_item.added', sequence_number: 0, output_index: 0, item: { type: 'message' } },
      { type: 'response.output_text.delta', sequence_number: 2, output_index: 0, content_index: 0, delta: 'B' },
    ])!;
    expect(s1.message?.output_text).toBe('');
    const s2 = streamingResponseToMessage(
      [{ type: 'response.output_text.delta', sequence_number: 1, output_index: 0, content_index: 0, delta: 'A' }],
      s1.nextState,
    )!;
    expect((s2.message?.content as any[])[0].content[0].text).toBe('AB');
  });

  it('流式追加与完成响应均保留 annotations 的完整字段', () => {
    const annotation = { type: 'url_citation', title: '来源', url: 'https://example.com', logo: '/logo.svg', detail: '资料摘要' };
    const first = streamingResponseToMessage([
      { type: 'response.output_item.added', sequence_number: 0, output_index: 0, item: { type: 'message' } },
      { type: 'response.output_text.delta', sequence_number: 1, output_index: 0, content_index: 0, delta: '答案' },
    ])!;
    const second = streamingResponseToMessage([
      { type: 'response.output_text.annotation.added', sequence_number: 2, output_index: 0, content_index: 0, annotation_index: 0, annotation },
    ], first.nextState)!;
    expect((second.message?.content as any[])[0].content[0].annotations).toEqual([annotation]);
    expect((first.message?.content as any[])[0].content[0].annotations).toBeUndefined();
    const done = streamingResponseToMessage([
      { type: 'response.completed', response: { status: 'completed', output: [{ type: 'message', content: [{ type: 'output_text', text: '答案', annotations: [annotation] }] }] } },
    ])!;
    expect((done.message?.content as any[])[0].content[0].annotations).toEqual([annotation]);
  });

  it('reasoning delta 累积到 summary', () => {
    const res = streamingResponseToMessage([
      { type: 'response.output_item.added', sequence_number: 0, output_index: 0, item: { type: 'reasoning' } },
      { type: 'response.reasoning_summary_text.delta', sequence_number: 1, output_index: 0, summary_index: 0, delta: '思考' },
    ])!;
    const item = (res.message?.content as any[])[0];
    expect(item.summary[0].text).toBe('思考');
  });

  it('function_call_arguments delta 累积 + done 设 name', () => {
    const res = streamingResponseToMessage([
      { type: 'response.output_item.added', sequence_number: 0, output_index: 0, item: { type: 'function_call' } },
      { type: 'response.function_call_arguments.delta', sequence_number: 1, output_index: 0, delta: '{"a":' },
      { type: 'response.function_call_arguments.done', sequence_number: 2, output_index: 0, name: 'fn', arguments: '{"a":1}' },
    ])!;
    const item = (res.message?.content as any[])[0];
    expect(item.name).toBe('fn');
    expect(item.arguments).toBe('{"a":1}');
  });

  it('error 块记录到 message.error', () => {
    const res = streamingResponseToMessage([
      { type: 'response.created', sequence_number: 0, response: { id: 'r' } },
      { type: 'error', sequence_number: 1, code: 'E', message: 'boom' },
    ])!;
    expect(res.message?.error).toEqual({ code: 'E', message: 'boom' });
  });
});

describe('streamingChatCompletionToMessage', () => {
  const chunk = (
    id: string,
    delta: Record<string, unknown>,
    finish: string | null = null,
    index = 0,
  ): ChatCompletionStreamChunk => ({
    id,
    choices: [{ index, delta, finish_reason: finish }],
  });

  it('累积 content delta，finish_reason 非 null → completed', () => {
    const res = streamingChatCompletionToMessage([
      chunk('c1', { content: 'Hel' }),
      chunk('c1', { content: 'lo' }, 'stop'),
    ]);
    expect(res.messages).toHaveLength(1);
    const m = res.messages[0]!;
    expect(m.status).toBe('completed');
    const text = (m.content as any[])[0].content[0].text;
    expect(text).toBe('Hello');
  });

  it('增量：第二次调用传 state 只处理新片段', () => {
    const r1 = streamingChatCompletionToMessage([chunk('c2', { content: 'A' })]);
    const r2 = streamingChatCompletionToMessage(
      [chunk('c2', { content: 'A' }), chunk('c2', { content: 'B' }, 'stop')],
      r1.state,
    );
    const text = (r2.messages[0]!.content as any[])[0].content[0].text;
    expect(text).toBe('AB');
  });

  it('tool_calls 累积（function），name 为空的段不再拼接 arguments（保真 Semi 行为）', () => {
    const res = streamingChatCompletionToMessage([
      chunk('c3', { tool_calls: [{ id: 't1', function: { name: 'foo', arguments: '{"x":' } }] }),
      chunk('c3', { tool_calls: [{ id: 't1', function: { name: '', arguments: '1}' } }] }, 'tool_calls'),
    ]);
    const tool = (res.messages[0]!.content as any[]).find((c) => c.type === 'function_call');
    expect(tool.name).toBe('foo');
    expect(tool.arguments).toBe('{"x":');
  });

  it('多 choice.index 分组产出多条消息', () => {
    const res = streamingChatCompletionToMessage([
      {
        id: 'c4',
        choices: [
          { index: 0, delta: { content: 'a' }, finish_reason: 'stop' },
          { index: 1, delta: { content: 'b' }, finish_reason: 'stop' },
        ],
      },
    ]);
    expect(res.messages).toHaveLength(2);
  });
});
