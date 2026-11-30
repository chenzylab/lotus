/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconFolderOpenStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M6.895 2a3 3 0 0 1 1.664.504l1.992 1.328a1 1 0 0 0 .554.168h5.754a3 3 0 0 1 3 3v.831l.745-.009a2 2 0 0 1 1.932 2.604l-3.16 9.982a2 2 0 0 1-1.907 1.397H2a1 1 0 0 1-1-1v-14l.001-.02V5A3 3 0 0 1 4 2zm6.112 7.918-.826.01-3.52.045-1.452.018-1.066 2.952-2.47 6.862h13.796l3.16-9.983zM4 4a1 1 0 0 0-.999 1v10.756l1.259-3.488 1.064-2.955a2 2 0 0 1 1.857-1.322l4.975-.062 5.703-.074V7a1 1 0 0 0-1-1h-5.754a3 3 0 0 1-1.664-.504L7.45 4.168A1 1 0 0 0 6.895 4z"/>
    </svg>;
}
