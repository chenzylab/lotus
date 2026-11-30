import { track } from 'ripple';
import { Breadcrumb, type BreadcrumbRoute, type NormalizedRoute } from '@lotus/ripple';

function BreadcrumbItemVariant({ custom }: { custom: boolean }) @{
    const mode = custom ? 'custom' : 'default';
    const events = track<string[]>([]);
    const active = track(1);
    function record(message: string) {
        events.value = [...events.value, message];
    }
    function createRoutes(updated = false): BreadcrumbRoute[] {
        return ['首页', updated ? '组件新版' : '组件', '导航', '详情'].map((name, index) => ({
            name,
            href: index === 2 ? '' : `#breadcrumb-${mode}-${index}`,
            icon: index === 0 ? '⌂' : undefined,
            class: index === 0 ? (updated ? 'demo-breadcrumb-updated' : 'demo-breadcrumb-home') : undefined,
            style: index === 0 ? { paddingInline: updated ? 'var(--lotus-spacing-base)' : 'var(--lotus-spacing-tight)' } : undefined,
            separator: index === 0 ? (updated ? '→' : '>') : undefined,
            noLink: index === 0,
            onClick: (route, event) => {
                event.preventDefault();
                record(`${updated ? 'updated-' : ''}item:${route.name}:${route.origin === routes.value[index]}`);
            },
        }));
    }
    const routes = track<BreadcrumbRoute[]>(createRoutes());
    function renderRoute(route: NormalizedRoute) {
        return `自定义：${route.name}`;
    }

    <section data-breadcrumb-variant={mode}>
        <h4>{custom ? '自定义内容' : '默认内容'}</h4>
        <Breadcrumb
            routes={routes}
            activeIndex={active}
            autoCollapse={false}
            renderItem={custom ? renderRoute : undefined}
            aria-label={`${mode} 单项配置`}
            onClick={(route) => record(`group:${route.name}:${routes.value.includes(route.origin as BreadcrumbRoute)}`)}
        />
        <div>
            <button onClick={() => { routes.value = createRoutes(true); }}>更新 {mode} 配置</button>
            <button onClick={() => { active.value = active.value === 1 ? 3 : 1; }}>切换 {mode} 当前页</button>
            <button onClick={() => { events.value = []; }}>清空 {mode} 记录</button>
        </div>
        <output aria-label={`${mode} 事件记录`}>{events.value.join(' → ') || '暂无事件'}</output>
    </section>
}

export function BreadcrumbItemConfigDemo() @{
    const collapseActive = track(2);
    <div data-breadcrumb-item-config>
        <BreadcrumbItemVariant custom={false} />
        <BreadcrumbItemVariant custom={true} />
        <Breadcrumb routes={['首页', '一级', '二级', '三级', '四级', '详情']} activeIndex={collapseActive} maxItemCount={3} aria-label="单项配置折叠示例" />
    </div>
}
