/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiEditLevel3(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="url(#a)" d="M16.276 5.037a2.006 2.006 0 0 1 2.836 0l2.148 2.148a2.006 2.006 0 0 1 0 2.836L11.24 20.04c-.7.7-1.591 1.177-2.561 1.371l-2.971.594a1.204 1.204 0 0 1-1.416-1.416l.594-2.97a5 5 0 0 1 1.37-2.562zM7.675 16.475a3 3 0 0 0-.822 1.537l-.359 1.79 1.791-.358a3 3 0 0 0 1.537-.822l7.29-7.29-2.148-2.147zM5.567 2.496c.209-.625 1.093-.625 1.301 0q.086.259.2.501l.04.082.001.002a4.57 4.57 0 0 0 2.067 2.065l.002.001q.04.022.082.04.242.114.5.2c.625.21.625 1.093 0 1.301a5 5 0 0 0-.5.2l-.082.04-.002.002a4.57 4.57 0 0 0-2.067 2.066v.002q-.022.041-.04.082a5 5 0 0 0-.2.5c-.21.625-1.093.625-1.302 0a5 5 0 0 0-.2-.5l-.04-.082v-.002A4.57 4.57 0 0 0 3.26 6.93l-.002-.001-.082-.04a5 5 0 0 0-.501-.2c-.625-.21-.625-1.093 0-1.301q.257-.087.5-.2l.083-.04.002-.002a4.57 4.57 0 0 0 2.065-2.065l.001-.002.04-.082q.114-.244.2-.501m10.815 5.27 2.147 2.148 1.313-1.312-2.148-2.147zm-10.164-3c-.36.484-.789.912-1.272 1.272.483.36.912.789 1.272 1.272.36-.484.788-.912 1.271-1.272a6.2 6.2 0 0 1-1.271-1.271"/><defs><linearGradient id="a" x1="21.847" x2="-.136" y1="22.029" y2="18.993" gradientUnits="userSpaceOnUse"><stop stop-color="#E945FF"/><stop offset=".3" stop-color="#A647FF"/><stop offset=".6" stop-color="#6B61FF"/><stop offset="1" stop-color="#2E8CFF"/></linearGradient></defs>
    </svg>;
}
