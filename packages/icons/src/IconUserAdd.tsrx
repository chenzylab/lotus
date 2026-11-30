/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconUserAdd(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <g fill="currentColor" fill-rule="evenodd" clip-path="url(#a)" clip-rule="evenodd"><path d="M19.08 19.837C17.703 17.6 14.756 15.5 10.46 15.5c-4.297 0-7.244 2.101-8.621 4.337C1.195 20.882 2.109 22 3.335 22h14.248c1.227 0 2.14-1.118 1.497-2.163M14.05 10.42c.522-.213 1.02-.862 1.246-1.71.295-1.1.237-2.084-.567-2.39C14.65 2.484 13.137 1 9.96 1S5.27 2.484 5.192 6.32c-.806.305-.865 1.289-.57 2.39.228.849.726 1.498 1.249 1.711.84 2.152 2.37 3.592 4.09 3.592s3.248-1.44 4.089-3.593M20 1a1 1 0 0 0-1 1v2h-2a1 1 0 0 0 0 2h2v2a1 1 0 0 0 2 0V6h2a1 1 0 1 0 0-2h-2V2a1 1 0 0 0-1-1"/></g><defs><clipPath id="a"><path fill="currentColor" d="M0 0h24v24H0z"/></clipPath></defs>
    </svg>;
}
