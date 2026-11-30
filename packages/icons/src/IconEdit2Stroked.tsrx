/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconEdit2Stroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M21.142 4.414 19.728 3a2 2 0 0 0-2.829 0l-1.414 1.414-.707.707-6.467 6.468a1 1 0 0 0-.278.534l-.604 3.432a1 1 0 0 0 1.158 1.158l3.433-.604a1 1 0 0 0 .533-.278l6.468-6.467.707-.707 1.414-1.414a2 2 0 0 0 0-2.829m-2.121 2.122.707-.708-1.414-1.414-.707.707zM17.607 7.95l-1.415-1.414-6.244 6.244-.302 1.716 1.716-.302zM2 5a1 1 0 0 1 1-1h7a1 1 0 1 1 0 2H4v14h14v-6a1 1 0 1 1 2 0v7a1 1 0 0 1-1 1H3a1 1 0 0 1-1-1z" clip-rule="evenodd"/>
    </svg>;
}
