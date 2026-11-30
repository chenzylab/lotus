/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconFacebook(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M20.889 2H3.11A1.11 1.11 0 0 0 2 3.111V20.89A1.11 1.11 0 0 0 3.111 22h9.572v-7.733h-2.597v-3.028h2.597V9.017c0-2.584 1.578-3.991 3.89-3.991q1.166-.004 2.327.118v2.69h-1.594c-1.254 0-1.498.597-1.498 1.472v1.927h2.996l-.388 3.028h-2.61V22h5.083A1.11 1.11 0 0 0 22 20.889V3.11A1.11 1.11 0 0 0 20.889 2"/>
    </svg>;
}
