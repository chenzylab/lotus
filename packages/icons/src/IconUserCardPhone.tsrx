/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconUserCardPhone(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M9.784 12.973a41 41 0 0 1-1.7-1.806 1.1 1.1 0 0 1 .287-1.684l1.685-.973c.58-.334.779-1.076.444-1.655L7.47 1.606a1.21 1.21 0 0 0-1.656-.443L1.615 3.587a1.21 1.21 0 0 0-.596.882c-.062.312.038.888.14 1.224a24.74 24.74 0 0 0 6.054 9.85 24.73 24.73 0 0 0 11.76 6.593l.002-.002a1.21 1.21 0 0 0 1.27-.586l2.425-4.199a1.21 1.21 0 0 0-.444-1.655l-5.248-3.03a1.21 1.21 0 0 0-1.656.443L14.15 15.14a1.1 1.1 0 0 1-1.66.308 41 41 0 0 1-2.705-2.474" clip-rule="evenodd"/>
    </svg>;
}
