/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconSunStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <g clip-path="url(#a)"><path fill="currentColor" d="M12 20a1.5 1.5 0 0 1 1.5 1.5v1a1.5 1.5 0 0 1-3 0v-1A1.5 1.5 0 0 1 12 20m-7.778-2.343a1.5 1.5 0 1 1 2.12 2.121l-.706.707a1.5 1.5 0 0 1-2.121-2.12zm13.435 0a1.5 1.5 0 0 1 2.121 0l.707.707a1.5 1.5 0 0 1-2.12 2.121l-.708-.707a1.5 1.5 0 0 1 0-2.12M12 5a7 7 0 1 1 0 14 7 7 0 0 1 0-14m0 2a5 5 0 1 0 0 10 5 5 0 0 0 0-10m-9.5 3.5a1.5 1.5 0 0 1 0 3h-1a1.5 1.5 0 0 1 0-3zm20 0a1.5 1.5 0 0 1 0 3h-1a1.5 1.5 0 0 1 0-3zM3.515 3.515a1.5 1.5 0 0 1 2.12 0l.708.707a1.5 1.5 0 1 1-2.121 2.12l-.707-.706a1.5 1.5 0 0 1 0-2.121m14.85 0a1.5 1.5 0 0 1 2.12 2.12l-.707.708a1.5 1.5 0 1 1-2.12-2.121zM12 0a1.5 1.5 0 0 1 1.5 1.5v1a1.5 1.5 0 0 1-3 0v-1A1.5 1.5 0 0 1 12 0"/></g><defs><clipPath id="a"><path fill="currentColor" d="M0 0h24v24H0z"/></clipPath></defs>
    </svg>;
}
