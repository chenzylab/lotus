/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconTestScoreStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M5 1a2 2 0 0 0-2 2v18a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V3a2 2 0 0 0-2-2zm0 2h14v18H5zm3 14a1 1 0 1 0 0 2h8a1 1 0 1 0 0-2zm-1-3a1 1 0 0 1 1-1h8a1 1 0 1 1 0 2H8a1 1 0 0 1-1-1m3.25-9.5a.75.75 0 0 1 .671.415l2.5 5a.75.75 0 1 1-1.342.67l-.417-.835H8.839l-.418.835a.75.75 0 1 1-1.342-.67l2.5-5a.75.75 0 0 1 .671-.415m0 2.427.662 1.323H9.589z" clip-rule="evenodd"/>
    </svg>;
}
