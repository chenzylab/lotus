/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconExcel(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
    return <svg
        viewBox="0 0 20 20"
        fill="none"
        width="1em"
        height="1em"
        class={resolveIconProp(props.class)}
        style={resolveIconProp(props.style)}
        aria-hidden={true}
        xmlns="http://www.w3.org/2000/svg"
    >
        <path fill="currentColor" d="M12.599.67a1 1 0 0 1 .608.289l4.166 4.167a1 1 0 0 1 .293.707v11.666c0 1.013-.82 1.834-1.833 1.834H4.166a1.834 1.834 0 0 1-1.833-1.834v-15c0-1.012.82-1.833 1.833-1.833H12.5zM7.917 6.5a1 1 0 0 0-1 1v6.667a1 1 0 0 0 1 1h4.167a1 1 0 0 0 0-2H8.917v-1.333h3.167a1 1 0 0 0 0-2H8.917V8.5h3.167a1 1 0 0 0 0-2z"/>
    </svg>;
}
