/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconUnChainStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M8 2a1 1 0 0 1 1 1v3a1 1 0 1 1-2 0V3a1 1 0 0 1 1-1m6.121 3.636a3 3 0 1 1 4.243 4.243L16.243 12a1 1 0 0 0 1.414 1.414l2.121-2.121a5 5 0 0 0-7.07-7.071l-2.122 2.121A1 1 0 0 0 12 7.757zM9.88 18.364a3 3 0 1 1-4.243-4.243L7.757 12a1 1 0 1 0-1.414-1.414l-2.121 2.121a5 5 0 0 0 7.07 7.071l2.122-2.121A1 1 0 0 0 12 16.243zM15 21a1 1 0 1 0 2 0v-3a1 1 0 1 0-2 0zM2 8a1 1 0 0 1 1-1h3a1 1 0 1 1 0 2H3a1 1 0 0 1-1-1m19 9a1 1 0 1 0 0-2h-3a1 1 0 1 0 0 2z" clip-rule="evenodd"/>
    </svg>;
}
