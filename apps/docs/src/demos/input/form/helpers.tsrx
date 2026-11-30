import { track } from 'ripple';
import {
  Form,
  FormInput,
  FormInputGroup,
  FormLabel,
  FormErrorMessage,
  FormSection,
  Button,
  type FormApi,
  ConfigProvider,
  zhCN,
  enUS,
} from '@lotus/ripple';

export function FormHelpersDemo() @{
  const mounted = track(true);
  const error = track<any>(['独立错误一', '独立错误二']);
  const english = track(false);
  let api: FormApi | undefined;
  <section class="demo-form-helpers">
    <ConfigProvider locale={track(() => (english.value ? enUS : zhCN))}>
      <FormLabel
        text="独立可选标签"
        name="standalone-form-label"
        optional={true}
        extra="标签补充说明"
      />
    </ConfigProvider>
    <Button
      onClick={() => {
        english.value = !english.value;
      }}
    >
      切换标签语言
    </Button>
    <input id="standalone-form-label" />
    <FormErrorMessage error={error} helpText="独立帮助信息" showValidateIcon={true} />
    <Button
      onClick={() => {
        error.value = undefined;
      }}
    >
      显示帮助信息
    </Button>
    <Button
      onClick={() => {
        void api?.validate();
      }}
    >
      校验组合字段
    </Button>
    <Button
      onClick={() => {
        mounted.value = !mounted.value;
      }}
    >
      切换组合字段
    </Button>
    <Form
      getFormApi={(next) => {
        api = next;
      }}
    >
      <FormSection text="组合字段">
        <FormInputGroup label={{ text: '联系信息' }} extraText="两个字段共享错误区域">
          <FormInput
            field="contactName"
            label="联系人"
            placeholder="联系人"
            rules={[{ required: true, message: '请输入联系人' }]}
          />
          @if (mounted.value) {
            <FormInput
              field="contactPhone"
              label="联系电话"
              placeholder="联系电话"
              rules={[{ required: true, message: '请输入联系电话' }]}
            />
          }
        </FormInputGroup>
      </FormSection>
    </Form>
  </section>
}
