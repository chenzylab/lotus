/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconYoutube(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M22.553 6.516c-.253-.98-.995-1.753-1.937-2.017C18.894 4.008 12.008 4 12.008 4s-6.886-.008-8.608.461c-.924.262-1.687 1.052-1.942 2.03C1.004 8.28 1 11.99 1 11.99s-.004 3.727.446 5.497c.253.978.995 1.751 1.938 2.015 1.74.491 8.607.499 8.607.499s6.887.008 8.608-.46c.941-.263 1.686-1.035 1.942-2.013.456-1.787.459-5.495.459-5.495s.022-3.728-.448-5.516M9.805 15.425l.005-6.852 5.724 3.432z"/>
    </svg>;
}
