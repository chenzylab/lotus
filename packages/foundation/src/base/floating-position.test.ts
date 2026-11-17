import { describe, it, expect } from 'vitest';
import { calcFloatingStyle, calcTransformOrigin, type FloatingRect } from './floating-position.js';

const CENTER_TRIGGER: FloatingRect = { top: 400, left: 400, right: 500, bottom: 440, width: 100, height: 40 };
const VIEWPORT = { viewportWidth: 1000, viewportHeight: 800 };
const SIZE = { width: 120, height: 40 };

describe('calcFloatingStyle: 基础锚点计算（无溢出场景）', () => {
  it('top：锚点在触发元素上方水平居中，transform 向左上平移自身尺寸', () => {
    const style = calcFloatingStyle({ position: 'top', triggerRect: CENTER_TRIGGER, floatingSize: SIZE, ...VIEWPORT });
    expect(style.position).toBe('top');
    expect(style.left).toBe(450);
    expect(style.top).toBe(392);
    expect(style.transform).toBe('translate(-50%, -100%)');
  });

  it('bottomLeft：锚点在触发元素左下角，无水平平移', () => {
    const style = calcFloatingStyle({ position: 'bottomLeft', triggerRect: CENTER_TRIGGER, floatingSize: SIZE, ...VIEWPORT });
    expect(style.position).toBe('bottomLeft');
    expect(style.left).toBe(400);
    expect(style.top).toBe(448);
  });

  it('right：锚点在触发元素右侧垂直居中', () => {
    const style = calcFloatingStyle({ position: 'right', triggerRect: CENTER_TRIGGER, floatingSize: SIZE, ...VIEWPORT });
    expect(style.position).toBe('right');
    expect(style.left).toBe(508);
    expect(style.top).toBe(420);
  });

  it('spacing 自定义间距生效', () => {
    const style = calcFloatingStyle({ position: 'top', triggerRect: CENTER_TRIGGER, floatingSize: SIZE, spacing: 20, ...VIEWPORT });
    expect(style.top).toBe(380);
  });
});

describe('calcFloatingStyle: autoAdjustOverflow 溢出翻转', () => {
  it('触发元素贴近视口顶部时，position=top 因空间不足翻转为 bottom', () => {
    const nearTopTrigger: FloatingRect = { top: 10, left: 400, right: 500, bottom: 50, width: 100, height: 40 };
    const style = calcFloatingStyle({ position: 'top', triggerRect: nearTopTrigger, floatingSize: SIZE, ...VIEWPORT });
    expect(style.position).toBe('bottom');
  });

  it('触发元素贴近视口底部时，position=bottom 因空间不足翻转为 top', () => {
    const nearBottomTrigger: FloatingRect = { top: 770, left: 400, right: 500, bottom: 795, width: 100, height: 25 };
    const style = calcFloatingStyle({ position: 'bottom', triggerRect: nearBottomTrigger, floatingSize: SIZE, ...VIEWPORT });
    expect(style.position).toBe('top');
  });

  it('两侧空间都不足时保留首选方向（不做过度降级）', () => {
    const tinyViewport = { viewportWidth: 1000, viewportHeight: 60 };
    const trigger: FloatingRect = { top: 10, left: 400, right: 500, bottom: 50, width: 100, height: 40 };
    const style = calcFloatingStyle({ position: 'top', triggerRect: trigger, floatingSize: SIZE, ...tinyViewport });
    expect(style.position).toBe('top');
  });

  it('autoAdjustOverflow=false 时即使溢出也不翻转', () => {
    const nearTopTrigger: FloatingRect = { top: 10, left: 400, right: 500, bottom: 50, width: 100, height: 40 };
    const style = calcFloatingStyle({ position: 'top', triggerRect: nearTopTrigger, floatingSize: SIZE, autoAdjustOverflow: false, ...VIEWPORT });
    expect(style.position).toBe('top');
  });

  it('水平方向溢出（position=left 贴近视口左边）翻转为 right', () => {
    const nearLeftTrigger: FloatingRect = { top: 400, left: 10, right: 60, bottom: 440, width: 50, height: 40 };
    const style = calcFloatingStyle({ position: 'left', triggerRect: nearLeftTrigger, floatingSize: SIZE, ...VIEWPORT });
    expect(style.position).toBe('right');
  });
});

