/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconCreditCardStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M20 3a3 3 0 0 1 3 3v11a3 3 0 0 1-2.846 2.996L20 20H4l-.154-.004a3 3 0 0 1-2.842-2.842L1 17V6a3 3 0 0 1 3-3zM3 17a1 1 0 0 0 1 1h16a1 1 0 0 0 1-1v-7H3zM4 5a1 1 0 0 0-1 1v2h18V6a1 1 0 0 0-1-1z"/><path fill="currentColor" d="M5 14a1 1 0 0 1 1-1h2a1 1 0 0 1 1 1v1a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1z"/>
    </svg>;
}
