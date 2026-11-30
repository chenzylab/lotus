/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconVolume1(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M12 3a1 1 0 0 0-1.625-.78L4.65 7H2a1 1 0 0 0-1 1v8a1 1 0 0 0 1 1h2.65l5.725 4.78A1 1 0 0 0 12 21zm4.071 5.45a1.5 1.5 0 1 0-2.142 2.1c.355.362.571.854.571 1.4s-.216 1.037-.571 1.4a1.5 1.5 0 0 0 2.142 2.099 5 5 0 0 0 1.429-3.5c0-1.361-.546-2.599-1.429-3.499" clip-rule="evenodd"/>
    </svg>;
}
