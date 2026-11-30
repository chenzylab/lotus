/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconEdit2(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
    return <svg
        viewBox="0 0 24 24"
        fill="none"
        width="1em"
        height="1em"
        class={resolveIconProp(props.class)}
        style={resolveIconProp(props.style)}
        aria-hidden="true"
        xmlns="http://www.w3.org/2000/svg"
    >
        <path fill="currentColor" d="m16.433 4.099 3.54 3.54 1.476-1.477a1.416 1.416 0 0 0 0-2.002l-1.537-1.538a1.416 1.416 0 0 0-2.002 0zM7.758 15.876l1.19-4.167a.7.7 0 0 1 .181-.306l6.242-6.242 3.54 3.54-6.242 6.242a.7.7 0 0 1-.306.18l-4.167 1.19a.354.354 0 0 1-.438-.437"/><path fill="currentColor" d="M7.97 9.781a2.7 2.7 0 0 0-.636 1.007l-.053.164-1.19 4.166c-.508 1.776 1.134 3.418 2.91 2.91l4.167-1.19a2.7 2.7 0 0 0 1.17-.689l4.808-4.807a.5.5 0 0 1 .854.353V21a1 1 0 0 1-1 1H3a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1h9.544a.5.5 0 0 1 .354.854z"/>
    </svg>;
}
