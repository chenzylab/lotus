/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconJianying(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
    return <svg
        viewBox="0 0 22 22"
        fill="none"
        width="1em"
        height="1em"
        class={resolveIconProp(props.class)}
        style={resolveIconProp(props.style)}
        aria-hidden="true"
        xmlns="http://www.w3.org/2000/svg"
    >
        <path fill="currentColor" fill-rule="evenodd" d="M0 5.573A2.834 2.834 0 0 1 2.844 2.75h12.223a2.84 2.84 0 0 1 2.844 2.716l3.91-1.916c.082-.04.179.019.179.11v1.77a.2.2 0 0 1-.114.182L11.115 10.89l-.042.02 10.813 5.3c.07.035.114.105.114.182v1.768c0 .09-.097.15-.179.11l-3.914-1.915a2.84 2.84 0 0 1-2.838 2.715H2.847A2.837 2.837 0 0 1 0 16.244v-1.69c0-.215.096-.386.294-.469l6.486-3.174L.3 7.74a.53.53 0 0 1-.3-.464zM8.926 9.86l.04-.018 7.058-3.453v-.555c0-.665-.547-1.207-1.218-1.207H3.11c-.669 0-1.216.543-1.216 1.207v.58zm.002 2.102L1.895 15.41v.576c0 .668.547 1.21 1.216 1.21h11.695c.673 0 1.219-.542 1.219-1.21v-.552z" clip-rule="evenodd"/>
    </svg>;
}