describe('calcFloatingStyle: 交叉轴溢出换对齐方式（对齐 Semi）', () => {
  const wide = { width: 300, height: 40 };

  it('bottom 贴视口左边缘、居中会溢出时改为 bottomLeft', () => {
    const t: FloatingRect = { top: 100, left: 10, right: 60, bottom: 140, width: 50, height: 40 };
    expect(calcFloatingStyle({ position: 'bottom', triggerRect: t, floatingSize: wide, ...VIEWPORT }).position).toBe('bottomLeft');
  });

  it('top 贴视口右边缘时改为 topRight', () => {
    const t: FloatingRect = { top: 400, left: 940, right: 990, bottom: 440, width: 50, height: 40 };
    expect(calcFloatingStyle({ position: 'top', triggerRect: t, floatingSize: wide, ...VIEWPORT }).position).toBe('topRight');
  });

  it('bottomLeft 向右溢出且居中也放不下时改为 bottomRight', () => {
    const t: FloatingRect = { top: 100, left: 800, right: 990, bottom: 140, width: 190, height: 40 };
    expect(calcFloatingStyle({ position: 'bottomLeft', triggerRect: t, floatingSize: wide, ...VIEWPORT }).position).toBe('bottomRight');
  });

  it('right 贴视口顶部、垂直居中溢出时改为 rightTop', () => {
    const t: FloatingRect = { top: 5, left: 400, right: 500, bottom: 25, width: 100, height: 20 };
    expect(calcFloatingStyle({ position: 'right', triggerRect: t, floatingSize: { width: 100, height: 200 }, ...VIEWPORT }).position).toBe('rightTop');
  });

  it('主轴翻转与交叉轴调整可叠加：top 贴左上角 → bottomLeft', () => {
    const t: FloatingRect = { top: 5, left: 5, right: 55, bottom: 45, width: 50, height: 40 };
    expect(calcFloatingStyle({ position: 'top', triggerRect: t, floatingSize: wide, ...VIEWPORT }).position).toBe('bottomLeft');
  });

  it('尺寸未知（0）时不调整', () => {
    const t: FloatingRect = { top: 100, left: 10, right: 60, bottom: 140, width: 50, height: 40 };
    expect(calcFloatingStyle({ position: 'bottom', triggerRect: t, floatingSize: { width: 0, height: 0 }, ...VIEWPORT }).position).toBe('bottom');
  });
});

