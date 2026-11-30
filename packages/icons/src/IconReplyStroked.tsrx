/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconReplyStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="m3.878 12 5.683 5.983v-1.485a2.997 2.997 0 0 1 3.009-2.999c2.306.01 4.44.063 6.26.85q.666.29 1.243.688c-.352-1.13-.911-2.108-1.64-2.906-1.3-1.42-3.276-2.423-6-2.6-1.514-.099-2.872-1.335-2.872-3.028v-.486zm16.6 6.25c-1.809-2.528-3.934-2.734-7.917-2.75a1 1 0 0 0-1 .998v4c0 .902-1.094 1.343-1.714.69L1.775 12.69a1.003 1.003 0 0 1 0-1.38l8.072-8.499c.62-.652 1.714-.211 1.714.69v3.002c0 .552.45.996 1.002 1.032 6.217.404 9.797 4.593 9.933 10.133q.004.164.004.328c0 .104-.01.26-.03.443a9 9 0 0 1-.203 1.177c-.09.358-.2.644-.323.696-.137.06-.288-.014-.438-.317a14 14 0 0 0-.729-1.303 10 10 0 0 0-.298-.442" clip-rule="evenodd"/>
    </svg>;
}
