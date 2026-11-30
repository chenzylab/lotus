/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconTopbuzzLogo(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M21.494 6.098a.285.285 0 0 0-.215-.338L3.997 2.006a.28.28 0 0 0-.33.22l-1.16 5.576a.285.285 0 0 0 .214.338l5.367 1.165c.15.033.246.185.214.339L6.05 20.47a.285.285 0 0 0 .215.338l5.457 1.186a.28.28 0 0 0 .331-.22l2.253-10.827a.28.28 0 0 1 .33-.22l5.367 1.166a.28.28 0 0 0 .33-.22z"/>
    </svg>;
}
