/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconEyeClosed(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M2.03 4.679a1.5 1.5 0 0 1 2.03.611C6.214 9.297 8.833 11.5 12 11.5s5.787-2.203 7.94-6.21a1.5 1.5 0 0 1 2.642 1.42c-.677 1.261-1.444 2.444-2.308 3.489L23.2 14.1a1.5 1.5 0 0 1-2.4 1.8l-2.681-3.575c-.671.525-1.387.97-2.15 1.32l1.436 3.828a1.5 1.5 0 1 1-2.81 1.054l-1.5-4-.028-.084a10 10 0 0 1-2.134 0l-.028.084-1.5 4a1.5 1.5 0 1 1-2.81-1.054l1.437-3.829a10.7 10.7 0 0 1-2.15-1.32L3.2 15.9a1.5 1.5 0 0 1-2.4-1.8l2.926-3.901c-.864-1.045-1.63-2.228-2.308-3.49a1.5 1.5 0 0 1 .611-2.03" clip-rule="evenodd"/>
    </svg>;
}
