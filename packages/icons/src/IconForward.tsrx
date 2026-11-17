/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconForward(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="m22.725 11.31-8.073-8.499c-.619-.652-1.713-.211-1.713.69v4.002C5.978 7.503 2 12 2 17.996c0 .5.241 2.18.556 2.316.137.06.288-.014.438-.317 2.224-4.47 4.475-4.497 9.945-4.497v5c0 .902 1.094 1.343 1.713.69l8.073-8.498a1.003 1.003 0 0 0 0-1.38"/>
    </svg>;
}
