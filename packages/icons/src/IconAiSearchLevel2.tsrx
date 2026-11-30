/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiSearchLevel2(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="#A647FF" fill-rule="evenodd" d="M14.723 1.917v.002a4 4 0 0 1-1.804 1.803l-.002.001a4 4 0 0 1-.508.21c-.545.181-.545.953 0 1.135a4 4 0 0 1 .508.209h.002a4 4 0 0 1 1.803 1.804l.001.002.034.071q.1.212.175.437c.182.545.954.545 1.136 0a4 4 0 0 1 .209-.508V7.08a4 4 0 0 1 1.804-1.803l.002-.001a4 4 0 0 1 .508-.21c.545-.181.545-.953 0-1.135a4 4 0 0 1-.509-.209h-.001a4 4 0 0 1-1.803-1.804l-.001-.002-.035-.071a4 4 0 0 1-.174-.437c-.182-.545-.954-.545-1.136 0a4 4 0 0 1-.209.508M15.5 3.39a5.4 5.4 0 0 1-1.11 1.11c.422.314.796.688 1.11 1.11a5.4 5.4 0 0 1 1.11-1.11 5.4 5.4 0 0 1-1.11-1.11" clip-rule="evenodd"/><path fill="#1C1F23" d="M10 2a1 1 0 0 1 0 2 6 6 0 1 0 6 6 1 1 0 1 1 2 0 8 8 0 0 1-1.681 4.904l5.388 5.389a1 1 0 1 1-1.414 1.414l-5.388-5.389A7.998 7.998 0 0 1 2.61 6.938 8 8 0 0 1 10 2"/>
    </svg>;
}
