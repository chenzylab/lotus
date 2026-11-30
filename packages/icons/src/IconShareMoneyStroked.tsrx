/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconShareMoneyStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M17 2a3.5 3.5 0 0 0-3.433 4.184L8.309 9.369a3.5 3.5 0 1 0 .07 5.198L13 17.298v-2.323l-3.603-2.13a3.5 3.5 0 0 0-.024-1.782l5.131-3.11A3.5 3.5 0 1 0 17 2m-1.5 3.5a1.5 1.5 0 1 1 3 0 1.5 1.5 0 0 1-3 0M4.5 12a1.5 1.5 0 1 1 3 0 1.5 1.5 0 0 1-3 0m11.53 1.02L18 14.99l1.97-1.97a.75.75 0 1 1 1.06 1.06l-1.927 1.927H21a.75.75 0 0 1 0 1.5h-2.25v1H21a.75.75 0 0 1 0 1.5h-2.25v1.244a.75.75 0 0 1-1.5 0v-1.244H15a.75.75 0 1 1 0-1.5h2.25v-1H15a.75.75 0 0 1 0-1.5h1.897L14.97 14.08a.75.75 0 1 1 1.06-1.06" clip-rule="evenodd"/>
    </svg>;
}
