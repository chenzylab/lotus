/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconChevronRight(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M7.44 19.796a1.5 1.5 0 0 1 0-2.122l5.656-5.656L7.44 6.36a1.5 1.5 0 1 1 2.122-2.122l6.717 6.718a1.5 1.5 0 0 1 0 2.121l-6.717 6.718a1.5 1.5 0 0 1-2.122 0" clip-rule="evenodd"/>
    </svg>;
}
