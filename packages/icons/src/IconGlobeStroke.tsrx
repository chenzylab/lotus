/**
 * 图标资源移植自 Semi Design（MIT License），viewBox/path 数据保留，
 * 组件名与文件按 @lotus/icons 命名规范重写。详见 .claude/skills/semi-porting/SKILL.md。
 */
import { resolveIconProp, type IconMaybeTracked } from './_resolve.js';

export function IconGlobeStroke(props: { class?: IconMaybeTracked<string>; style?: IconMaybeTracked<Record<string, any>> }) {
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
        <path fill="currentColor" fill-rule="evenodd" d="M9.532 20.136a10 10 0 0 1-.233-.375c-.548-.927-1.07-2.158-1.41-3.761H4.5a8.52 8.52 0 0 0 5.033 4.136m-5.9-6.636H7.55q-.05-.714-.05-1.5t.05-1.5H3.632a8.6 8.6 0 0 0 0 3M4.498 8H7.89c.34-1.603.862-2.834 1.41-3.76q.117-.199.233-.376A8.52 8.52 0 0 0 4.498 8m9.97-4.136q.116.178.233.375c.548.927 1.07 2.158 1.41 3.761h3.39a8.52 8.52 0 0 0-5.033-4.136m5.9 6.636H16.45a22 22 0 0 1 0 3h3.918a8.6 8.6 0 0 0 0-3m-.866 5.5H16.11c-.34 1.603-.862 2.834-1.41 3.76a10 10 0 0 1-.233.376A8.52 8.52 0 0 0 19.502 16M23 12c0 6.075-4.925 11-11 11S1 18.075 1 12 5.925 1 12 1s11 4.925 11 11M12.549 5.51A6.4 6.4 0 0 0 12 4.719c-.17.207-.357.469-.549.793-.349.59-.717 1.402-.995 2.489h3.088c-.278-1.087-.646-1.899-.995-2.49M10 12q.001.799.056 1.5h3.888q.055-.701.056-1.5-.001-.799-.056-1.5h-3.888q-.055.701-.056 1.5m.456 4c.278 1.087.646 1.899.995 2.49.192.323.38.585.549.792.17-.207.357-.469.549-.793.349-.59.717-1.402.995-2.489z" clip-rule="evenodd"/>
    </svg>;
}
