import { effect, track } from 'ripple';
import { AutoComplete, ConfigProvider, zhCN, enUS, type AutoCompleteDataItem, type LocaleShape } from '@lotus/ripple';

function OptionConfigVariant({ custom }: { custom: boolean }) @{
    const mode = custom ? 'custom' : 'default';
    const events = track<string[]>([]);
    const data = track<AutoCompleteDataItem[]>(createData());
    function record(message: string) {
        events.value = [...events.value, message];
    }
    function createData(): AutoCompleteDataItem[] {
        return Array.from({ length: 18 }, (_, index) => ({
            value: `value-${String(index).padStart(2, '0')}`,
            label: `候选 ${String(index).padStart(2, '0')}`,
            disabled: index === 1,
            class: index === 0 ? 'demo-autocomplete-option' : undefined,
            style: index === 0 ? { paddingInline: 'var(--lotus-spacing-base)', fontWeight: 'var(--lotus-font-weight-semibold)' } : undefined,
        }));
    }
    function preservePanel(event: MouseEvent) {
        event.preventDefault();
        event.stopPropagation();
    }

    <section data-autocomplete-variant={mode}>
        <h4>{custom ? '自定义内容' : '默认内容'}</h4>
        <AutoComplete
            data={data}
            defaultActiveFirstOption
            maxHeight={120}
            dropdownClassName={`demo-autocomplete-panel-${mode}`}
            aria-label={`${mode} 候选配置`}
            placeholder="打开候选并使用上下键"
            renderItem={custom ? option => `自定义：${option.label}` : undefined}
            renderSelectedItem={option => `已选：${option.label}`}
            onSelectWithObject
            onSelect={option => {
                if (typeof option === 'object') record(`select:${option.value}:${data.value.includes(option.raw)}`);
            }}
            onChange={value => record(`change:${value}`)}
            onDropdownVisibleChange={visible => record(`visible:${visible}`)}
        />
        <div>
            <button onMouseDown={preservePanel} onClick={() => {
                data.value = data.value.map((item, index) => typeof item === 'object' && index === 0 ? {
                    ...item,
                    label: '候选 00 新版',
                    class: 'demo-autocomplete-option-updated',
                    style: { paddingInline: 'var(--lotus-spacing-extra-loose)', fontWeight: 'var(--lotus-font-weight-semibold)' },
                } : item);
            }}>更新 {mode} 配置</button>
            <button onMouseDown={preservePanel} onClick={() => {
                data.value = data.value.map(item => typeof item === 'object' ? { ...item, class: undefined, style: undefined } : item);
            }}>移除 {mode} 样式</button>
            <button onMouseDown={preservePanel} onClick={() => { data.value = data.value.slice(0, 2); }}>缩短 {mode} 候选</button>
            <button onMouseDown={preservePanel} onClick={() => {
                data.value = data.value.map((item, index) => typeof item === 'object' && index === 0 ? { ...item, disabled: true } : item);
            }}>禁用 {mode} 首项</button>
            <button onMouseDown={preservePanel} onClick={() => { data.value = [...data.value].reverse(); }}>重排 {mode} 候选</button>
            <button onMouseDown={preservePanel} onClick={() => { data.value = []; }}>清空 {mode} 候选</button>
            <button onMouseDown={preservePanel} onClick={() => { data.value = createData(); }}>恢复 {mode} 候选</button>
        </div>
        <output aria-label={`${mode} 候选事件`}>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

function AsyncOptionsVariant({ activeFirst }: { activeFirst: boolean }) @{
    const mode = activeFirst ? 'first' : 'none';
    const data = track<AutoCompleteDataItem[]>([]);
    const loading = track(false);
    const events = track<string[]>([]);
    let timer: ReturnType<typeof setTimeout> | undefined;
    effect(() => () => { clearTimeout(timer); });
    function record(message: string) {
        events.value = [...events.value, message];
    }

    <section data-autocomplete-async={mode}>
        <h4>异步候选（defaultActiveFirstOption={String(activeFirst)}）</h4>
        <AutoComplete
            data={data}
            loading={loading}
            defaultActiveFirstOption={activeFirst}
            aria-label={`${mode} 异步候选`}
            dropdownClassName={`demo-autocomplete-async-${mode}`}
            emptyContent="输入以加载候选"
            onSearch={value => {
                clearTimeout(timer);
                data.value = [];
                loading.value = true;
                timer = setTimeout(() => {
                    data.value = [{ value: `${value}-disabled`, label: '禁用结果', disabled: true }, { value: `${value}-result`, label: `${value} 的结果` }];
                    loading.value = false;
                }, 150);
            }}
            onSelect={value => record(`select:${value}`)}
            onChange={value => record(`change:${value}`)}
            onDropdownVisibleChange={visible => record(`visible:${visible}`)}
        />
        <output aria-label={`${mode} 异步事件`}>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function AutoCompleteOptionConfigDemo() @{
    const locale = track<LocaleShape>(zhCN);
    <div data-autocomplete-option-config>
        <ConfigProvider locale={locale}>
            <div>
                <OptionConfigVariant custom={false} />
                <OptionConfigVariant custom={true} />
                <AsyncOptionsVariant activeFirst={true} />
                <AsyncOptionsVariant activeFirst={false} />
                <button onMouseDown={(event: MouseEvent) => { event.preventDefault(); event.stopPropagation(); }} onClick={() => {
                    locale.value = locale.value.code === 'zh-CN' ? enUS : zhCN;
                }}>切换候选列表语言</button>
            </div>
        </ConfigProvider>
    </div>
}
