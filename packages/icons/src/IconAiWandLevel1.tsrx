/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiWandLevel1(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="m17.112 15.049-.001.002a4.56 4.56 0 0 1-2.643 2.3c-.624.208-.624 1.09 0 1.298a5 5 0 0 1 .583.24 4.56 4.56 0 0 1 2.06 2.06l.001.002a4.4 4.4 0 0 1 .24.581c.207.624 1.089.624 1.297 0a5 5 0 0 1 .239-.58l.001-.003a4.56 4.56 0 0 1 2.06-2.06l.002-.001a4.4 4.4 0 0 1 .581-.24c.624-.207.624-1.089 0-1.297a5 5 0 0 1-.58-.239l-.003-.001a4.56 4.56 0 0 1-2.3-2.643c-.208-.624-1.09-.624-1.298 0a5 5 0 0 1-.239.58M18 16.732c-.359.482-.786.909-1.268 1.268.482.359.909.786 1.268 1.268.359-.482.786-.909 1.268-1.268A6.2 6.2 0 0 1 18 16.732M4.834 3.53a3.4 3.4 0 0 0 .68-1.18.513.513 0 0 1 .973 0 3.42 3.42 0 0 0 2.162 2.163.513.513 0 0 1 0 .974 3.42 3.42 0 0 0-2.162 2.162.513.513 0 0 1-.974 0 3.42 3.42 0 0 0-2.162-2.162.513.513 0 0 1 0-.974 3.4 3.4 0 0 0 1.483-.982" clip-rule="evenodd"/><path fill="currentColor" d="M16.567 2.932a3.183 3.183 0 1 1 4.5 4.501L7.434 21.067a3.183 3.183 0 1 1-4.501-4.501zM4.335 17.968a1.2 1.2 0 0 0 1.696 1.697L16.608 9.086 14.912 7.39zm15.33-13.633a1.2 1.2 0 0 0-1.696 0l-1.655 1.653 1.697 1.696 1.654-1.653a1.2 1.2 0 0 0 0-1.696"/>
    </svg>;
}
