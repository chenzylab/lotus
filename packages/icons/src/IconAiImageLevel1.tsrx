/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiImageLevel1(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M12 2a1 1 0 1 1 0 2H4v11.226l3.67-3.365.145-.12a2 2 0 0 1 2.51.076l3.2 2.743 2.155-2.154a2 2 0 0 1 2.614-.185L20 13.5V12a1 1 0 1 1 2 0v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2zM4 17.94V20h16v-4.001l-2.906-2.179-2.047 2.046 1.603 1.374a1 1 0 0 1-1.3 1.519l-6.328-5.423z"/><path fill="currentColor" fill-rule="evenodd" d="M17.723 2.917v.002a4 4 0 0 1-1.804 1.803l-.002.001a4 4 0 0 1-.508.21c-.545.181-.545.953 0 1.135a4 4 0 0 1 .508.209h.002a4 4 0 0 1 1.803 1.804l.001.002.035.071q.099.212.174.437c.182.545.954.545 1.136 0a4 4 0 0 1 .209-.508V8.08a4 4 0 0 1 1.804-1.803l.002-.001a4 4 0 0 1 .508-.21c.545-.181.545-.953 0-1.135a4 4 0 0 1-.509-.209h-.001a4 4 0 0 1-1.803-1.804l-.001-.002-.035-.071a4 4 0 0 1-.174-.437c-.182-.545-.954-.545-1.136 0a4 4 0 0 1-.209.508M18.5 4.39a5.4 5.4 0 0 1-1.11 1.11c.422.314.796.688 1.11 1.11a5.4 5.4 0 0 1 1.11-1.11 5.4 5.4 0 0 1-1.11-1.11" clip-rule="evenodd"/>
    </svg>;
}
