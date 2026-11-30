/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconWrenchStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M13.92 8.46a5.46 5.46 0 0 0-6.614-5.337l2.132 2.132c.75.75.75 1.968 0 2.719L7.974 9.437c-.751.751-1.968.751-2.72 0l-2.13-2.131a5.46 5.46 0 0 0 7.31 6.247l.606-.236 7.435 7.435c.33.33.866.33 1.196 0l1.081-1.081a.846.846 0 0 0 0-1.196l-7.435-7.435.236-.607c.236-.61.367-1.276.367-1.973m2 0c0 .715-.101 1.408-.29 2.064l6.536 6.537a2.846 2.846 0 0 1 .001 4.024l-1.082 1.082a2.846 2.846 0 0 1-4.024 0l-6.537-6.537A7.46 7.46 0 0 1 1.53 5.692l.087-.182c.48-.857 1.627-.911 2.257-.281l2.74 2.74L7.97 6.614l-2.74-2.74c-.672-.672-.566-1.932.462-2.344l.326-.12a7.46 7.46 0 0 1 9.903 7.05"/>
    </svg>;
}
