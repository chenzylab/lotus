/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconVolume2(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M11.433 2.099A1 1 0 0 1 12 3v18a1 1 0 0 1-1.625.78L4.65 17H2a1 1 0 0 1-1-1V8a1 1 0 0 1 1-1h2.65l5.725-4.78a1 1 0 0 1 1.058-.121m2.517 6.33a1.5 1.5 0 0 1 2.121.021 5 5 0 0 1 1.429 3.5c0 1.361-.546 2.599-1.429 3.499a1.5 1.5 0 1 1-2.142-2.1c.355-.362.571-.854.571-1.4s-.216-1.037-.571-1.4a1.5 1.5 0 0 1 .021-2.12m4.895-4.284a1.5 1.5 0 0 0-1.69 2.48A6.49 6.49 0 0 1 20 12a6.49 6.49 0 0 1-2.845 5.376 1.5 1.5 0 0 0 1.69 2.479A9.49 9.49 0 0 0 23 12a9.49 9.49 0 0 0-4.155-7.855" clip-rule="evenodd"/>
    </svg>;
}
