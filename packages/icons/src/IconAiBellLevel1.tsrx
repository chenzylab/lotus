/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconAiBellLevel1(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M20 20a1 1 0 0 1 0 2H4a1 1 0 0 1 0-2zM12 3.5a1 1 0 0 1 0 2 5 5 0 0 0-5 5v6h10V14a1 1 0 0 1 2 0v3.5a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1v-7a7 7 0 0 1 7-7M1.052 6.183a1 1 0 0 1 1.166-.66l.098.029 1.5.5.095.037a1 1 0 0 1-.629 1.887l-.099-.028-1.5-.5-.094-.037a1 1 0 0 1-.537-1.228m1.74-3.39a1 1 0 0 1 1.339-.069l.076.069 1.5 1.5.068.076A1 1 0 0 1 4.37 5.775l-.076-.068-1.5-1.5-.069-.076a1 1 0 0 1 .069-1.338m3.391-1.741a1 1 0 0 1 1.228.537l.037.094.5 1.5.028.1a1 1 0 0 1-1.887.628l-.037-.095-.5-1.5-.029-.098a1 1 0 0 1 .66-1.166"/><path fill="currentColor" fill-rule="evenodd" d="m17.112 4.049-.001.002a4.56 4.56 0 0 1-2.06 2.06l-.002.001a4 4 0 0 1-.581.24c-.624.207-.624 1.089 0 1.297a5 5 0 0 1 .58.239l.003.001a4.56 4.56 0 0 1 2.06 2.06l.001.002a4.4 4.4 0 0 1 .24.581c.207.624 1.089.624 1.297 0a5 5 0 0 1 .239-.58l.001-.003a4.56 4.56 0 0 1 2.06-2.06l.002-.001a4 4 0 0 1 .581-.24c.624-.207.624-1.089 0-1.297a5 5 0 0 1-.58-.239l-.003-.001a4.56 4.56 0 0 1-2.3-2.643c-.208-.624-1.09-.624-1.298 0a5 5 0 0 1-.239.58M18 5.732c-.359.482-.786.909-1.268 1.268.482.359.909.786 1.268 1.268.359-.482.786-.909 1.268-1.268A6.2 6.2 0 0 1 18 5.732" clip-rule="evenodd"/>
    </svg>;
}
