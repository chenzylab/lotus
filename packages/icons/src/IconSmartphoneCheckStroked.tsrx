/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconSmartphoneCheckStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M4.5 3a2 2 0 0 1 2-2h11a2 2 0 0 1 2 2v18a2 2 0 0 1-2 2h-11a2 2 0 0 1-2-2zm13 0h-11v18h11zM10 18a1 1 0 1 0 0 2h4a1 1 0 1 0 0-2zm4.768-8.36a1 1 0 1 0-1.536-1.28l-1.8 2.159-.725-.726a1 1 0 1 0-1.414 1.414l1.5 1.5a1 1 0 0 0 1.475-.067z" clip-rule="evenodd"/>
    </svg>;
}
