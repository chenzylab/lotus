/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconCloudUploadStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M20 11v.3c1.7.6 3 2.2 3 4.2 0 2.5-2 4.5-4.5 4.5H17s-1 0-1-1 1-1 1-1h1.5c1.4 0 2.5-1.1 2.5-2.5 0-1-.6-1.8-1.4-2.2-.3-.2-.7-.3-1.1-.3h-.622a.203.203 0 0 1-.193-.264C17.853 12.2 18 11.6 18 11c0-2.8-2.2-5-5-5-1.8 0-3.3.9-4.2 2.3-.26.52-.52 1.041-.65 1.627-.03.133-.176.21-.306.167C7.561 10 7.31 10 7 10c-.3 0-.6 0-.9.1-1.8.4-3.1 2-3.1 3.9 0 2.2 1.8 4 4 4 0 0 1 0 1 1s-1 1-1 1c-3.3 0-6-2.7-6-6 0-3.2 2.5-5.8 5.7-6 1.1-2.3 3.5-4 6.3-4 3.9 0 7 3.1 7 7m-4.293 3.707a1 1 0 0 1-1.414 0L13 13.414V19a1 1 0 1 1-2 0v-5.586l-1.293 1.293a1 1 0 0 1-1.414-1.414l3-3a1 1 0 0 1 1.414 0l3 3a1 1 0 0 1 0 1.414" clip-rule="evenodd"/>
    </svg>;
}
