import { track } from 'ripple';
import {
  Form,
  FormSection,
  FormInput,
  FormTextArea,
  FormInputNumber,
  FormCheckbox,
  FormCheckboxGroup,
  FormRadio,
  FormRadioGroup,
  FormSwitch,
  FormSelect,
  FormTagInput,
  FormPinCode,
  Button,
  type FormApi,
} from '@lotus/ripple';

export function FormBoundFieldsDemo() @{
  const values = track<Record<string, any>>({});
  const eventLog = track('等待操作');
  const disabled = track(false);
  const mounted = track(true);
  let api: FormApi | undefined;
  <section class="demo-form-bound-fields">
    <div style="display:flex;gap:8px;flex-wrap:wrap;margin-bottom:16px">
      <Button
        onClick={() => {
          api?.setValues({
            title: '外部标题',
            count: 8,
            agree: true,
            radio: true,
            enabled: true,
            teams: ['dev'],
            role: 'admin',
            tags: ['外部标签'],
            pin: '2468',
            choice: 'a',
          });
        }}
      >
        填充绑定字段
      </Button>
      <Button
        onClick={() => {
          api?.reset();
          values.value = api?.getValues() ?? {};
        }}
      >
        重置绑定字段
      </Button>
      <Button
        onClick={() => {
          disabled.value = !disabled.value;
        }}
      >
        切换表单禁用
      </Button>
      <Button
        onClick={() => {
          mounted.value = !mounted.value;
        }}
      >
        切换临时字段
      </Button>
      <Button
        onClick={() => {
          void api?.validate();
        }}
      >
        校验绑定字段
      </Button>
      <Button
        onClick={() => {
          values.value = api?.getValues() ?? {};
        }}
      >
        读取绑定字段
      </Button>
    </div>
    <Form
      disabled={disabled}
      initValues={{
        title: '',
        count: 1,
        agree: false,
        radio: false,
        enabled: false,
        teams: [],
        role: undefined,
        tags: [],
        pin: '',
        choice: undefined,
        retained: '表单初值',
      }}
      getFormApi={(next) => {
        api = next;
      }}
      onValueChange={(next) => {
        values.value = next;
      }}
    >
      <FormSection text="直接绑定字段">
        <FormInput
          field="title"
          label="绑定标题"
          rules={[{ required: true }]}
          onChange={(value, event) => {
            eventLog.value = `${value}:${event.type}`;
          }}
          placeholder="无需手写 Comp"
        />
        <FormTextArea field="notes" label={{ text: '绑定备注', class: 'demo-form-note-label', style: { fontWeight: '600' }, width: 160, align: 'right', optional: true }} />
        <FormInputNumber field="count" label="绑定数量" />
        <FormCheckbox field="agree" label="绑定确认">
          同意条款
        </FormCheckbox>
        <FormRadio field="radio" label="绑定单选">
          独立单选
        </FormRadio>
        <FormSwitch field="enabled" label="绑定开关" />
        <FormCheckboxGroup
          field="teams"
          label="绑定团队"
          options={[
            { label: '研发', value: 'dev' },
            { label: '设计', value: 'design' },
          ]}
        />
        <FormRadioGroup
          field="choice"
          label="绑定选项"
          options={[
            { label: '选项甲', value: 'a' },
            { label: '选项乙', value: 'b' },
          ]}
        />
        <FormSelect
          field="role"
          label="绑定角色"
          optionList={[
            { label: '管理员', value: 'admin' },
            { label: '访客', value: 'guest' },
          ]}
        />
        <FormTagInput field="tags" label="绑定标签" />
        <FormPinCode field="pin" label="绑定验证码" count={4} />
        @if (mounted.value) {
          <>
            <FormInput field="temporary" label="临时字段" initValue="临时初值" />
            <FormInput field="retained" label="保留字段" initValue="保留初值" keepState={true} />
          </>
        }
      </FormSection>
    </Form>
    <output class="demo-form-values">{JSON.stringify(values.value)}</output>
    <output class="demo-form-event">{eventLog.value}</output>
  </section>
}
