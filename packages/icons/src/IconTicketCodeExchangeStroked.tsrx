/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconTicketCodeExchangeStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M.875 5a1 1 0 0 1 1-1h20a1 1 0 0 1 1 1v4.8a1 1 0 0 1-.71.957c-.738.223-1.108.764-1.108 1.243s.37 1.02 1.108 1.243a1 1 0 0 1 .69.757h-3.056a3.07 3.07 0 0 1-.742-2c0-1.277.775-2.306 1.818-2.864V6h-18v3.136c1.043.558 1.818 1.588 1.818 2.864 0 1.277-.775 2.306-1.818 2.864V18h11v2h-12a1 1 0 0 1-1-1v-4.8a1 1 0 0 1 .71-.957c.738-.223 1.108-.764 1.108-1.243 0-.475-.364-1.012-1.09-1.238A1 1 0 0 1 .875 9.8zm6 5a1 1 0 0 1 2 0v4a1 1 0 1 1-2 0zm14.03 5.47a.75.75 0 1 0-1.06 1.06l.22.22h-4.19a.75.75 0 0 0 0 1.5h6a.75.75 0 0 0 .53-1.28zm-4.06 7.06a.75.75 0 1 0 1.06-1.06l-.22-.22h4.19a.75.75 0 0 0 0-1.5h-6a.75.75 0 0 0-.53 1.28zM11.875 9a1 1 0 0 0-1 1v4a1 1 0 1 0 2 0v-4a1 1 0 0 0-1-1m3 1a1 1 0 1 1 2 0v4a1 1 0 1 1-2 0z" clip-rule="evenodd"/>
    </svg>;
}
