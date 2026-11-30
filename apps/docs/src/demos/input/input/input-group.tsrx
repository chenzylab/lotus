import { track } from 'ripple';
import {
  zhCN,
  enUS,
  InputGroup,
  Input,
  InputNumber,
  Select,
  AutoComplete,
  Cascader,
  TreeSelect,
  DatePicker,
  TimePicker,
  TagInput,
  Button,
  Space,
  ConfigProvider,
  type InputGroupSize,
} from '@lotus/ripple';

export function InputGroupDemo() @{
  const size = track<InputGroupSize>('small');
  const disabled = track(false);
  const english = track(false);
  const locale = track(() => (english.value ? enUS : zhCN));
  const focus = track(0);
  const blur = track(0);
  const childFocus = track(0);

  <ConfigProvider locale={locale}>
    <Space vertical align="start" class="demo-input-group">
      <Space>
        <Button
          onClick={() => {
            size.value = size.value === 'small' ? 'large' : 'small';
          }}
        >
          切换组合尺寸
        </Button>
        <Button
          onClick={() => {
            disabled.value = !disabled.value;
          }}
        >
          切换组合禁用
        </Button>
        <Button
          onClick={() => {
            english.value = !english.value;
          }}
        >
          切换组合语言
        </Button>
      </Space>
      <InputGroup
        size={size}
        disabled={disabled}
        label={{
          text: '查询条件',
          name: 'combo-query',
          required: true,
          optional: true,
          extra: '尺寸与禁用态统一配置',
        }}
        labelPosition="top"
        onFocus={() => {
          focus.value++;
        }}
        onBlur={() => {
          blur.value++;
        }}
      >
        <Input
          id="combo-query"
          aria-label="组合文本"
          placeholder="关键词"
          style={{ width: '100px' }}
        />
        <InputNumber aria-label="组合数字" defaultValue={1} style={{ width: '90px' }} />
        <Select
          aria-label="组合选择"
          defaultValue="all"
          optionList={[
            { value: 'all', label: '全部' },
            { value: 'open', label: '开启' },
          ]}
          style={{ width: '90px' }}
        />
      </InputGroup>
      <InputGroup size={size} disabled={disabled} aria-label="层级组合">
        <AutoComplete
          aria-label="组合自动完成"
          data={['北京', '上海']}
          placeholder="城市"
          style={{ width: '100px' }}
        />
        <Cascader
          aria-label="组合级联"
          treeData={[
            { label: '华北', value: 'north', children: [{ label: '北京', value: 'beijing' }] },
          ]}
          style={{ width: '90px' }}
        />
        <TreeSelect
          aria-label="组合树选择"
          treeData={[{ label: '文档', key: 'docs', value: 'docs' }]}
          style={{ width: '90px' }}
        />
      </InputGroup>
      <InputGroup size={size} disabled={disabled} aria-label="日期组合">
        <DatePicker aria-label="组合日期" style={{ width: '110px' }} />
        <TimePicker aria-label="组合时间" style={{ width: '90px' }} />
        <TagInput aria-label="组合标签" defaultValue={['标签']} style={{ width: '140px' }} />
      </InputGroup>
      <InputGroup
        size={size}
        disabled={disabled}
        aria-label="显式覆盖组合"
        onFocus={() => {
          focus.value++;
        }}
      >
        <Input
          aria-label="显式启用"
          disabled={false}
          size="default"
          onFocus={() => {
            childFocus.value++;
          }}
          style={{ width: '140px' }}
        />
        <Input aria-label="显式禁用" disabled={true} style={{ width: '140px' }} />
      </InputGroup>
      <output data-testid="combo-focus">{`组聚焦 ${focus.value} / 组失焦 ${blur.value} / 子聚焦 ${childFocus.value}`}</output>
    </Space>
  </ConfigProvider>
}
