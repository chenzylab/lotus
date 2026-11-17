/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconWifi(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M12 6C8.732 6 5.693 7.62 3.498 9.61a1.5 1.5 0 0 1-2.016-2.22C4.034 5.073 7.76 3 12 3c4.24 0 7.966 2.074 10.518 4.39a1.5 1.5 0 0 1-2.016 2.22C18.307 7.62 15.268 6 12 6m2.5 12.5a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0m-7.516-4.129C8.668 12.907 10.3 12.5 12 12.5s3.332.407 5.016 1.871a1.5 1.5 0 1 0 1.968-2.264C16.668 10.093 14.3 9.5 12 9.5s-4.668.593-6.984 2.607a1.5 1.5 0 0 0 1.968 2.264" clip-rule="evenodd"/>
    </svg>;
}
