/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconBookH5Stroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M19 3H6.998A1.997 1.997 0 0 0 5 4.999V17.17c.313-.11.65-.171 1-.171h13zM6 21a1 1 0 0 1-1-1v-.011A1 1 0 0 1 6 19h13v2zM3 4.999V20a3 3 0 0 0 3 3h14a1 1 0 0 0 1-1V3a2 2 0 0 0-2-2H6.998A3.997 3.997 0 0 0 3 4.999M7.25 8.5a.5.5 0 0 1 .5-.5h.5a.5.5 0 0 1 .5.5v1.25a.5.5 0 0 0 .5.5h.5a.5.5 0 0 0 .5-.5V8.5a.5.5 0 0 1 .5-.5h.5a.5.5 0 0 1 .5.5v5a.5.5 0 0 1-.5.5h-.5a.5.5 0 0 1-.5-.5v-1.25a.5.5 0 0 0-.5-.5h-.5a.5.5 0 0 0-.5.5v1.25a.5.5 0 0 1-.5.5h-.5a.5.5 0 0 1-.5-.5zm5.75 1v1.75a.5.5 0 0 0 .5.5h1.625a.375.375 0 0 1 0 .75H13.5a.5.5 0 0 0-.5.5v.5a.5.5 0 0 0 .5.5h3a.5.5 0 0 0 .5-.5v-2.75a.5.5 0 0 0-.5-.5h-1.625a.375.375 0 0 1 0-.75H16.5A.5.5 0 0 0 17 9v-.5a.5.5 0 0 0-.5-.5h-3a.5.5 0 0 0-.5.5z" clip-rule="evenodd"/>
    </svg>;
}
