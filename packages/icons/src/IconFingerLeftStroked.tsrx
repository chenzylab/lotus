/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconFingerLeftStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M6.707 3.707a1 1 0 0 0-1.414-1.414l-3 3a1 1 0 0 0 0 1.414l3 3a1 1 0 0 0 1.414-1.414L5.414 7h3.431l.004 5.65a1.97 1.97 0 0 0-.96-.615c-.52-.146-1.048-.212-1.535-.087-.55.141-.937.499-1.147.957-.185.402-.214.837-.206 1.183.008.36.06.735.114 1.07.15.934.636 2.853 3.99 6.517a1 1 0 0 0 .737.325h11a1 1 0 0 0 1-1v-7.466c0-.966-.336-1.703-.836-2.215a2.8 2.8 0 0 0-1.481-.796c-.339-.06-2.242-.354-5.679-.876V7H21a1 1 0 1 0 0-2h-7.204a2.5 2.5 0 0 0-2.452-2h-.003a2.5 2.5 0 0 0-2.447 2h-3.48zm4.137 1.794a.5.5 0 1 1 1.002.001v5.005a1 1 0 0 0 .85.989c3.999.606 6.144.936 6.475.995.09.017.264.082.404.225.118.12.267.35.267.818V20h-9.556c-2.887-3.233-3.127-4.722-3.196-5.158a6 6 0 0 1-.09-.8q0-.091.003-.153c.076.008.185.027.332.068a.5.5 0 0 1 .074.103c.088.148.156.328.263.608l.05.132c.113.297.286.743.583 1.106.343.42.85.735 1.537.735v-.04c.334-.059.703-.253.816-.381.052-.082.116-.217.134-.267a.957.957 0 0 0 .047-.238 1 1 0 0 0 .004-.096l.002-.129.002-.48.002-1.902q0-2.536-.005-7.607M7.325 13.95q0-.001.007.005z" clip-rule="evenodd"/>
    </svg>;
}
