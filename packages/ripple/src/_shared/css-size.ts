/** 将数字尺寸显式转换为 px；字符串和缺省值保持原样。 */
export function toCssSize(value: string | number | undefined): string | undefined {
    if (value === undefined) return undefined;
    return typeof value === 'number' ? `${value}px` : value;
}
