/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconEyeOpenedStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M12 8a4 4 0 1 1 0 8 4 4 0 0 1 0-8m0 2a2 2 0 1 0 0 4 2 2 0 0 0 0-4" clip-rule="evenodd"/><path fill="currentColor" fill-rule="evenodd" d="M12 4c6.5 0 11 5.5 11 8s-4.5 8-11 8-11-5.5-11-8 4.5-8 11-8m0 2C9.329 6 7.029 7.13 5.376 8.57c-.825.719-1.452 1.483-1.86 2.159C3.08 11.452 3 11.895 3 12s.08.548.517 1.271c.407.676 1.034 1.44 1.859 2.159C7.029 16.87 9.329 18 12 18s4.971-1.13 6.624-2.57c.825-.719 1.452-1.483 1.86-2.158.436-.724.516-1.167.516-1.272s-.08-.548-.517-1.271c-.407-.676-1.034-1.44-1.859-2.159C16.971 7.13 14.671 6 12 6" clip-rule="evenodd"/>
    </svg>;
}
