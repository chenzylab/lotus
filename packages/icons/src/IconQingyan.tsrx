/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconQingyan(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M21.429 4.143a1.571 1.571 0 1 0 0-3.143 1.571 1.571 0 0 0 0 3.143M11.214 23c5.641 0 10.214-4.573 10.214-10.214 0-5.642-4.573-10.215-10.214-10.215C5.574 2.571 1 7.144 1 12.786 1 18.426 5.573 23 11.214 23" clip-rule="evenodd"/>
    </svg>;
}
