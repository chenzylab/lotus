/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconSafeStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M11.44 1.085a2 2 0 0 1 1.146 0l8.708 2.634a.98.98 0 0 1 .702.931c.026 2.647-.033 11.79-2.006 14.362-1.97 2.566-6.363 3.677-7.63 3.95q-.347.075-.695-.001c-1.244-.278-5.514-1.39-7.63-3.95C1.907 16.438 1.96 7.269 2.02 4.639a.98.98 0 0 1 .7-.915zM4.008 5.422c-.019 1.472-.007 3.875.191 6.257.119 1.422.3 2.786.563 3.918.279 1.199.593 1.87.815 2.14.759.918 2.012 1.681 3.383 2.264 1.273.541 2.47.853 3.06.988a19 19 0 0 0 3.116-.985c1.392-.586 2.6-1.339 3.268-2.21.214-.278.514-.968.785-2.177.255-1.14.437-2.51.562-3.933.21-2.384.246-4.788.246-6.268L12.012 3zM15.03 8.12a1.38 1.38 0 0 1 2.05-.094 1.41 1.41 0 0 1 .063 1.913l-5.423 6.25a.99.99 0 0 1-1.455.048L7.03 12.976a1.43 1.43 0 0 1 0-2.012 1.4 1.4 0 0 1 1.994 0l1.996 2.011z"/>
    </svg>;
}
