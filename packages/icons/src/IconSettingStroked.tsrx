/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconSettingStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M10.587 1.381a1.5 1.5 0 0 0-1.5 1.5v1.63l-2.11 1.218-1.392-.803a1.5 1.5 0 0 0-2.049.549L2.112 7.94a1.5 1.5 0 0 0 .55 2.049l1.395.806v2.426l-1.415.817a1.5 1.5 0 0 0-.55 2.049l1.425 2.466a1.5 1.5 0 0 0 2.049.55l1.426-.824 2.095 1.21v1.629a1.5 1.5 0 0 0 1.5 1.5h2.848a1.5 1.5 0 0 0 1.5-1.5v-1.643l2.078-1.2 1.443.833a1.5 1.5 0 0 0 2.049-.55l1.424-2.465a1.5 1.5 0 0 0-.55-2.05l-1.438-.83v-2.41l1.42-.82a1.5 1.5 0 0 0 .548-2.049L20.485 5.47a1.5 1.5 0 0 0-2.049-.549l-1.408.813-2.093-1.209V2.881a1.5 1.5 0 0 0-1.5-1.5zm.5 3.419V3.38h1.848v1.432a1.5 1.5 0 0 0 .75 1.299l2.593 1.497a1.5 1.5 0 0 0 1.5 0l1.225-.707.924 1.6-1.236.714a1.5 1.5 0 0 0-.75 1.299v2.988a1.5 1.5 0 0 0 .75 1.299l1.256.725-.924 1.6-1.26-.728a1.5 1.5 0 0 0-1.5 0l-2.578 1.489a1.5 1.5 0 0 0-.75 1.299v1.432h-1.848V19.2a1.5 1.5 0 0 0-.75-1.3l-2.595-1.498a1.5 1.5 0 0 0-1.5 0l-1.243.718-.924-1.6 1.232-.711a1.5 1.5 0 0 0 .75-1.3v-3.003a1.5 1.5 0 0 0-.75-1.299l-1.213-.7.924-1.6 1.209.698a1.5 1.5 0 0 0 1.5 0l2.61-1.507a1.5 1.5 0 0 0 .75-1.3M12 15.5a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7m1.5-3.5a1.5 1.5 0 1 1-3 0 1.5 1.5 0 0 1 3 0" clip-rule="evenodd"/>
    </svg>;
}
