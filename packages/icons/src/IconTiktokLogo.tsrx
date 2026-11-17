/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconTiktokLogo(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M16.073 1h-3.804v15.129h-.002a3.173 3.173 0 0 1-3.168 3.06 3.173 3.173 0 0 1-3.17-3.176 3.173 3.173 0 0 1 4.207-3.002V9.103A7 7 0 0 0 9.1 9.026c-3.852 0-6.974 3.128-6.974 6.987S5.247 23 9.099 23c3.851 0 6.974-3.128 6.974-6.987V8.476a9.05 9.05 0 0 0 5.302 1.705v-3.81a5.307 5.307 0 0 1-5.302-5.313z" clip-rule="evenodd"/>
    </svg>;
}
