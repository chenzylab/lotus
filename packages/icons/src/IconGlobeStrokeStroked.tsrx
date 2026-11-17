/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconGlobeStrokeStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M12 1c6.075 0 11 4.925 11 11s-4.925 11-11 11S1 18.075 1 12 5.925 1 12 1M9.506 17c.538 2.412 1.454 4 2.494 4s1.956-1.588 2.494-4zm-4.99 0a9.03 9.03 0 0 0 3.989 3.296 11 11 0 0 1-.524-1.3A17 17 0 0 1 7.461 17zm12.022 0a17 17 0 0 1-.52 1.996c-.149.447-.323.886-.524 1.3A9.03 9.03 0 0 0 19.484 17zm.392-7a28.7 28.7 0 0 1-.09 5h3.646a9 9 0 0 0 .288-5zm-7.855 0a26.6 26.6 0 0 0 .096 5h5.658a26.534 26.534 0 0 0 .096-5zm-5.85 0a9.03 9.03 0 0 0 .289 5h3.645a28.644 28.644 0 0 1-.089-5zm12.27-6.297c.2.414.375.854.524 1.3.294.884.527 1.897.693 2.997h3.35a9.03 9.03 0 0 0-4.568-4.297M12 3c-1.178 0-2.197 2.037-2.687 5h5.374c-.49-2.963-1.51-5-2.687-5m-3.495.703A9.03 9.03 0 0 0 3.937 8h3.351c.166-1.1.4-2.113.693-2.996.15-.447.323-.887.524-1.3"/>
    </svg>;
}
