/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconFemale(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M10.5 9a4.5 4.5 0 1 1 9 0 4.5 4.5 0 0 1-9 0M15 1.5a7.5 7.5 0 0 0-6.245 11.655l-1.669 1.67-1.935-1.936A1.5 1.5 0 1 0 3.03 15.01l1.935 1.936-1.908 1.908a1.5 1.5 0 0 0 2.12 2.121l1.91-1.908 1.935 1.935a1.5 1.5 0 0 0 2.12-2.121l-1.934-1.935 1.675-1.676A7.5 7.5 0 1 0 15 1.5" clip-rule="evenodd"/>
    </svg>;
}
