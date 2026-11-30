/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconLanguage(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="m6.623 3.25.434.75H2.6C1.716 4 1 4.672 1 5.5S1.716 7 2.6 7h1.9c0 2.453 1.09 4.713 2.5 6.5-1.103.638-2.634 1-4 1a1.5 1.5 0 1 0 0 3c2.23 0 4.3-.696 6-1.882a10.44 10.44 0 0 0 4.854 1.82l-1.696 3.391a1.5 1.5 0 0 0 2.684 1.342L15.427 21h4.146l.585 1.17a1.5 1.5 0 0 0 2.683-1.34l-4-8a1.5 1.5 0 0 0-2.683 0l-.85 1.701q-.15-.03-.308-.031c-1.366 0-2.897-.362-4-1 1.41-1.787 2.5-4.047 2.5-6.5h1.9c.884 0 1.6-.672 1.6-1.5S16.284 4 15.4 4h-4.88L9.222 1.75a1.5 1.5 0 0 0-2.598 1.5M7.5 7h3A7.47 7.47 0 0 1 9 11.5 7.47 7.47 0 0 1 7.5 7m10 9.854L18.573 19h-2.146z" clip-rule="evenodd"/>
    </svg>;
}
