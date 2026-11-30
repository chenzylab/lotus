/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconEyeClosedSolidStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M20.092 2.293a1 1 0 0 1 1.414 1.414L3.12 22.092a1 1 0 1 1-1.414-1.414l3.363-3.366C2.521 15.503 1 13.04 1 11.587c0-2.5 4.5-8 11-8 2.035 0 3.873.54 5.439 1.358zM12 5.586c-2.671 0-4.971 1.13-6.624 2.57-.825.719-1.452 1.483-1.86 2.159C3.08 11.038 3 11.48 3 11.585c0 .106.08.55.517 1.272.407.676 1.034 1.44 1.859 2.159.349.303.727.593 1.13.861l2.13-2.129a4 4 0 0 1 5.526-5.526l1.781-1.782A9.6 9.6 0 0 0 12 5.586m0 4a2 2 0 0 0-1.882 2.68l2.562-2.562a2 2 0 0 0-.68-.118" clip-rule="evenodd"/><path fill="currentColor" d="M20.267 6.945C22.002 8.565 23 10.41 23 11.585c0 2.501-4.5 8-11 8-1.34 0-2.595-.237-3.743-.63l1.615-1.615a9.5 9.5 0 0 0 2.128.246c2.671 0 4.971-1.131 6.624-2.57.825-.719 1.452-1.483 1.86-2.159.436-.723.516-1.166.516-1.271s-.08-.548-.517-1.271c-.369-.612-.92-1.296-1.632-1.954z"/><path fill="currentColor" d="M15.983 11.229q.016.176.017.357a4 4 0 0 1-4.357 3.983z"/>
    </svg>;
}
