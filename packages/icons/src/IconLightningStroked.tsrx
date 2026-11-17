/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconLightningStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M10.097 10.579a.1.1 0 0 1 .098.117l-1.088 6.369 7.017-7.118h-3.078a.1.1 0 0 1-.089-.145L16.445 3H9.718L6.22 10.579zM8.304 1.29A.5.5 0 0 1 8.758 1H18.9a.5.5 0 0 1 .445.728l-3.188 6.22h3.554a.5.5 0 0 1 .356.85L7.18 21.868a.5.5 0 0 1-.849-.436l1.513-8.853H3.877a.5.5 0 0 1-.454-.71z" clip-rule="evenodd"/>
    </svg>;
}