describe('calcFloatingStyle: arrowPointAtCenter=false 时的箭头偏移（对齐 Semi）', () => {
  it('showArrow=false 时不产生任何箭头偏移（没有箭头可偏移）', () => {
    const style = calcFloatingStyle({ position: 'top', triggerRect: CENTER_TRIGGER, floatingSize: SIZE, showArrow: false, arrowPointAtCenter: false, ...VIEWPORT });
    expect(style.arrowOffsetX).toBeUndefined();
  });

  it('arrowPointAtCenter=true（默认）时不产生偏移，箭头保持在浮层中心', () => {
    const style = calcFloatingStyle({ position: 'top', triggerRect: CENTER_TRIGGER, floatingSize: SIZE, showArrow: true, ...VIEWPORT });
    expect(style.arrowOffsetX).toBeUndefined();
  });

  it('arrowPointAtCenter=false 且 position=top：trigger 中点偏视口左侧时箭头挪向左边缘', () => {
    const leftTrigger: FloatingRect = { top: 400, left: 50, right: 150, bottom: 440, width: 100, height: 40 };
    const style = calcFloatingStyle({ position: 'top', triggerRect: leftTrigger, floatingSize: SIZE, showArrow: true, arrowPointAtCenter: false, ...VIEWPORT });
    expect(style.arrowOffsetX).toBe('25%');
  });

  it('arrowPointAtCenter=false 且 position=bottom：trigger 中点偏视口右侧时箭头挪向右边缘', () => {
    const rightTrigger: FloatingRect = { top: 400, left: 850, right: 950, bottom: 440, width: 100, height: 40 };
    const style = calcFloatingStyle({ position: 'bottom', triggerRect: rightTrigger, floatingSize: SIZE, showArrow: true, arrowPointAtCenter: false, ...VIEWPORT });
    expect(style.arrowOffsetX).toBe('75%');
  });

  it('arrowPointAtCenter=false 且 position=left：trigger 中点偏视口上侧时箭头挪向上边缘', () => {
    const topTrigger: FloatingRect = { top: 50, left: 400, right: 450, bottom: 90, width: 50, height: 40 };
    const style = calcFloatingStyle({ position: 'left', triggerRect: topTrigger, floatingSize: SIZE, showArrow: true, arrowPointAtCenter: false, ...VIEWPORT });
    expect(style.arrowOffsetY).toBe('25%');
  });

  it('arrowPointAtCenter=false 且 position=topLeft（边缘对齐方向）：不产生偏移，箭头位置由 CSS 固定', () => {
    const style = calcFloatingStyle({ position: 'topLeft', triggerRect: CENTER_TRIGGER, floatingSize: SIZE, showArrow: true, arrowPointAtCenter: false, ...VIEWPORT });
    expect(style.arrowOffsetX).toBeUndefined();
    expect(style.arrowOffsetY).toBeUndefined();
  });
});

describe('calcFloatingStyle: margin 预留视口边距', () => {
  // trigger 顶部距视口 60px，浮层高 40 + spacing 8 = 48，本身放得下
  const NEAR_TOP: FloatingRect = { top: 60, left: 400, right: 500, bottom: 100, width: 100, height: 40 };

  it('不传 margin 时上方放得下，保持 top', () => {
    expect(calcFloatingStyle({ position: 'top', triggerRect: NEAR_TOP, floatingSize: SIZE, ...VIEWPORT }).position).toBe('top');
  });

  it('margin=20 时上方可用空间不足，翻转到 bottom；定位坐标不受 margin 影响', () => {
    const style = calcFloatingStyle({ position: 'top', triggerRect: NEAR_TOP, floatingSize: SIZE, margin: 20, ...VIEWPORT });
    expect(style.position).toBe('bottom');
    expect(style.top).toBe(108);
  });

  it('对象形式只在指定边生效', () => {
    const margin = { marginLeft: 0, marginTop: 0, marginRight: 0, marginBottom: 30 };
    expect(calcFloatingStyle({ position: 'top', triggerRect: NEAR_TOP, floatingSize: SIZE, margin, ...VIEWPORT }).position).toBe('top');
    const nearBottom: FloatingRect = { top: 700, left: 400, right: 500, bottom: 740, width: 100, height: 40 };
    expect(calcFloatingStyle({ position: 'bottom', triggerRect: nearBottom, floatingSize: SIZE, margin, ...VIEWPORT }).position).toBe('top');
  });
});

describe('calcTransformOrigin', () => {
  it('居中方向取贴近 trigger 那条边的中点', () => {
    expect(calcTransformOrigin('top', CENTER_TRIGGER)).toBe('50% 100%');
    expect(calcTransformOrigin('right', CENTER_TRIGGER)).toBe('0% 50%');
  });

  it('角对齐方向默认挪到 trigger 中线，transformFromCenter=false 时取角点', () => {
    expect(calcTransformOrigin('bottomLeft', CENTER_TRIGGER)).toBe('50px 0%');
    expect(calcTransformOrigin('topRight', CENTER_TRIGGER)).toBe('calc(100% - 50px) 100%');
    expect(calcTransformOrigin('leftBottom', CENTER_TRIGGER)).toBe('100% calc(100% - 20px)');
    expect(calcTransformOrigin('bottomLeft', CENTER_TRIGGER, false)).toBe('0% 0%');
  });
});
