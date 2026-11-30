/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconCrownStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M11.09 2.003a1 1 0 0 1 1.82 0l2.437 5.362a3 3 0 0 0 4.54 1.153l.144-.116 1.854-1.589c.61-.523 1.523.079 1.284.846l-3.73 12.937a2 2 0 0 1-1.747 1.398L17.53 22H6.47l-.163-.006a2 2 0 0 1-1.746-1.398L.831 7.66c-.24-.767.674-1.369 1.284-.846l1.854 1.589a3 3 0 0 0 4.601-.87l.082-.167zm-.618 6.19c-1.19 2.617-4.257 3.616-6.7 2.446L6.47 20h11.06l2.698-9.36c-2.443 1.169-5.511.17-6.7-2.446L12 4.833z"/>
    </svg>;
}
