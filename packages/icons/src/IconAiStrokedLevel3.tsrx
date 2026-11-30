/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiStrokedLevel3(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="url(#a)" d="M9.676 5.449c.226-1.103 1.802-1.103 2.027 0a8.79 8.79 0 0 0 6.85 6.849c1.102.225 1.102 1.802 0 2.027a8.79 8.79 0 0 0-6.85 6.849c-.225 1.103-1.801 1.103-2.027 0a8.79 8.79 0 0 0-6.848-6.849c-1.104-.225-1.104-1.802 0-2.027a8.79 8.79 0 0 0 6.848-6.849m1.014 2.962a10.73 10.73 0 0 1-4.9 4.9 10.73 10.73 0 0 1 4.9 4.9 10.73 10.73 0 0 1 4.901-4.9 10.73 10.73 0 0 1-4.901-4.9m7.468-6.808c.164-.804 1.314-.804 1.478 0a3.54 3.54 0 0 0 2.76 2.761c.805.165.805 1.314 0 1.479a3.54 3.54 0 0 0-2.76 2.76c-.164.805-1.314.805-1.478 0a3.54 3.54 0 0 0-2.761-2.76c-.805-.165-.805-1.314 0-1.479a3.54 3.54 0 0 0 2.76-2.76"/><defs><linearGradient id="a" x1="23" x2="-.489" y1="22.001" y2="18.698" gradientUnits="userSpaceOnUse"><stop stop-color="#E945FF"/><stop offset=".3" stop-color="#A647FF"/><stop offset=".6" stop-color="#6B61FF"/><stop offset="1" stop-color="#2E8CFF"/></linearGradient></defs>
    </svg>;
}
