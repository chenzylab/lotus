/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconPinStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M9 2h6a3 3 0 0 1 0 6h-1l2.5 6a1.5 1.5 0 0 1 0 3h-9a1.5 1.5 0 0 1 0-3L10 8H9a3 3 0 0 1 0-6m6 2H9a1 1 0 0 0 0 2h6a1 1 0 0 0 0-2m-3.3 5-2 5h4.6l-2-5zm-.7 8h2v4a1 1 0 0 1-2 0z" clip-rule="evenodd"/>
    </svg>;
}
