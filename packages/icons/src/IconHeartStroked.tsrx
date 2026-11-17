/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconHeartStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M12 4.156c-.99-1.267-2.382-1.933-3.823-2.072-1.863-.18-3.813.514-5.128 1.864C1.649 5.385.969 7.14 1 9.026c.032 1.864.756 3.788 2.035 5.625 2.019 2.9 6.22 6.381 7.737 7.598.72.578 1.735.578 2.454 0 1.517-1.217 5.718-4.698 7.737-7.598 1.279-1.837 2.003-3.761 2.035-5.625.032-1.887-.648-3.641-2.048-5.078-1.315-1.35-3.265-2.044-5.128-1.864-1.441.139-2.832.805-3.823 2.072m-4.016-.082c-1.27-.122-2.619.363-3.503 1.27-1.032 1.059-1.503 2.3-1.48 3.647.023 1.369.56 2.914 1.677 4.518 1.817 2.61 5.75 5.899 7.322 7.16 1.572-1.261 5.505-4.55 7.322-7.16C20.438 11.904 20.976 10.36 21 8.99c.023-1.346-.448-2.588-1.48-3.647-.884-.907-2.233-1.392-3.503-1.27-1.227.119-2.377.799-2.993 2.271-.379.905-1.667.905-2.046 0-.616-1.472-1.766-2.152-2.993-2.27" clip-rule="evenodd"/>
    </svg>;
}
