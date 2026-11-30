/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiSearchLevel3(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="url(#a)" d="M10 2a1 1 0 1 1 0 2 6.001 6.001 0 0 0-1.17 11.885A6.002 6.002 0 0 0 16 10a1 1 0 0 1 2 0 8 8 0 0 1-1.681 4.904l5.388 5.389a1 1 0 1 1-1.414 1.414l-5.389-5.389a8 8 0 0 1-6.464 1.529 8 8 0 0 1-6.287-6.287A8 8 0 0 1 10 2m4.933-.59c.182-.546.953-.546 1.134 0q.076.224.175.436l.035.071.002.002a4 4 0 0 0 1.802 1.803h.002l.071.036q.212.1.437.175c.546.181.546.953 0 1.134q-.225.076-.437.175l-.07.035h-.003a4 4 0 0 0-1.802 1.804l-.002.001a4 4 0 0 0-.21.509c-.181.545-.952.545-1.134 0a4 4 0 0 0-.175-.437l-.035-.072v-.001a4 4 0 0 0-1.804-1.804 4 4 0 0 0-.51-.21c-.545-.182-.545-.952 0-1.134a4 4 0 0 0 .51-.21v-.001a4 4 0 0 0 1.804-1.803v-.002l.035-.071a4 4 0 0 0 .175-.437m.567 1.98a5.4 5.4 0 0 1-1.11 1.11 5.4 5.4 0 0 1 1.11 1.11 5.4 5.4 0 0 1 1.11-1.11 5.4 5.4 0 0 1-1.11-1.11"/><defs><linearGradient id="a" x1="22" x2="-.411" y1="22" y2="18.998" gradientUnits="userSpaceOnUse"><stop stop-color="#E945FF"/><stop offset=".3" stop-color="#A647FF"/><stop offset=".6" stop-color="#6B61FF"/><stop offset="1" stop-color="#2E8CFF"/></linearGradient></defs>
    </svg>;
}
