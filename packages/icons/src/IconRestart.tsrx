/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconRestart(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M4.5 2A1.5 1.5 0 0 0 3 3.5v17a1.5 1.5 0 0 0 3 0v-17A1.5 1.5 0 0 0 4.5 2M8 11.214 19.383 2.27A1 1 0 0 1 21 3.057v17.886a1 1 0 0 1-1.618.786L8.001 12.786a1 1 0 0 1 0-1.572"/>
    </svg>;
}
