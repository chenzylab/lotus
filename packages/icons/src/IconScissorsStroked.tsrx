/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconScissorsStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M20 18.5a1.5 1.5 0 1 0-2.84.669l.026.047.014.032A1.499 1.499 0 0 0 20 18.5m-16 0a1.5 1.5 0 1 0 3 0 1.5 1.5 0 0 0-3 0m18 0a3.5 3.5 0 0 1-6.613 1.598l-1.005-1.788-2.356-4.079-2.41 4.177-.005.009-1.027 1.739a3.5 3.5 0 1 1-.192-3.629l2.48-4.296-4.99-8.643a1 1 0 0 1 1.732-1l4.412 7.643 4.358-7.546a1 1 0 0 1 1.732 1l-4.934 8.546 2.456 4.254A3.5 3.5 0 0 1 22 18.5"/>
    </svg>;
}
