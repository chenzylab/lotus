/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconStopwatchStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M8.5 1a1 1 0 0 0 0 2h7a1 1 0 1 0 0-2zM12 4a9.5 9.5 0 1 0 6.674 2.74l1.033-1.033a1 1 0 0 0-1.414-1.414L17.1 5.484A9.46 9.46 0 0 0 12 4m-7.5 9.5a7.5 7.5 0 1 1 15 0 7.5 7.5 0 0 1-15 0M13 9a1 1 0 1 0-2 0v4.5a1 1 0 1 0 2 0z" clip-rule="evenodd"/>
    </svg>;
}
