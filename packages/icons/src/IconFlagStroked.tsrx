/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconFlagStroked(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M8 1c2.5 0 3.19.31 4.148.685.26.101.532.208.852.315 1.5.5 3 1 5 1 .89 0 1.779-.197 2.492-.417.71-.219 1.508.292 1.508 1.035v10.764a.92.92 0 0 1-.564.866l-.304.117c-.77.286-1.95.635-3.132.635-2 0-3.5-.5-5-1a18 18 0 0 1-.84-.309C11.181 14.313 10.372 14 8 14c-1.268 0-3.268.294-4 .5V21a1 1 0 0 1-.844.986l-.039.006a1 1 0 0 1-.235 0l-.04-.006a1 1 0 0 1-.103-.022A1 1 0 0 1 2 21V3.58c0-.359.19-.689.51-.853C3.57 2.179 6.08 1 8 1m0 2c-.61 0-1.457.201-2.384.538-.6.218-1.163.468-1.616.684v8.366l.458-.128C5.36 12.206 6.542 12 8 12c1.27 0 2.208.083 3 .243.804.163 1.39.393 1.882.583.26.1.489.19.75.276 1.5.5 2.725.898 4.368.898.676 0 1.4-.17 2-.361V4.775A9.7 9.7 0 0 1 18 5c-2.357 0-4.132-.602-5.633-1.103-.375-.125-.692-.25-.949-.35-.504-.198-.758-.302-1.168-.386-.318-.065-.763-.124-1.462-.148z"/>
    </svg>;
}
