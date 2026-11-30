import { describe, expect, it } from 'vitest';
import {
  calcFloatingStyle,
  calcTransformOrigin,
  type FloatingPosition,
  type FloatingRect,
} from './floating-position.js';

const trigger: FloatingRect = {
  top: 400,
  left: 400,
  right: 500,
  bottom: 440,
  width: 100,
  height: 40,
};
const defaults = {
  triggerRect: trigger,
  floatingSize: { width: 200, height: 100 },
  viewportWidth: 1000,
  viewportHeight: 800,
};
const corners: [FloatingPosition, number, number, string, string][] = [
  ['leftTopOver', 392, 392, 'translate(0, 0)', '0% 0%'],
  ['rightTopOver', 508, 392, 'translate(-100%, 0)', '100% 0%'],
  ['leftBottomOver', 392, 448, 'translate(0, -100%)', '0% 100%'],
  ['rightBottomOver', 508, 448, 'translate(-100%, -100%)', '100% 100%'],
];

function rect(left: number, top: number): FloatingRect {
  return { left, top, right: left + 100, bottom: top + 40, width: 100, height: 40 };
}

describe('Over 覆盖式四角定位', () => {
  it.each(corners)('%s 使用覆盖式锚点与平移', (position, left, top, transform) => {
    expect(calcFloatingStyle({ ...defaults, position })).toEqual({
      position,
      left,
      top,
      transform,
    });
  });

  it.each(corners)('%s 的两个轴都使用 spacing，0 有效', (position, left, top, transform) => {
    const leftSign = position.startsWith('left') ? -1 : 1;
    const topSign = position.includes('Top') ? -1 : 1;
    for (const spacing of [0, 20]) {
      expect(calcFloatingStyle({ ...defaults, position, spacing })).toEqual({
        position,
        left: left + leftSign * (spacing - 8),
        top: top + topSign * (spacing - 8),
        transform,
      });
    }
  });

  it.each(corners)('%s 的动画原点始终取浮层角点', (position, _left, _top, _transform, origin) => {
    expect(calcTransformOrigin(position, trigger)).toBe(origin);
    expect(calcTransformOrigin(position, trigger, false)).toBe(origin);
  });

  it.each<[FloatingPosition, FloatingRect, FloatingPosition]>([
    ['leftTopOver', rect(850, 400), 'rightTopOver'],
    ['rightTopOver', rect(50, 400), 'leftTopOver'],
    ['leftTopOver', rect(400, 730), 'leftBottomOver'],
    ['leftBottomOver', rect(400, 30), 'leftTopOver'],
    ['leftTopOver', rect(850, 730), 'rightBottomOver'],
    ['rightBottomOver', rect(50, 30), 'leftTopOver'],
    ['rightTopOver', rect(50, 730), 'leftBottomOver'],
    ['leftBottomOver', rect(850, 30), 'rightTopOver'],
  ])('%s 在目标 %j 处超出可用空间时独立翻转到 %s', (position, triggerRect, expected) => {
    const style = calcFloatingStyle({ ...defaults, position, triggerRect });
    expect(style.position).toBe(expected);
    expect(style).toEqual(
      calcFloatingStyle({
        ...defaults,
        position: expected,
        triggerRect,
        autoAdjustOverflow: false,
      }),
    );
  });

  it('禁用溢出调整时两个轴都保留首选方向', () => {
    expect(
      calcFloatingStyle({
        ...defaults,
        position: 'leftTopOver',
        triggerRect: rect(850, 730),
        autoAdjustOverflow: false,
      }).position,
    ).toBe('leftTopOver');
  });

  it('浮层超过整个视口、两侧都放不下时不反复翻转', () => {
    expect(
      calcFloatingStyle({
        ...defaults,
        position: 'rightBottomOver',
        floatingSize: { width: 1200, height: 900 },
      }).position,
    ).toBe('rightBottomOver');
  });

  it('尺寸未知的轴不调整，已测出的另一轴仍正常翻转', () => {
    const triggerRect = rect(850, 730);
    expect(
      calcFloatingStyle({
        ...defaults,
        position: 'leftTopOver',
        triggerRect,
        floatingSize: { width: 0, height: 0 },
      }).position,
    ).toBe('leftTopOver');
    expect(
      calcFloatingStyle({
        ...defaults,
        position: 'leftTopOver',
        triggerRect,
        floatingSize: { width: 0, height: 100 },
      }).position,
    ).toBe('leftBottomOver');
    expect(
      calcFloatingStyle({
        ...defaults,
        position: 'leftTopOver',
        triggerRect,
        floatingSize: { width: 200, height: 0 },
      }).position,
    ).toBe('rightTopOver');
  });

  it('margin 收缩可用视口并触发两轴翻转，但不平移最终锚点', () => {
    const triggerRect = rect(800, 700);
    expect(calcFloatingStyle({ ...defaults, position: 'leftTopOver', triggerRect }).position).toBe(
      'leftTopOver',
    );
    expect(
      calcFloatingStyle({ ...defaults, position: 'leftTopOver', triggerRect, margin: 20 }),
    ).toEqual({
      position: 'rightBottomOver',
      left: 908,
      top: 748,
      transform: 'translate(-100%, -100%)',
    });
    expect(
      calcFloatingStyle({
        ...defaults,
        position: 'leftTopOver',
        triggerRect,
        margin: { marginLeft: 0, marginTop: 0, marginRight: 20, marginBottom: 0 },
      }).position,
    ).toBe('rightTopOver');
  });

  it('Over 不应用居中箭头偏移', () => {
    const style = calcFloatingStyle({
      ...defaults,
      position: 'leftTopOver',
      showArrow: true,
      arrowPointAtCenter: false,
    });
    expect(style.arrowOffsetX).toBeUndefined();
    expect(style.arrowOffsetY).toBeUndefined();
  });
});
