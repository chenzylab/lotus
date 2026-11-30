/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconCustomerSupport(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M6.082 8.003a6.002 6.002 0 0 1 11.836 0A1 1 0 0 0 17 9v7a1 1 0 0 0 1 1h.532a4.5 4.5 0 0 1-3.674 2.486A1 1 0 0 0 14 19h-4a1 1 0 0 0-1 1v1a1 1 0 0 0 1 1h4a1 1 0 0 0 .872-.51 6.5 6.5 0 0 0 5.841-4.575A3 3 0 0 0 23 14v-3a3 3 0 0 0-3-3h-.062A8.001 8.001 0 0 0 4.062 8H4a3 3 0 0 0-3 3v3a3 3 0 0 0 3 3h2a1 1 0 0 0 1-1V9a1 1 0 0 0-.918-.997"/>
    </svg>;
}
