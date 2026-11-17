/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiSearchLevel1(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M10 2a1 1 0 1 1 0 2 6.001 6.001 0 0 0-1.17 11.885A6.002 6.002 0 0 0 16 10a1 1 0 0 1 2 0 8 8 0 0 1-1.682 4.904l5.389 5.389a1 1 0 1 1-1.414 1.414l-5.389-5.389a8 8 0 0 1-6.465 1.529 8 8 0 0 1-6.286-6.287A8 8 0 0 1 10 2m4.933-.59c.181-.546.953-.546 1.134 0q.075.224.175.436l.035.071.001.002a4 4 0 0 0 1.803 1.803h.002q.036.019.071.036.212.1.437.175c.545.181.545.953 0 1.134q-.225.075-.437.175l-.071.035h-.002a4 4 0 0 0-1.803 1.804v.001l-.036.072a4 4 0 0 0-.175.437c-.182.545-.953.545-1.134 0a4 4 0 0 0-.21-.509 4 4 0 0 0-1.804-1.805h-.001l-.072-.035a4 4 0 0 0-.437-.175c-.545-.182-.545-.952 0-1.134a4 4 0 0 0 .437-.175l.072-.035v-.001a4 4 0 0 0 1.805-1.803v-.002l.035-.071q.1-.212.175-.437m.567 1.98a5.4 5.4 0 0 1-1.11 1.11 5.4 5.4 0 0 1 1.11 1.11 5.4 5.4 0 0 1 1.11-1.11 5.4 5.4 0 0 1-1.11-1.11"/>
    </svg>;
}
