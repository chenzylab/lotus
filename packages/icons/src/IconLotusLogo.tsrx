/**
 * lotus 自有原创图标资产（非 Semi 移植）。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconLotusLogo(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" d="M12 21c-5 0-8.5-3-8.5-7 0 0 2.5 1 5 0-2.5-1-4-4-4-6.5 2.5 0 5 1.5 6 3.5-.5-3 0-6 1.5-8 1.5 2 2 5 1.5 8 1-2 3.5-3.5 6-3.5 0 2.5-1.5 5.5-4 6.5 2.5 1 5 0 5 0 0 4-3.5 7-8.5 7"/>
    </svg>;
}
