/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconToutiaoLogo(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M24 4 0 5.253v14.21l24-1.253zm-3.052 2.59.126-.007v1.514c-.424.4-1.06.979-2.169 1.609.769.159 1.657.301 2.683.421v1.388c-1.985-.221-3.498-.529-4.667-.868-1.185.473-2.687.94-4.601 1.35V10.61c1.004-.22 1.875-.45 2.63-.681A10.8 10.8 0 0 1 13.2 8.91l-.622-.448 1.4-2.16 1.396.578zm-9.28 7.17-3.664.191c-.584.942-1.495 1.83-2.922 3.088l-2.325.122.25-.217.043-.037.037-.032c1.413-1.226 2.387-2.071 3.048-2.826l-3.735.196v-1.301l4.631-.242c.517-1.181.558-2.831.595-5.74l1.477-.077c-.037 2.773-.09 4.434-.492 5.735l3.059-.16zM3.257 7.514v1.451l3.283.298V7.812zm3.28 4.204v-1.452L3.255 9.97v1.452zm11.16 1.725 3.891-.203v-1.3l-3.89.201v-.739l-1.51.079v.739l-3.868.202v1.301l3.868-.202v2.934l1.51-.078zm-7.814 3.343 1.782-.093-1.43-2.21-1.783.093zm11.715-.611-1.782.093-1.43-2.21 1.781-.093zm-9.272.483 1.78-.093 1.434-2.36-1.783.092zm6.866-8.678-4.487.236c.514.308 1.219.657 2.26.989 1.04-.442 1.736-.865 2.227-1.225" clip-rule="evenodd"/>
    </svg>;
}
