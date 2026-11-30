/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconVolumeSilentStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M10.375 2.219A1.001 1.001 0 0 1 12 3v18a1 1 0 0 1-1.625.781l-5.726-4.78H2a1 1 0 0 1-1-1V8a1 1 0 0 1 1-1h2.65zM5.931 8.535A2 2 0 0 1 4.649 9H3v6h1.649a2 2 0 0 1 1.282.465L10 18.863V5.137z"/>
    </svg>;
}
