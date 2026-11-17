/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconHorn(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M18.193 16.882c.455-.052.644-.81.644-.81s.525-1.647-.034-7.118-1.568-6.943-1.568-6.943-.362-.696-.81-.645c-.593.068-1.117.464-1.756 1.28l-.003.003c-.642.82-2.45 3.126-6.23 3.557-.456.039-.912.095-1.367.151q-.341.043-.682.082A2.93 2.93 0 0 0 3.863 8.7a1.952 1.952 0 1 0 .44 3.865 2.93 2.93 0 0 0 2.968 1.633q.34-.039.681-.084c.456-.058.912-.117 1.368-.15 3.594-.409 6.015 1.286 6.835 2.01.82.726 1.216 1.003 2.038.909M22.885 8.488a2.93 2.93 0 0 1-1.644 2.973c-.486.233-.983-.166-1.044-.702 0 0-.035-.982-.155-1.956-.12-.973-.288-1.923-.288-1.923s.334-1.036.86-.918a2.93 2.93 0 0 1 2.27 2.526M12.031 19.573c-.187-.61-1.078-3.155-1.42-3.471-.32-.299-.711-.248-1.102-.198l-.05.007-.446.059c-.478.063-.905.12-1.521.167-.582.044-1.113.03-1.635-.089 1.043 1.924 2.42 3.933 3.262 5.11a1.645 1.645 0 0 0 1.952.562c.85-.338 1.3-1.043.96-2.147"/>
    </svg>;
}
