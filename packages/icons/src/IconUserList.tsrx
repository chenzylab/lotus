/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconUserList(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M11.348 15q.817 0 1.599.127a.484.484 0 0 1 .401.482V21.5a.5.5 0 0 1-.5.5H2.488a.475.475 0 0 1-.455-.643A10 10 0 0 1 11.348 15m4.5 5a.5.5 0 0 1 .5.5v1a.5.5 0 0 1-.5.5h-1a.5.5 0 0 1-.5-.5v-1a.5.5 0 0 1 .5-.5zm5.652 0a.5.5 0 0 1 .5.5v1a.5.5 0 0 1-.5.5h-3.652a.5.5 0 0 1-.5-.5v-1a.5.5 0 0 1 .5-.5zm-5.652-3a.5.5 0 0 1 .5.5v1a.5.5 0 0 1-.5.5h-1a.5.5 0 0 1-.5-.5v-1a.5.5 0 0 1 .5-.5zm5.652 0a.5.5 0 0 1 .5.5v1a.5.5 0 0 1-.5.5h-3.652a.5.5 0 0 1-.5-.5v-1a.5.5 0 0 1 .5-.5zM12.348 2c3.3 0 6 2.7 6 6s-2.7 6-6 6-6-2.7-6-6 2.7-6 6-6"/>
    </svg>;
}
