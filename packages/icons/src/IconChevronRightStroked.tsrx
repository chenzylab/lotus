/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconChevronRightStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M7.9 20.166a1.25 1.25 0 0 1-.066-1.767l5.71-6.149-5.71-6.15a1.25 1.25 0 0 1 1.832-1.7l6.5 7a1.25 1.25 0 0 1 0 1.7l-6.5 7a1.25 1.25 0 0 1-1.767.066" clip-rule="evenodd"/>
    </svg>;
}
