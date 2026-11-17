/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiImageLevel3(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="url(#a)" d="M12 2a1 1 0 1 1 0 2H4v11.226l3.67-3.365.145-.12a2 2 0 0 1 2.51.076l3.2 2.743 2.155-2.154a2 2 0 0 1 2.614-.185L20 13.5V12a1 1 0 1 1 2 0v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2zM4 17.94V20h16v-4.001l-2.906-2.179-2.047 2.046 1.603 1.374a1 1 0 0 1-1.3 1.519l-6.328-5.423zM17.933 2.41c.181-.546.953-.546 1.134 0a4 4 0 0 0 .175.436l.035.071.001.002a4 4 0 0 0 1.803 1.803h.002q.036.019.071.036.212.1.437.175c.545.182.545.952 0 1.134q-.225.075-.437.175l-.071.035-.002.001a4 4 0 0 0-1.803 1.803v.002q-.019.036-.036.071a4 4 0 0 0-.175.437c-.181.545-.953.545-1.134 0a4 4 0 0 0-.175-.437l-.035-.071-.001-.002a4 4 0 0 0-1.803-1.803h-.002q-.036-.019-.071-.036a4 4 0 0 0-.437-.175c-.545-.182-.545-.952 0-1.134q.225-.075.437-.175l.071-.035.002-.001a4 4 0 0 0 1.803-1.803v-.002q.019-.036.036-.071a4 4 0 0 0 .175-.437m.567 1.98a5.4 5.4 0 0 1-1.11 1.11 5.4 5.4 0 0 1 1.11 1.11 5.4 5.4 0 0 1 1.11-1.11 5.4 5.4 0 0 1-1.11-1.11"/><defs><linearGradient id="a" x1="22" x2="-.37" y1="22" y2="18.854" gradientUnits="userSpaceOnUse"><stop stop-color="#E945FF"/><stop offset=".3" stop-color="#A647FF"/><stop offset=".6" stop-color="#6B61FF"/><stop offset="1" stop-color="#2E8CFF"/></linearGradient></defs>
    </svg>;
}
