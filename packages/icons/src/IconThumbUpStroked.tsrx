/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconThumbUpStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="m11.422 2.093-.834-.388L6.42 9H3.2A1.2 1.2 0 0 0 2 10.2v10.6A1.2 1.2 0 0 0 3.2 22h14.467c.648 0 1.193-.124 1.61-.393.37-.24.656-.617.713-1.064.334-1.351.825-3.395 1.236-5.237.21-.938.4-1.83.538-2.554.13-.682.236-1.32.236-1.683 0-.765-.29-1.377-.76-1.786a2.18 2.18 0 0 0-1.407-.533h-6.492c.05-.351.115-.744.186-1.16l.03-.169c.13-.759.276-1.608.276-2.171 0-.968-.581-1.723-1.049-2.182a5.4 5.4 0 0 0-1.362-.975M6 20v-9H4v9zm2 0h9.667c.193 0 .323-.018.406-.036.33-1.34.804-3.315 1.201-5.094.207-.93.392-1.798.525-2.493.14-.737.201-1.174.201-1.308a.6.6 0 0 0-.036-.223.14.14 0 0 0-.037-.055.2.2 0 0 0-.057-.032q-.031-.009-.037-.009H11.25v-1c0-.706.165-1.678.306-2.498l.003-.018c.153-.893.274-1.599.274-1.984 0-.157-.112-.423-.45-.756l-.055-.052L8 10.266z" clip-rule="evenodd"/>
    </svg>;
}
