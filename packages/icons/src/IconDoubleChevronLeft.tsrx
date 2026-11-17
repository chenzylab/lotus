/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconDoubleChevronLeft(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M12.619 4.397a1.39 1.39 0 0 1 0 1.914L7.144 12l5.474 5.689a1.39 1.39 0 0 1 0 1.915 1.27 1.27 0 0 1-1.843 0l-6.394-6.647a1.39 1.39 0 0 1 0-1.914l6.394-6.646a1.27 1.27 0 0 1 1.842 0" clip-rule="evenodd"/><path fill="currentColor" fill-rule="evenodd" d="M19.619 4.397a1.39 1.39 0 0 1 0 1.914L14.145 12l5.474 5.689a1.39 1.39 0 0 1 0 1.915 1.27 1.27 0 0 1-1.843 0l-6.394-6.647a1.39 1.39 0 0 1 0-1.914l6.394-6.646a1.27 1.27 0 0 1 1.843 0" clip-rule="evenodd"/>
    </svg>;
}
