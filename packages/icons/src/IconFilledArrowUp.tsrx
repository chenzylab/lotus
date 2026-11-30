/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconFilledArrowUp(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="m1.854 11.146 9.792-9.792a.5.5 0 0 1 .707 0l9.793 9.792a.5.5 0 0 1-.353.854H16v9a1 1 0 0 1-1 1H9a1 1 0 0 1-1-1v-9H2.207a.5.5 0 0 1-.353-.854"/>
    </svg>;
}
