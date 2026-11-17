/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconMicrophoneOffStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M16 21a1 1 0 0 1 0 2H8a1 1 0 1 1 0-2z"/><path fill="currentColor" fill-rule="evenodd" d="M12 1c2.42 0 4.392 1.91 4.494 4.304l3.598-3.597a1 1 0 0 1 1.414 1.414L3.121 21.506a1 1 0 1 1-1.414-1.414l3.852-3.853A7.96 7.96 0 0 1 4 11.5a1 1 0 1 1 2 0c0 1.222.367 2.356.994 3.304l1.09-1.09a4.5 4.5 0 0 1-.578-1.983L7.5 11.5v-6A4.5 4.5 0 0 1 12 1m0 2a2.5 2.5 0 0 0-2.5 2.5v6q0 .365.099.7L14.5 7.298V5.5A2.5 2.5 0 0 0 12 3" clip-rule="evenodd"/><path fill="currentColor" d="M19 10.5a1 1 0 0 1 1 1 8 8 0 0 1-11.873 6.999l1.491-1.491A6 6 0 0 0 18 11.5a1 1 0 0 1 1-1"/><path fill="currentColor" d="m16.5 11.5-.006.231a4.5 4.5 0 0 1-5.702 4.103l1.946-1.945a2.5 2.5 0 0 0 1.65-1.652l2.112-2.11z"/>
    </svg>;
}
