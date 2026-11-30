/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconSetting(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M8 5.072a2.57 2.57 0 0 1-2.591-.011l-.245-.144c-.606-.357-1.387-.261-1.821.292a11 11 0 0 0-1.551 2.692c-.262.653.045 1.376.657 1.722l.245.138a2.572 2.572 0 0 1 0 4.478l-.246.14c-.612.346-.92 1.07-.656 1.723a11.1 11.1 0 0 0 1.552 2.688c.434.554 1.215.65 1.821.293l.243-.143a2.572 2.572 0 0 1 3.878 2.238l-.002.282c-.006.703.467 1.33 1.163 1.43 1.022.147 2.068.15 3.107.003.696-.1 1.17-.728 1.163-1.431l-.003-.284a2.572 2.572 0 0 1 3.877-2.239l.245.144c.607.357 1.387.261 1.821-.292a11 11 0 0 0 1.551-2.692c.262-.652-.045-1.376-.657-1.722l-.245-.138a2.572 2.572 0 0 1 0-4.478l.246-.14c.612-.346.92-1.07.656-1.723a11 11 0 0 0-1.552-2.688c-.434-.554-1.215-.65-1.82-.293l-.244.143a2.572 2.572 0 0 1-3.878-2.238l.002-.282c.006-.703-.467-1.33-1.163-1.43a11 11 0 0 0-3.107-.003c-.696.1-1.17.728-1.163 1.431l.003.284A2.57 2.57 0 0 1 8 5.072m6 10.392a4 4 0 1 0-4-6.928 4 4 0 0 0 4 6.928" clip-rule="evenodd"/>
    </svg>;
}
