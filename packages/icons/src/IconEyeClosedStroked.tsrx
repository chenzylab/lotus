/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconEyeClosedStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M2.705 5.038c.531-.15 1.082.159 1.286.672.538 1.356 1.425 2.807 2.618 3.977 1.465 1.437 3.34 2.409 5.57 2.352 4.11-.104 7.121-2.653 8.287-6.252.17-.525.7-.868 1.238-.749.54.12.884.657.722 1.185-.61 1.984-1.699 3.735-3.175 5.075l2.662 3.532a1 1 0 0 1-1.597 1.205l-2.667-3.54c-.765.464-1.601.833-2.5 1.095l1.487 4.087a1 1 0 1 1-1.879.684l-1.595-4.383a12 12 0 0 1-.932.061 9 9 0 0 1-1.035-.033L9.61 18.361a1 1 0 1 1-1.88-.684l1.483-4.074a9.6 9.6 0 0 1-2.39-1.173l-2.715 3.605A1 1 0 0 1 2.51 14.83l2.757-3.659-.06-.056c-1.459-1.432-2.521-3.2-3.148-4.853-.196-.517.115-1.072.646-1.224"/>
    </svg>;
}
