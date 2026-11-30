import { track } from 'ripple';
import {
  Form,
  FormDatePicker,
  FormTimePicker,
  FormSlider,
  FormTreeSelect,
  FormCascader,
  FormRating,
  FormAutoComplete,
  FormUpload,
  Button,
  type FormApi,
} from '@lotus/ripple';

export function FormComplexFieldsDemo() @{
  const values = track<Record<string, any>>({});
  const events = track('等待日期操作');
  let api: FormApi | undefined;
  <section class="demo-form-complex-fields">
    <Button
      onClick={() => {
        api?.setValues({
          date: new Date(2026, 10, 17),
          time: new Date(2026, 10, 17, 9, 30),
          slider: 35,
          tree: 'dev',
          region: ['east', 'hangzhou'],
          rating: 3,
          city: '杭州',
          files: [{ uid: 'preset', name: '说明.txt', status: 'success', size: 128 }],
        });
      }}
    >
      填充复杂字段
    </Button>
    <Button
      onClick={() => {
        api?.reset();
        values.value = api?.getValues() ?? {};
      }}
    >
      重置复杂字段
    </Button>
    <Form
      getFormApi={(next) => {
        api = next;
      }}
      onValueChange={(next) => {
        values.value = next;
      }}
    >
      <FormDatePicker
        field="date"
        label="绑定日期"
        onChangeWithDateFirst={true}
        onChange={(first, second) => {
          events.value = `${events.value}|${typeof first}:${second instanceof Date ? second.getDate() : 'empty'}`;
        }}
      />
      <FormTimePicker field="time" label="绑定时间" onChangeWithDateFirst={true} />
      <FormSlider field="slider" label="绑定滑块" />
      <FormTreeSelect
        field="tree"
        label="绑定树选"
        treeData={[
          { key: 'dev', label: '研发部门' },
          { key: 'design', label: '设计部门' },
        ]}
      />
      <FormTreeSelect
        field="treeMany"
        label="绑定树多选"
        multiple={true}
        treeData={[
          { key: 'dev', label: '研发部门' },
          { key: 'design', label: '设计部门' },
        ]}
      />
      <FormCascader
        field="region"
        label="绑定地区"
        treeData={[
          { value: 'east', label: '华东', children: [{ value: 'hangzhou', label: '杭州' }] },
        ]}
      />
      <FormRating field="rating" label="绑定评分" />
      <FormAutoComplete field="city" label="绑定城市" data={['杭州', '南京']} />
      <FormUpload field="files" label="绑定文件" action="/form-upload-demo" uploadTrigger="custom">
        选择绑定文件
      </FormUpload>
    </Form>
    <output class="demo-form-complex-values">{JSON.stringify(values.value)}</output>
    <output class="demo-form-date-event">{events.value}</output>
    <output class="demo-form-date-value">
      {values.value.date instanceof Date
        ? `Date:${values.value.date.getDate()}`
        : typeof values.value.date}
    </output>
    <output class="demo-form-time-value">
      {values.value.time instanceof Date
        ? `Date:${values.value.time.getHours()}`
        : typeof values.value.time}
    </output>
  </section>
}
