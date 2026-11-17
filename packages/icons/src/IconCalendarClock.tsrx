/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconCalendarClock(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M2 5v14a3 3 0 0 0 3 3h7.101a7 7 0 0 1-1.427-2H6a2 2 0 0 1-2-2V8a1 1 0 0 1 1-1h14a1 1 0 0 1 1 1v2.674c.75.356 1.426.841 2 1.427V5a3 3 0 0 0-3-3H5a3 3 0 0 0-3 3"/><path fill="currentColor" d="M16 10h1q-.81.001-1.567.176A1 1 0 0 1 16 10M13.498 10.938A1 1 0 0 0 12.5 10h-1a1 1 0 0 0-1 1v1a1 1 0 0 0 .773.974 7 7 0 0 1 2.225-2.036M7 10a1 1 0 0 0-1 1v1a1 1 0 0 0 1 1h1a1 1 0 0 0 1-1v-1a1 1 0 0 0-1-1zM6 16a1 1 0 0 1 1-1h1a1 1 0 0 1 1 1v1a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1z"/><path fill="currentColor" fill-rule="evenodd" d="M22 17a5 5 0 1 1-10 0 5 5 0 0 1 10 0m-4-2a1 1 0 1 0-2 0v2a1 1 0 0 0 .293.707l1.5 1.5a1 1 0 0 0 1.414-1.414L18 16.586z" clip-rule="evenodd"/>
    </svg>;
}
