/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconInteractiveStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
    return <svg
        viewBox="0 0 25 24"
        fill="none"
        width="1em"
        height="1em"
        class={resolveIconProp(props.class)}
        style={resolveIconProp(props.style)}
        aria-hidden={true}
        xmlns="http://www.w3.org/2000/svg"
    >
        <path fill="currentColor" fill-rule="evenodd" d="M12.5 22c5.523 0 10-4.477 10-10s-4.477-10-10-10-10 4.477-10 10 4.477 10 10 10m8.182-10a8.182 8.182 0 1 1-16.364 0 8.182 8.182 0 0 1 16.364 0m-1.818 0a6.364 6.364 0 1 1-12.728 0 6.364 6.364 0 0 1 12.728 0M12.5 16.546a4.546 4.546 0 1 0 0-9.092 4.546 4.546 0 0 0 0 9.092M15.227 12a2.727 2.727 0 1 1-5.454 0 2.727 2.727 0 0 1 5.454 0" clip-rule="evenodd"/>
    </svg>;
}
