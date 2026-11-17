/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconUserCircleStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M23.028 12.028c0 6.075-4.924 11-11 11s-11-4.925-11-11 4.925-11 11-11 11 4.925 11 11m-4.305 6.016a9 9 0 1 0-13.432-.048 7.02 7.02 0 0 1 3.582-4.26 4.5 4.5 0 1 1 6.255 0 7.02 7.02 0 0 1 3.595 4.308m-1.743 1.501a5 5 0 0 0-9.956-.035 8.96 8.96 0 0 0 5.004 1.518c1.83 0 3.531-.545 4.952-1.483M12 13a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5" clip-rule="evenodd"/>
    </svg>;
}
