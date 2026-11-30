/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconCalendarClockStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M20 2a2 2 0 0 1 2 2v8.528a6 6 0 0 0-2-1.186V8a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v11a1 1 0 0 0 1 1h7.805a6 6 0 0 0 1.879 2H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2zM4.5 4a.5.5 0 0 0 0 1h15a.5.5 0 0 0 0-1z" clip-rule="evenodd"/><path fill="currentColor" d="M8 15a1 1 0 0 1 1 1v1a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1v-1a1 1 0 0 1 1-1zM12.343 15a6 6 0 0 0-.258 3H11.5a1 1 0 0 1-1-1v-1a1 1 0 0 1 1-1zM8 10a1 1 0 0 1 1 1v1a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1v-1a1 1 0 0 1 1-1zM12.5 10a1 1 0 0 1 1 1v1a1 1 0 0 1-1 1h-1a1 1 0 0 1-1-1v-1a1 1 0 0 1 1-1zM17.5 10a1 1 0 0 1 1 1v.023a5.977 5.977 0 0 0-3 .522V11a1 1 0 0 1 1-1zM18 12a5 5 0 1 1 0 10 5 5 0 0 1 0-10m0 2a3 3 0 1 0 0 6 3 3 0 0 0 0-6m0 .27a.75.75 0 0 1 .75.75v1.252l1.3 1.3a.75.75 0 1 1-1.06 1.06l-1.496-1.495a.8.8 0 0 1-.103-.131.75.75 0 0 1-.141-.435v-1.55a.75.75 0 0 1 .75-.75"/>
    </svg>;
}
