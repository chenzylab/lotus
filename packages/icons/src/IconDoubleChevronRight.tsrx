/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconDoubleChevronRight(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M4.382 4.397a1.27 1.27 0 0 1 1.842 0l6.394 6.646a1.39 1.39 0 0 1 0 1.914l-6.394 6.647a1.27 1.27 0 0 1-1.842 0 1.39 1.39 0 0 1 0-1.915L9.855 12 4.382 6.311a1.39 1.39 0 0 1 0-1.914" clip-rule="evenodd"/><path fill="currentColor" fill-rule="evenodd" d="M11.382 4.397a1.27 1.27 0 0 1 1.842 0l6.395 6.646a1.39 1.39 0 0 1 0 1.914l-6.395 6.647a1.27 1.27 0 0 1-1.842 0 1.39 1.39 0 0 1 0-1.915L16.855 12l-5.473-5.689a1.39 1.39 0 0 1 0-1.914" clip-rule="evenodd"/>
    </svg>;
}
