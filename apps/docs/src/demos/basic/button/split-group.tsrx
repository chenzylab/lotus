import { track } from 'ripple';
import {
  Button,
  SplitButtonGroup,
  Dropdown,
  DropdownMenu,
  DropdownItem,
  Space,
} from '@lotus/ripple';

export function SplitButtonGroupDemo() @{
  const extra = track(false);
  const action = track('尚未操作');
  <Space vertical align="start" class="demo-split-button-group">
    <SplitButtonGroup aria-label="发布操作">
      <Button
        onClick={() => {
          action.value = '发布';
        }}
      >
        发布
      </Button>
      <Dropdown
        trigger="click"
        render={
          <DropdownMenu>
            <DropdownItem
              onClick={() => {
                action.value = '保存草稿';
              }}
            >
              保存草稿
            </DropdownItem>
          </DropdownMenu>
        }
      >
        <Button aria-label="更多发布操作">更多</Button>
      </Dropdown>
      @if (extra.value) {
        <Button
          onClick={() => {
            action.value = '预览';
          }}
        >
          预览
        </Button>
      }
    </SplitButtonGroup>
    <Button
      onClick={() => {
        extra.value = !extra.value;
      }}
    >
      切换预览按钮
    </Button>
    <output data-testid="split-action">{action.value}</output>
  </Space>
}
