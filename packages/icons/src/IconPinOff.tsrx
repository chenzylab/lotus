/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconPinOff(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M17.72 3.73A3 3 0 0 0 15 2H9a3 3 0 0 0 0 6h1l-2.46 5.91Zm3.96-1.12a1 1 0 0 0-1.42-1.42L1.19 20.26a1 1 0 0 0 1.42 1.42Zm-6.42 8.42L16.5 14a1.5 1.5 0 0 1 0 3H9.3ZM11 17h2v4a1 1 0 0 1-2 0z" clip-rule="evenodd"/>
    </svg>;
}
