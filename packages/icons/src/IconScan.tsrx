/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconScan(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M1 12c0-.828.642-1.5 1.435-1.5h19.13c.793 0 1.435.672 1.435 1.5s-.642 1.5-1.435 1.5H2.435C1.642 13.5 1 12.828 1 12"/><path fill="currentColor" fill-rule="evenodd" d="M14 3.5A1.5 1.5 0 0 1 15.5 2h3A3.5 3.5 0 0 1 22 5.5v2a1.5 1.5 0 0 1-3 0v-2a.5.5 0 0 0-.5-.5h-3A1.5 1.5 0 0 1 14 3.5m-12 2A3.5 3.5 0 0 1 5.5 2h3a1.5 1.5 0 1 1 0 3h-3a.5.5 0 0 0-.5.5v2a1.5 1.5 0 1 1-3 0zM3.5 15A1.5 1.5 0 0 1 5 16.5v2a.5.5 0 0 0 .5.5h3a1.5 1.5 0 0 1 0 3h-3A3.5 3.5 0 0 1 2 18.5v-2A1.5 1.5 0 0 1 3.5 15m17 0a1.5 1.5 0 0 1 1.5 1.5v2a3.5 3.5 0 0 1-3.5 3.5h-3a1.5 1.5 0 0 1 0-3h3a.5.5 0 0 0 .5-.5v-2a1.5 1.5 0 0 1 1.5-1.5" clip-rule="evenodd"/>
    </svg>;
}
