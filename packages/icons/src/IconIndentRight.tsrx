/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconIndentRight(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M1 4.5A1.5 1.5 0 0 1 2.5 3h11a1.5 1.5 0 0 1 0 3h-11A1.5 1.5 0 0 1 1 4.5m0 5A1.5 1.5 0 0 1 2.5 8h11a1.5 1.5 0 0 1 0 3h-11A1.5 1.5 0 0 1 1 9.5M2.5 13a1.5 1.5 0 0 0 0 3h11a1.5 1.5 0 0 0 0-3zM1 19.5A1.5 1.5 0 0 1 2.5 18h11a1.5 1.5 0 0 1 0 3h-11A1.5 1.5 0 0 1 1 19.5m15.94-9.879A1.5 1.5 0 1 1 19.06 7.5l3.5 3.5a1.5 1.5 0 0 1 0 2.121l-3.5 3.5a1.5 1.5 0 1 1-2.12-2.121l2.439-2.44z" clip-rule="evenodd"/>
    </svg>;
}
