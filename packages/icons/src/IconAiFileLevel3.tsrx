/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiFileLevel3(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="url(#a)" d="M19 1a2 2 0 0 1 2 2v10a1 1 0 1 1-2 0V3H5v18h7a1 1 0 1 1 0 2H5a2 2 0 0 1-2-2V3a2 2 0 0 1 2-2zm-1.067 15.41c.181-.546.953-.546 1.134 0q.075.224.175.436l.035.071.001.002a4 4 0 0 0 1.803 1.803h.002q.036.019.071.036.212.1.437.175c.545.181.545.953 0 1.134q-.225.075-.437.175l-.071.035-.002.001a4 4 0 0 0-1.803 1.803v.002q-.019.036-.036.071a4 4 0 0 0-.175.437c-.181.545-.953.545-1.134 0a4 4 0 0 0-.175-.437l-.035-.071-.001-.002a4 4 0 0 0-1.803-1.803h-.002q-.036-.019-.071-.036a4 4 0 0 0-.437-.175c-.545-.181-.545-.953 0-1.134q.225-.075.437-.175l.071-.035.002-.001a4 4 0 0 0 1.803-1.803v-.002q.019-.036.036-.071.1-.212.175-.437m.567 1.98a5.4 5.4 0 0 1-1.11 1.11 5.4 5.4 0 0 1 1.11 1.11 5.4 5.4 0 0 1 1.11-1.11 5.4 5.4 0 0 1-1.11-1.11m-4.405-8.098c.13-.39.68-.39.81 0a2.85 2.85 0 0 0 .567.983l.049.055q.07.078.149.15l.055.048a2.85 2.85 0 0 0 .983.567c.39.13.39.68 0 .81a2.85 2.85 0 0 0-.983.567l-.055.049a3 3 0 0 0-.15.149l-.048.055a2.85 2.85 0 0 0-.567.983c-.13.39-.68.39-.81 0a2.85 2.85 0 0 0-.567-.983l-.049-.055a3 3 0 0 0-.149-.15l-.055-.048a2.85 2.85 0 0 0-.983-.567.427.427 0 0 1 0-.81 2.85 2.85 0 0 0 .983-.567l.055-.049q.078-.07.15-.149l.048-.055a2.85 2.85 0 0 0 .567-.983M9.5 11.5a1 1 0 1 1 0 2H8a1 1 0 1 1 0-2zM16 6a1 1 0 1 1 0 2H8a1 1 0 0 1 0-2z"/><defs><linearGradient id="a" x1="22" x2=".643" y1="23" y2="20.406" gradientUnits="userSpaceOnUse"><stop stop-color="#E945FF"/><stop offset=".3" stop-color="#A647FF"/><stop offset=".6" stop-color="#6B61FF"/><stop offset="1" stop-color="#2E8CFF"/></linearGradient></defs>
    </svg>;
}
