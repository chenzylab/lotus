/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiBellLevel3(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="url(#a)" d="M20 20a1 1 0 0 1 0 2H4a1 1 0 0 1 0-2zM12 3.5a1 1 0 0 1 0 2 5 5 0 0 0-5 5v6h10V14a1 1 0 1 1 2 0v3.5a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1v-7a7 7 0 0 1 7-7m5.35-.032c.208-.624 1.09-.624 1.298 0q.086.255.2.499l.04.082v.002a4.56 4.56 0 0 0 2.061 2.06h.002l.082.04q.242.114.499.2c.624.207.623 1.09 0 1.297a5 5 0 0 0-.499.2l-.082.04h-.002a4.56 4.56 0 0 0-2.06 2.061l-.002.002-.039.082a5 5 0 0 0-.2.499c-.208.623-1.09.624-1.298 0a5 5 0 0 0-.199-.499l-.04-.082v-.002a4.56 4.56 0 0 0-2.06-2.06l-.002-.002-.082-.039a5 5 0 0 0-.5-.2c-.623-.208-.623-1.09 0-1.298q.258-.085.5-.199l.082-.04h.002a4.56 4.56 0 0 0 2.06-2.06v-.002l.04-.082q.114-.242.2-.5M18 5.73A6.2 6.2 0 0 1 16.73 7c.482.359.91.786 1.269 1.267A6.2 6.2 0 0 1 19.267 7 6.2 6.2 0 0 1 18 5.73m-16.948.452a1 1 0 0 1 1.166-.66l.098.029 1.5.5.095.037a1 1 0 0 1-.629 1.887l-.099-.028-1.5-.5-.094-.037a1 1 0 0 1-.537-1.228m1.74-3.39a1 1 0 0 1 1.339-.069l.076.069 1.5 1.5.068.076A1 1 0 0 1 4.37 5.775l-.076-.068-1.5-1.5-.069-.076a1 1 0 0 1 .069-1.338m3.391-1.741a1 1 0 0 1 1.228.537l.037.094.5 1.5.028.099a1.001 1.001 0 0 1-1.887.629l-.037-.095-.5-1.5-.029-.098a1 1 0 0 1 .66-1.166"/><defs><linearGradient id="a" x1="22" x2="-1.489" y1="22" y2="18.697" gradientUnits="userSpaceOnUse"><stop stop-color="#E945FF"/><stop offset=".3" stop-color="#A647FF"/><stop offset=".6" stop-color="#6B61FF"/><stop offset="1" stop-color="#2E8CFF"/></linearGradient></defs>
    </svg>;
}
