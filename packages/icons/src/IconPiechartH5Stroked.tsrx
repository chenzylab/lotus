/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconPiechartH5Stroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M11 3.055A9.001 9.001 0 0 0 12 21v2C5.925 23 1 18.075 1 12S5.925 1 12 1s11 4.925 11 11c0 1.04-.144 2.046-.414 3h-2.098q.34-.957.457-2h-6.53l2 2h-2.83L11 12.414zm2 0V11h7.945A9.004 9.004 0 0 0 13 3.055M13 22v-6h1.5v2.25H16V16h1.5v6H16v-2.25h-1.5V22zm5.75-4.5v2.25h2.5v.75h-2.5V22h4v-3.75h-2.5v-.75h2.5V16h-4z" clip-rule="evenodd"/>
    </svg>;
}
