import { track } from 'ripple';
import { TabsTabButton, Button } from '@lotus/ripple';

export function TabsTabButtonDemo() @{
  const tabs = track([
    { key: 'overview', label: '概览' },
    { key: 'details', label: '详情' },
    { key: 'disabled', label: '禁用项' },
  ]);
  const selected = track('overview');
  const label = track('概览');
  const disabled = track(false);
  const log = track('等待操作');
  function activate(key: string) {
    selected.value = key;
    log.value = `激活：${key}`;
  }
  function close(key: string) {
    tabs.value = tabs.value.filter((entry) => entry.key !== key);
    if (selected.value === key)
      selected.value = tabs.value.find((entry) => entry.key !== 'disabled')?.key ?? '';
    log.value = `关闭：${key}`;
  }
  function keyboard(event: KeyboardEvent, key: string) {
    if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault();
      activate(key);
    }
    if (event.key !== 'ArrowRight' && event.key !== 'ArrowLeft') return;
    event.preventDefault();
    const enabled = tabs.value.filter((entry) => entry.key !== 'disabled');
    const next =
      enabled[
        (enabled.findIndex((entry) => entry.key === key) +
          (event.key === 'ArrowRight' ? 1 : enabled.length - 1)) %
          enabled.length
      ];
    if (next) {
      activate(next.key);
      document.getElementById(`standalone-tab-${next.key}`)?.focus();
    }
  }
  <section class="demo-tabs-tab-button">
    <div style="display:flex;gap:8px;margin-bottom:16px">
      <Button
        onClick={() => {
          label.value = '更新概览';
        }}
      >
        更新标签文字
      </Button>
      <Button
        onClick={() => {
          disabled.value = !disabled.value;
        }}
      >
        切换标签禁用
      </Button>
    </div>
    <div role="tablist" aria-label="独立标签按钮">
      @for (const entry of tabs.value; key entry.key) {
        <TabsTabButton
          itemKey={track(() => entry.key)}
          tab={track(() => (entry.key === 'overview' ? label.value : entry.label))}
          selected={track(() => selected.value === entry.key)}
          disabled={track(() => entry.key === 'disabled' || disabled.value)}
          closable={true}
          type="card"
          id={track(() => `standalone-tab-${entry.key}`)}
          aria-controls={track(() => `standalone-panel-${entry.key}`)}
          data-demo-tab={entry.key}
          ref={(node) => {
            if (node) node.dataset.refBound = 'true';
          }}
          onClick={activate}
          handleKeyDown={keyboard}
          deleteTabItem={close}
        />
      }
    </div>
    @for (const entry of tabs.value; key entry.key) {
      <div
        id={`standalone-panel-${entry.key}`}
        role="tabpanel"
        aria-labelledby={`standalone-tab-${entry.key}`}
        hidden={selected.value !== entry.key}
      >
        {entry.label}内容
      </div>
    }
    <output>{log.value}</output>
  </section>
}
