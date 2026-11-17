/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconVolume1Stroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M10.375 2.219a1.002 1.002 0 0 1 1.625.78v18a1 1 0 0 1-1.625.782L4.649 17H2a1 1 0 0 1-1-1V8a1 1 0 0 1 1-1h2.65zM5.931 8.535A2 2 0 0 1 4.648 9H3v6h1.648c.469 0 .923.165 1.283.465L10 18.862V5.137z" clip-rule="evenodd"/><path fill="currentColor" d="M14.168 8.445a1 1 0 0 1 1.387-.277c.03.021.086.06.116.083q.09.068.227.19c.181.16.417.396.652.71A4.7 4.7 0 0 1 17.5 12c0 1.265-.478 2.22-.95 2.85a4.9 4.9 0 0 1-.88.899l-.112.081a1 1 0 0 1-1.12-1.657c.022-.018.083-.063.132-.108.1-.089.24-.228.38-.415.278-.37.55-.916.55-1.65 0-.735-.272-1.28-.55-1.65a2.8 2.8 0 0 0-.506-.519 1 1 0 0 1-.276-1.386"/>
    </svg>;
}
