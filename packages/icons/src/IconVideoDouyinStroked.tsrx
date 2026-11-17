/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconVideoDouyinStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M4 2a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h8a1 1 0 1 0 0-2H4V4h16v7a1 1 0 1 0 2 0V4a2 2 0 0 0-2-2zm5.496 5.132A1 1 0 0 0 8 8v8a1 1 0 0 0 1.496.868l7-4a1 1 0 0 0 0-1.736zM13.984 12 10 14.277V9.723zm5.997 2h-1.358v5.403h-.001a1.133 1.133 0 1 1-1.131-1.175q.195 0 .37.062v-1.396A2.493 2.493 0 0 0 15 19.362a2.493 2.493 0 0 0 2.49 2.495 2.493 2.493 0 0 0 2.491-2.495V16.67c.534.383 1.188.609 1.894.609v-1.361a1.895 1.895 0 0 1-1.894-1.897z" clip-rule="evenodd"/>
    </svg>;
}
