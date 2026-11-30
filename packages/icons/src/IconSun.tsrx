/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconSun(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M10.5 1.5a1.5 1.5 0 0 1 3 0v1a1.5 1.5 0 0 1-3 0zM10.5 21.5a1.5 1.5 0 0 1 3 0v1a1.5 1.5 0 0 1-3 0zM24 12a1.5 1.5 0 0 0-1.5-1.5h-1a1.5 1.5 0 0 0 0 3h1A1.5 1.5 0 0 0 24 12M2.5 10.5a1.5 1.5 0 0 1 0 3h-1a1.5 1.5 0 0 1 0-3zM20.485 3.515a1.5 1.5 0 0 0-2.121 0l-.707.707a1.5 1.5 0 1 0 2.121 2.121l.707-.707a1.5 1.5 0 0 0 0-2.121M4.222 17.657a1.5 1.5 0 1 1 2.121 2.121l-.707.707a1.5 1.5 0 1 1-2.121-2.121zM3.515 3.515a1.5 1.5 0 0 0 0 2.121l.707.707a1.5 1.5 0 0 0 2.121-2.121l-.707-.707a1.5 1.5 0 0 0-2.121 0M17.657 19.778a1.5 1.5 0 1 1 2.121-2.121l.707.707a1.5 1.5 0 1 1-2.121 2.121zM12 19a7 7 0 1 0 0-14 7 7 0 0 0 0 14"/>
    </svg>;
}
