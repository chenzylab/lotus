/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconRefresh2(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M16.56.44a1.5 1.5 0 0 0-2.12 2.12L15.878 4H12C6.477 4 2 8.477 2 14s4.477 10 10 10 10-4.477 10-10a1.5 1.5 0 0 0-3 0 7 7 0 1 1-7-7h3.879l-1.44 1.44a1.5 1.5 0 0 0 2.122 2.12l4-4a1.5 1.5 0 0 0 0-2.12z" clip-rule="evenodd"/>
    </svg>;
}
