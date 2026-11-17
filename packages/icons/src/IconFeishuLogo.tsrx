/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconFeishuLogo(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
    return <svg
        viewBox="0 0 24 24"
        fill="none"
        width="1em"
        height="1em"
        class={resolveIconProp(props.class)}
        style={resolveIconProp(props.style)}
        aria-hidden={true}
        xmlns="http://www.w3.org/2000/svg"
    >
        <path fill="currentColor" d="M6.137 3.807c2.63 2.18 4.886 4.687 6.606 7.626l1.697-1.678a8.4 8.4 0 0 1 2.818-1.82c-.478-1.616-1.255-2.955-2.318-4.281a.67.67 0 0 0-.526-.25L6.284 3.4c-.215 0-.31.27-.147.407M20.57 14.192l.01-.013.036-.064q-.02.033-.046.077M11.036 14.557c1.235.526 2.34.972 3.654 1.326 2.33.63 4.541-.312 5.633-2.396l1.32-2.633a8 8 0 0 1 1.122-1.781c-.794-.293-1.45-.442-2.312-.442a7.17 7.17 0 0 0-5.051 2.064l-2.019 1.992a14.4 14.4 0 0 1-2.347 1.87M20.795 13.775l.009-.018.006-.01q-.008.012-.015.028"/><path fill="currentColor" d="M1.625 9.749a.23.23 0 0 0-.39.166l.003 7.957c0 .228.11.44.296.563A12.95 12.95 0 0 0 8.722 20.6c2.444 0 4.827-.683 6.888-1.973.777-.488 1.388-.917 2.041-1.548a6.17 6.17 0 0 1-3.367.013C9.378 15.76 5.2 13.204 1.624 9.75"/>
    </svg>;
}
