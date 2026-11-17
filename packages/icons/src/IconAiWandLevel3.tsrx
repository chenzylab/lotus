/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiWandLevel3(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="url(#a)" d="M16.567 2.932a3.183 3.183 0 0 1 4.5 4.502L7.435 21.068a3.184 3.184 0 0 1-4.502-4.501zm.74 11.515c.206-.618 1.08-.618 1.286 0a4.5 4.5 0 0 0 .237.576l.001.002a4.52 4.52 0 0 0 2.043 2.043h.002a5 5 0 0 0 .576.238c.619.206.619 1.081 0 1.287q-.255.085-.495.197l-.08.04-.003.001a4.52 4.52 0 0 0-2.043 2.043v.002a5 5 0 0 0-.238.576c-.206.618-1.08.618-1.286 0a5 5 0 0 0-.237-.576l-.001-.002a4.52 4.52 0 0 0-2.044-2.043h-.002q-.04-.021-.081-.04a5 5 0 0 0-.494-.198c-.619-.206-.619-1.08 0-1.287a4.5 4.5 0 0 0 .575-.237l.002-.001a4.52 4.52 0 0 0 2.044-2.043v-.002l.04-.081a5 5 0 0 0 .198-.495M4.334 17.969a1.2 1.2 0 0 0 1.698 1.696L16.61 9.087 14.913 7.39zm13.616-1.277c-.356.477-.78.902-1.257 1.258.477.355.9.779 1.257 1.256.355-.477.78-.9 1.257-1.256a6.2 6.2 0 0 1-1.257-1.258M5.568 2.43a.51.51 0 0 1 .966 0 3.4 3.4 0 0 0 .731 1.235 3.4 3.4 0 0 0 1.413.91.51.51 0 0 1 0 .965 3.4 3.4 0 0 0-1.235.732 3.4 3.4 0 0 0-.91 1.413.51.51 0 0 1-.965 0A3.4 3.4 0 0 0 3.794 5.69a3 3 0 0 0-.37-.149.51.51 0 0 1 0-.965A3.4 3.4 0 0 0 5.567 2.43m14.097 1.903a1.2 1.2 0 0 0-1.696 0l-1.654 1.654 1.697 1.697 1.653-1.653a1.2 1.2 0 0 0 0-1.698"/><defs><linearGradient id="a" x1="22" x2="-.37" y1="22" y2="18.854" gradientUnits="userSpaceOnUse"><stop stop-color="#E945FF"/><stop offset=".3" stop-color="#A647FF"/><stop offset=".6" stop-color="#6B61FF"/><stop offset="1" stop-color="#2E8CFF"/></linearGradient></defs>
    </svg>;
}
