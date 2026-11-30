/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiEditLevel2(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="#1C1F23" d="M16.276 5.037a2.005 2.005 0 0 1 2.836 0l2.147 2.147a2.006 2.006 0 0 1 0 2.836L11.24 20.04c-.7.699-1.591 1.176-2.562 1.37l-2.97.595a1.204 1.204 0 0 1-1.416-1.416l.594-2.97a5 5 0 0 1 1.371-2.563zM7.674 16.474a3 3 0 0 0-.822 1.537l-.358 1.79 1.79-.357a3 3 0 0 0 1.538-.823l7.288-7.29-2.147-2.146zm8.707-8.708 2.148 2.147 1.311-1.311-2.146-2.147z"/><path fill="#A647FF" fill-rule="evenodd" d="m5.328 3.079-.002.002a4.57 4.57 0 0 1-2.065 2.066h-.003a4.5 4.5 0 0 1-.582.24c-.625.21-.625 1.093 0 1.302a5 5 0 0 1 .582.24h.002A4.57 4.57 0 0 1 5.568 9.58c.209.626 1.093.626 1.302 0a4.57 4.57 0 0 1 2.306-2.65l.002-.001a4.5 4.5 0 0 1 .583-.24c.625-.209.625-1.093 0-1.301a5 5 0 0 1-.583-.24l-.002-.001a4.57 4.57 0 0 1-2.306-2.65c-.209-.626-1.093-.626-1.302 0a5 5 0 0 1-.24.582m.89 1.688c-.36.483-.788.911-1.272 1.271.484.36.912.789 1.272 1.272.36-.483.788-.912 1.271-1.272a6.2 6.2 0 0 1-1.271-1.271" clip-rule="evenodd"/>
    </svg>;
}
