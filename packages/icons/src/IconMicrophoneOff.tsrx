/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconMicrophoneOff(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M7.5 5.5a4.5 4.5 0 0 1 9 0v.586l3.793-3.793a1 1 0 1 1 1.414 1.414l-18 18a1 1 0 0 1-1.414-1.414l3.611-3.612A7.97 7.97 0 0 1 4 11.5a1 1 0 1 1 2 0c0 1.424.496 2.732 1.325 3.761l1.069-1.069A4.48 4.48 0 0 1 7.5 11.5zM12 16l4.5-4.5A4.5 4.5 0 0 1 12 16"/><path fill="currentColor" d="m10.652 17.348-1.594 1.594A8 8 0 0 0 20 11.5a1 1 0 1 0-2 0 6 6 0 0 1-7.348 5.848M8 21a1 1 0 1 0 0 2h8a1 1 0 1 0 0-2z"/>
    </svg>;
}
