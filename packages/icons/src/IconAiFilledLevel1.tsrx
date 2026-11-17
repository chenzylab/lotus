/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiFilledLevel1(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M9.676 5.449c.225-1.103 1.802-1.103 2.027 0a8.79 8.79 0 0 0 6.849 6.848c1.103.225 1.103 1.801 0 2.027a8.79 8.79 0 0 0-6.849 6.849c-.226 1.103-1.802 1.103-2.027 0a8.79 8.79 0 0 0-6.849-6.849c-1.103-.226-1.103-1.802 0-2.027a8.79 8.79 0 0 0 6.849-6.848m8.481-3.846c.165-.804 1.314-.804 1.479 0a3.54 3.54 0 0 0 2.76 2.761c.805.164.805 1.314 0 1.479a3.54 3.54 0 0 0-2.76 2.76c-.165.804-1.314.804-1.479 0a3.54 3.54 0 0 0-2.76-2.76c-.805-.165-.805-1.314 0-1.479a3.54 3.54 0 0 0 2.76-2.76"/>
    </svg>;
}
