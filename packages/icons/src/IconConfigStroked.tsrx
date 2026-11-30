/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconConfigStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <g fill="currentColor" fill-rule="evenodd" clip-path="url(#a)" clip-rule="evenodd"><path d="M16.954 4.235c0-.621.503-1.125 1.125-1.125h3.316a1.125 1.125 0 0 1 0 2.25h-3.316a1.125 1.125 0 0 1-1.125-1.125M13.658.9c.621 0 1.125.504 1.125 1.125v4.421a1.125 1.125 0 0 1-2.25 0V2.025c0-.621.504-1.125 1.125-1.125"/><path d="M.375 4.235c0-.621.504-1.125 1.125-1.125h12.158a1.125 1.125 0 0 1 0 2.25H1.5A1.125 1.125 0 0 1 .375 4.235M.375 11.973c0-.622.504-1.125 1.125-1.125h4.421a1.125 1.125 0 0 1 0 2.25H1.5a1.125 1.125 0 0 1-1.125-1.125M10.342 8.637c.621 0 1.125.504 1.125 1.125v4.421a1.125 1.125 0 0 1-2.25 0V9.762c0-.621.504-1.125 1.125-1.125"/><path d="M9.217 11.973c0-.622.504-1.125 1.125-1.125H22.5a1.125 1.125 0 0 1 0 2.25H10.342a1.125 1.125 0 0 1-1.125-1.125M16.954 19.71c0-.622.503-1.125 1.125-1.125h3.316a1.125 1.125 0 0 1 0 2.25h-3.316a1.125 1.125 0 0 1-1.125-1.125M13.658 16.374c.621 0 1.125.504 1.125 1.125v4.42a1.125 1.125 0 0 1-2.25 0V17.5c0-.621.504-1.125 1.125-1.125"/><path d="M.375 19.71c0-.622.504-1.125 1.125-1.125h12.158a1.125 1.125 0 0 1 0 2.25H1.5A1.125 1.125 0 0 1 .375 19.71"/></g><defs><clipPath id="a"><path fill="currentColor" d="M0 0h24v24H0z"/></clipPath></defs>
    </svg>;
}
