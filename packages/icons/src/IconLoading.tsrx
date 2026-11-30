/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconLoading(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <g clip-path="url(#a)"><path fill="currentColor" fill-rule="evenodd" d="M12 0a1.2 1.2 0 0 1 1.2 1.2v5.2a1.2 1.2 0 0 1-2.4 0V1.2A1.2 1.2 0 0 1 12 0m7.053 2.292a1.2 1.2 0 0 1 .266 1.676l-3.056 4.207a1.2 1.2 0 0 1-1.942-1.41l3.056-4.207a1.2 1.2 0 0 1 1.676-.266m-14.106 0a1.2 1.2 0 0 1 1.676.265l3.056 4.207a1.2 1.2 0 1 1-1.941 1.41L4.68 3.969a1.2 1.2 0 0 1 .266-1.676m-4.36 6a1.2 1.2 0 0 1 1.512-.77l4.946 1.606a1.2 1.2 0 0 1-.742 2.283L1.358 9.804a1.2 1.2 0 0 1-.77-1.512m22.826 0a1.2 1.2 0 0 1-.77 1.512l-4.946 1.607a1.2 1.2 0 0 1-.742-2.283l4.946-1.606a1.2 1.2 0 0 1 1.512.77M7.815 13.36a1.2 1.2 0 0 1-.77 1.512l-4.946 1.607a1.2 1.2 0 0 1-.741-2.283l4.945-1.607a1.2 1.2 0 0 1 1.512.77m8.37 0a1.2 1.2 0 0 1 1.512-.77l4.945 1.606a1.2 1.2 0 0 1-.741 2.283l-4.946-1.607a1.2 1.2 0 0 1-.77-1.512m-6.771 2.2a1.2 1.2 0 0 1 .265 1.676l-3.056 4.206a1.2 1.2 0 1 1-1.942-1.41l3.057-4.207a1.2 1.2 0 0 1 1.676-.265m5.173 0a1.2 1.2 0 0 1 1.676.265l3.056 4.207a1.2 1.2 0 0 1-1.942 1.41l-3.056-4.206a1.2 1.2 0 0 1 .266-1.677M12 16.4a1.2 1.2 0 0 1 1.2 1.2v5.2a1.2 1.2 0 0 1-2.4 0v-5.2a1.2 1.2 0 0 1 1.2-1.2" clip-rule="evenodd"/></g><defs><clipPath id="a"><path fill="currentColor" d="M0 0h24v24H0z"/></clipPath></defs>
    </svg>;
}
