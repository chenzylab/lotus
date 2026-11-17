import { track, effect, untrack } from 'ripple';
import { TypographyTitle } from '../../basic/typography/title.tsrx';

export type EmptyLayout = 'vertical' | 'horizontal';

export interface EmptyProps {
    image?: any;
    /** 深色模式下替换 image 展示的图片，仅在 `document.documentElement`
     * 的 `data-theme` 属性变化为 `"dark"` 时切换（对齐 Semi 用
     * MutationObserver 监听 body `theme-mode` 属性的机制，lotus 的等价
     * 主题标记写在 html 根元素而不是 body，见 ConfigProvider 说明）。 */
    darkModeImage?: any;
    title?: any;
    description?: any;
    layout?: EmptyLayout;
    imageStyle?: Record<string, any>;
    children?: any;
    style?: Record<string, any>;
    class?: string;
    'aria-label'?: string;
}

export function Empty({
    image,
    darkModeImage,
    title,
    description,
    layout = 'vertical',
    imageStyle,
    children,
    style,
    class: className,
    'aria-label': ariaLabel,
}: EmptyProps) @{
    const classes = ['lotus-empty', `lotus-empty-${layout}`, className ?? ''].filter(Boolean).join(' ');
    const isTitleString = typeof title === 'string';
    const headingLevel = image !== undefined ? 4 : 6;
    const hasChildren = children !== undefined && children !== null;

    // 注意：这里必须传入已经算好的值（而非 `() => ...` 函数形式）——
    // `track(fn)` 单参数函数重载创建的是只读 Derived，下方 MutationObserver
    // 回调需要手动 `isDark.value = next` 写入才能响应主题切换，若仍用函数
    // 形式初始化，这次写入会在开发模式下触发 Ripple 的 "Writing to a
    // read-only derived" 警告且不生效（真机复现：深色模式切换后 Empty 的
    // darkModeImage 不会跟着切换）。传非函数值才会落进 `track(value)`
    // 重载，得到可写的 `Tracked<V>`。
    // 初始值固定为 false 与 SSR 输出一致（服务端没有 document），挂载后在 effect 里读取真实主题，
    // 否则首次渲染分支与服务端不同会导致水合错位。
    const isDark = track<boolean>(false);

    effect(() => {
        if (darkModeImage === undefined || typeof MutationObserver === 'undefined') return;
        const sync = () => {
            const next = document.documentElement.getAttribute('data-theme') === 'dark';
            untrack(() => { if (next !== isDark.value) isDark.value = next; });
        };
        sync();
        const observer = new MutationObserver(sync);
        observer.observe(document.documentElement, { attributes: true, attributeFilter: ['data-theme'] });
        return () => observer.disconnect();
    });

    const displayImage = track<any>(() => (isDark.value && darkModeImage !== undefined) ? darkModeImage : image);

    <>
        <div class={classes} style={style} aria-label={ariaLabel}>
            <div class="lotus-empty-image" style={imageStyle}>
                {displayImage.value}
            </div>
            <div class="lotus-empty-content">
                @if (title !== undefined && isTitleString) {
                    <TypographyTitle heading={headingLevel} weight={image !== undefined ? 'default' : 'regular'}>{title}</TypographyTitle>
                }
                @if (title !== undefined && !isTitleString) {
                    <>{title}</>
                }
                @if (description !== undefined) {
                    <div class="lotus-empty-description">{description}</div>
                }
            </div>
            @if (hasChildren) {
                <div class="lotus-empty-footer">{children}</div>
            }
        </div>

        <style>
            .lotus-empty {
                display: flex;
                box-sizing: border-box;
            }

            .lotus-empty-vertical {
                flex-direction: column;
                align-items: center;
                text-align: center;
            }

            .lotus-empty-horizontal {
                flex-direction: row;
                align-items: center;
            }

            .lotus-empty-image {
                flex-shrink: 0;
                display: flex;
                align-items: center;
                justify-content: center;
            }

            .lotus-empty-vertical .lotus-empty-content {
                margin-top: var(--lotus-spacing-loose);
            }

            .lotus-empty-horizontal .lotus-empty-content {
                margin-inline-start: var(--lotus-spacing-extra-loose);
            }

            .lotus-empty-description {
                margin-top: var(--lotus-spacing-super-tight);
                color: var(--lotus-color-text-2);
                font-size: var(--lotus-font-body-size);
            }

            .lotus-empty-footer {
                margin-top: var(--lotus-spacing-loose);
            }
        </style>
    </>
}
