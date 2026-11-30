import { track } from 'ripple';
import { FloatButtonGroup, Button, Space, type FloatButtonGroupItem } from '@lotus/ripple';
import { IconPin, IconSetting } from '@lotus/icons';

export function FloatButtonGroupDemo() @{
  const disabled = track(false);
  const count = track(2);
  const events = track<string[]>([]);
  const items = track<FloatButtonGroupItem[]>([
    {
      value: 'pin',
      icon: <IconPin />,
      content: '固定',
      badge: { count },
      onClick: () => {
        events.value = [...events.value, 'item:pin'];
      },
    },
    {
      value: 'setting',
      icon: <IconSetting />,
      'aria-label': '独立设置',
      onClick: (event) => {
        events.value = [...events.value, 'item:setting'];
        event.stopPropagation();
      },
    },
    { value: 'disabled', content: '不可操作', disabled: true },
    {
      value: 'link',
      content: '页内链接',
      href: '#float-group-target',
      onClick: () => {
        events.value = [...events.value, `hash:${window.location.hash}`];
      },
    },
  ]);
  <Space vertical align="start" class="demo-float-button-group">
    <p id="float-group-target">
      横向平铺的浮动按钮组；此示例用 style 将固定定位改为相对定位，方便在文档中预览。
    </p>
    <FloatButtonGroup
      items={items}
      disabled={disabled}
      aria-label="文档浮动操作"
      style={{ position: 'relative', insetInlineEnd: 'auto', bottom: 'auto' }}
      onClick={(value) => {
        events.value = [...events.value, `group:${value}`];
      }}
    />
    <Space>
      <Button
        onClick={() => {
          disabled.value = !disabled.value;
        }}
      >
        切换浮动组禁用
      </Button>
      <Button
        onClick={() => {
          count.value++;
        }}
      >
        增加浮动角标
      </Button>
      <Button
        onClick={() => {
          items.value = [
            ...items.value,
            { value: `extra-${items.value.length}`, content: '新增操作' },
          ];
        }}
      >
        添加浮动操作
      </Button>
      <Button
        onClick={() => {
          items.value = [...items.value, { content: '无值操作' }];
        }}
      >
        添加无值操作
      </Button>
    </Space>
    <output data-testid="float-events">{events.value.join(' / ')}</output>
  </Space>
}
