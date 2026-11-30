/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconTicketCodeStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M2 4a1 1 0 0 0-1 1v4.8a1 1 0 0 0 .728.962c.726.226 1.09.763 1.09 1.238 0 .479-.37 1.02-1.107 1.243a1 1 0 0 0-.711.958V19a1 1 0 0 0 1 1h20a1 1 0 0 0 1-1v-4.8a1 1 0 0 0-.71-.957c-.738-.223-1.108-.764-1.108-1.243s.37-1.02 1.108-1.243a1 1 0 0 0 .71-.958V5a1 1 0 0 0-1-1zm1 5.136V6h18v3.136c-1.043.558-1.818 1.588-1.818 2.864 0 1.277.775 2.306 1.818 2.864V18H3v-3.136c1.043-.558 1.818-1.588 1.818-2.864 0-1.277-.775-2.306-1.818-2.864M8 9a1 1 0 0 0-1 1v4a1 1 0 1 0 2 0v-4a1 1 0 0 0-1-1m3 1a1 1 0 1 1 2 0v4a1 1 0 1 1-2 0zm5-1a1 1 0 0 0-1 1v4a1 1 0 1 0 2 0v-4a1 1 0 0 0-1-1" clip-rule="evenodd"/>
    </svg>;
}
