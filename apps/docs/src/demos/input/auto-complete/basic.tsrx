import { track } from 'ripple';
import { AutoComplete, TypographyText } from '@lotus/ripple';

const ALL_CITIES = ['北京', '上海', '广州', '深圳', '杭州', '南京', '成都', '武汉'];

export function AutoCompleteBasicDemo() @{
    const result = track<string[]>(ALL_CITIES);
    const log = track<string>('');

    <div style={{ display: 'flex', flexDirection: 'column', gap: '12px', width: '280px' }}>
        <AutoComplete
            data={result}
            placeholder="输入城市名搜索"
            showClear
            onSearch={(v) => {
                const input = String(v);
                result.value = input ? ALL_CITIES.filter((c) => c.includes(input)) : ALL_CITIES;
            }}
            onChange={(v) => { log.value = `选中：${v}`; }}
            aria-label="基础自动完成"
        />
        <TypographyText type="secondary">{log.value}</TypographyText>
    </div>
}
