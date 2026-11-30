/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconTvCheckedStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M19.496 4.868a1 1 0 1 0-.992-1.736L11.76 6.986 5.524 3.148a1 1 0 0 0-1.048 1.704L7.967 7h-4.02C2.891 7 2 7.845 2 8.929V20.07C2 21.155 2.89 22 3.947 22h16.106C21.109 22 22 21.155 22 20.071V8.93C22 7.845 21.11 7 20.053 7h-4.287zM11.516 9H4v11h16V9h-8.484m4.731 3.664a1 1 0 0 0-1.494-1.328l-3.296 3.707-2.25-2.25a1 1 0 0 0-1.414 1.414l3 3a1 1 0 0 0 1.454-.043z" clip-rule="evenodd"/>
    </svg>;
}
