/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconChevronDownStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M4.084 8.15a1.25 1.25 0 0 1 1.767-.066L12 13.794l6.15-5.71a1.25 1.25 0 0 1 1.7 1.832l-7 6.5a1.25 1.25 0 0 1-1.7 0l-7-6.5a1.25 1.25 0 0 1-.066-1.767" clip-rule="evenodd"/>
    </svg>;
}
