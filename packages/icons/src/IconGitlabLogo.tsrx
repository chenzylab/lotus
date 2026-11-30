/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconGitlabLogo(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M5.505 1.75a.75.75 0 0 1 .707.513L8.54 9.25h6.919l2.328-6.987a.75.75 0 0 1 1.42-.01l4 11.5a.75.75 0 0 1-.272.857l-10.5 7.5a.75.75 0 0 1-.872 0l-10.5-7.5a.75.75 0 0 1-.272-.856l4-11.5a.75.75 0 0 1 .713-.504m9.44 9h-5.89L12 19.217zm-5.11 6.809L7.467 10.75H4.442zM3.946 9.25H6.96L5.485 4.826zm-.795 2.286 4.965 6.268-5.723-4.088zm12.734 6.268 5.722-4.088-.758-2.18zm4.169-8.554H17.04l1.474-4.424zm-.496 1.5-5.393 6.809 2.368-6.809z" clip-rule="evenodd"/>
    </svg>;
}
