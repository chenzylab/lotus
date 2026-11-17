import { describe, it, expect } from 'vitest';
import { formatFileSize } from './format-size.js';

describe('formatFileSize', () => {
  it('按 B / KB / MB 分档', () => {
    expect(formatFileSize(5)).toBe('5B');
    expect(formatFileSize(2048)).toBe('2.0KB');
    expect(formatFileSize(3 * 1024 * 1024)).toBe('3.0MB');
  });
});
