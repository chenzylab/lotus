/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconVolume2Stroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M10.375 2.219A1.001 1.001 0 0 1 12 3v18a1 1 0 0 1-1.625.781l-5.726-4.78H2a1 1 0 0 1-1-1V8a1 1 0 0 1 1-1h2.65zM5.931 8.535A2 2 0 0 1 4.649 9H3v6h1.649a2 2 0 0 1 1.282.465L10 18.863V5.137zM20 12c0-2.028-.864-3.556-1.759-4.6a8.6 8.6 0 0 0-1.23-1.173 7 7 0 0 0-.515-.364 1 1 0 1 1 1.008-1.727l.07.043.153.098c.127.085.304.21.512.371.416.324.967.807 1.52 1.452C20.864 7.39 22 9.36 22 12s-1.136 4.61-2.241 5.9a10.6 10.6 0 0 1-1.52 1.452 9 9 0 0 1-.666.47l-.067.041a1.001 1.001 0 1 1-1.01-1.728l.121-.076s.227-.156.394-.286c.334-.26.783-.651 1.23-1.173C19.136 15.556 20 14.028 20 12m-5.556 2.168.126-.103c.1-.089.24-.228.38-.415.278-.37.55-.915.55-1.65s-.272-1.28-.55-1.65a3 3 0 0 0-.38-.415 3 3 0 0 0-.13-.106 1 1 0 0 1 1.114-1.661l.117.083q.091.068.227.19c.181.16.417.396.652.71A4.7 4.7 0 0 1 17.5 12a4.7 4.7 0 0 1-.95 2.85 4.8 4.8 0 0 1-.88.899l-.113.082a1 1 0 1 1-1.112-1.663"/>
    </svg>;
}
