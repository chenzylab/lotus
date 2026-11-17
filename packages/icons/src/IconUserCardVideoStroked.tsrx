/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconUserCardVideoStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M8 11H5V8h3z"/><path fill="currentColor" fill-rule="evenodd" d="M14 4a2 2 0 0 1 2 2v12a2 2 0 0 1-1.796 1.99L14 20H3l-.204-.01A2 2 0 0 1 1 18V6a2 2 0 0 1 2-2zM3 18h11V6H3zM21.553 6.724A1 1 0 0 1 23 7.618v8.764a1 1 0 0 1-1.447.894l-4-2a1 1 0 0 1-.553-.894V9.618a1 1 0 0 1 .553-.894zM19 10.236v3.528l2 1V9.236z" clip-rule="evenodd"/>
    </svg>;
}
