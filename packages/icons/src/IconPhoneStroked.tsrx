/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconPhoneStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M5.906 1.588a2.11 2.11 0 0 1 2.884.772l2.778 4.811c.582 1.01.237 2.301-.773 2.884l-1.545.892-.008.006-.003.003-.002.007a37 37 0 0 0 3.926 3.815q.005 0 .01-.002l.002-.003.006-.008 1.075-1.862a2.11 2.11 0 0 1 2.884-.774l4.81 2.779a2.11 2.11 0 0 1 .774 2.884L20.5 21.64a2.11 2.11 0 0 1-2.214 1.02l-.025-.004-.024-.006a23.67 23.67 0 0 1-11.256-6.307 23.7 23.7 0 0 1-5.793-9.427l-.004-.01-.003-.01a5 5 0 0 1-.154-.727c-.031-.232-.06-.57.002-.881q.006-.02.013-.05A2.1 2.1 0 0 1 2.058 3.81zm1 1.73L3.058 5.543a.11.11 0 0 0-.055.08l-.012.069.002.024q.002.075.017.19c.02.153.054.305.084.404a21.7 21.7 0 0 0 5.302 8.62 21.67 21.67 0 0 0 10.266 5.765.11.11 0 0 0 .108-.054l2.221-3.848a.11.11 0 0 0-.04-.153l-4.811-2.777a.11.11 0 0 0-.152.04l-1.076 1.863c-.613 1.063-2.052 1.366-3.028.55a39 39 0 0 1-4.145-4.028c-.86-.97-.571-2.448.511-3.073l1.545-.891a.11.11 0 0 0 .04-.152L7.058 3.36a.11.11 0 0 0-.152-.041"/>
    </svg>;
}
