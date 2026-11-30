import { track, untrack } from 'ripple';
import { CopyableFoundation, type CopyableState } from '@lotus/foundation/basic/typography';
import { isBackWardPending, type SidebarMode, type ImageUploadNodeOptions } from '@lotus/foundation/show/sidebar';
import { Container, type ContainerProps } from './container.tsrx';
import { Options, type SidebarOption, type OptionsProps } from './options.tsrx';
import { CodeContent, CodeItemView, type CodeItem, type CodeContentProps } from './code-content.tsrx';
import { Annotation, type AnnotationProps, type AnnotationGroup, type AnnotationItem } from './annotation.tsrx';
import { MCPConfigure, type MCPConfigureProps, type MCPOption, type MCPMode } from './mcp-configure.tsrx';
import { FileContent, type FileContentItem, type FileContentProps } from './file-content.tsrx';
import { FileItem, type FileItemProps } from './file-item.tsrx';
import { IconArrowLeft, IconClose } from '@lotus/icons';
import { zhCN } from '@lotus/locale';
import { LocaleContext } from '../../other/config-provider/locale-context.js';
import { resolveProp, type MaybeTracked } from '../../_shared/maybe-tracked.js';

export interface SidebarHeaderProps {
    isMainMode: MaybeTracked<boolean>;
    title?: any;
    detailHeader?: MaybeTracked<any>;
    showClose: boolean;
    onBack: (event: MouseEvent) => void;
    onCancel: (event: MouseEvent) => void;
}

/**
 * Sidebar 详情视图的返回箭头 + 标题头部 + 关闭按钮；对齐 tsrx 组件必须在
 * 渲染块（而非普通函数返回值）里使用 `@if`/JSX 的约束，独立拆成子组件而非
 * 内部函数。作为 `Container.header` 的自定义覆盖值，必须自带关闭按钮——
 * 否则 `showClose` 语义在自定义 header 场景下会静默失效（真机验证阶段发现）。
 */
function SidebarHeader({ isMainMode: isMainModeProp, title, detailHeader: detailHeaderProp, showClose, onBack, onCancel }: SidebarHeaderProps) @{
    const isMainMode = track(() => !!resolveProp(isMainModeProp));
    const detailHeader = track(() => resolveProp(detailHeaderProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    // "返回"箭头带阅读顺序语义（LTR 指向左表示返回，RTL 下阅读顺序反转，
    // 返回箭头应指向右），RTL 下水平镜像。
    const rtlIconStyle = track<Record<string, any> | undefined>(() => (locale.value.dir === 'rtl' ? { transform: 'scaleX(-1)' } : undefined));

    <>
    <div class="lotus-sidebar-header">
        @if (!isMainMode.value) {
            <button type="button" class="lotus-sidebar-back" aria-label={locale.value.Sidebar.back} onClick={onBack}>
                <IconArrowLeft style={rtlIconStyle} />
            </button>
        }
        @if (detailHeader.value !== undefined && !isMainMode.value) {
            <>{detailHeader.value}</>
        } @else {
            <div class="lotus-sidebar-title">{title}</div>
        }
        @if (showClose) {
            <button type="button" class="lotus-sidebar-close" aria-label={locale.value.Sidebar.close} onClick={onCancel}>
                <IconClose />
            </button>
        }
    </div>

    <style>
        .lotus-sidebar-header {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: var(--lotus-spacing-base) var(--lotus-spacing-base-loose);
        }

        .lotus-sidebar-back {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 24px;
            height: 24px;
            border: none;
            background: transparent;
            border-radius: var(--lotus-border-radius-small);
            color: var(--lotus-color-text-2);
            cursor: pointer;
            flex-shrink: 0;
        }

        .lotus-sidebar-back:hover {
            background: var(--lotus-color-fill-0);
            color: var(--lotus-color-text-0);
        }

        .lotus-sidebar-title {
            flex: 1;
            min-width: 0;
            font-size: var(--lotus-font-h5-size);
            font-weight: 600;
            color: var(--lotus-color-text-0);
        }

        .lotus-sidebar-close {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 24px;
            height: 24px;
            border: none;
            background: transparent;
            border-radius: var(--lotus-border-radius-small);
            color: var(--lotus-color-text-2);
            cursor: pointer;
            flex-shrink: 0;
        }

        .lotus-sidebar-close:hover {
            background: var(--lotus-color-fill-0);
            color: var(--lotus-color-text-0);
        }
    </style>
    </>
}

export { Container, Options, CodeContent, Annotation, MCPConfigure, FileContent, FileItem };
export { CodeItemView as SidebarCodeItemView } from './code-content.tsrx';
export type { CodeItemViewProps as SidebarCodeItemViewProps } from './code-content.tsrx';
export type {
    ContainerProps,
    OptionsProps,
    CodeContentProps,
    AnnotationProps,
    MCPConfigureProps,
    FileContentProps,
    FileItemProps,
    SidebarOption,
    CodeItem,
    FileContentItem,
    AnnotationGroup,
    AnnotationItem,
    MCPOption,
    MCPMode,
};

export interface SidebarProps extends Omit<ContainerProps, 'children' | 'renderHeader' | 'header'> {
    mode?: MaybeTracked<SidebarMode>;
    detailContent?: MaybeTracked<CodeItem | FileContentItem | any>;
    activeKey?: MaybeTracked<string>;
    options?: MaybeTracked<SidebarOption[]>;
    onActiveOptionChange?: (event: MouseEvent, key: string) => void;
    renderMainContent?: (activeKey: string | undefined) => any;
    renderOptionItem?: (option: SidebarOption, onChange: (key: string) => void) => any;
    renderDetailHeader?: (mode: SidebarMode, detailContent: any) => any;
    renderDetailContent?: (mode: SidebarMode) => any;
    fileEditable?: boolean;
    onFileContentChange?: (content: string) => void;
    onBackWard?: (event: MouseEvent, mode: SidebarMode) => void | Promise<any>;
    onDetailContentCopy?: (event: MouseEvent | undefined, content: string, succeeded: boolean) => void;
    /** file 详情编辑器里图片上传节点的配置（对齐 Semi imgUploadProps）。 */
    imgUploadProps?: ImageUploadNodeOptions;
}

/**
 * Sidebar：Container 浮层壳 + mode 路由的主视图/详情视图。mode='main' 渲染
 * Options 选项列表，其余 mode（'code'/'file'/自定义）渲染详情视图——
 * `renderDetailContent` 优先级最高，完全接管；否则按 mode 分流到内置的
 * CodeItem/FileItem 详情渲染。`onBackWard` 防重复触发对齐 chenzy.design 的
 * 增强（Semi 源码同步调用不 await，连点可重复触发）。
 */
export function Sidebar({
    mode: modeProp = 'main',
    detailContent: detailContentProp,
    activeKey: activeKeyProp,
    options: optionsProp,
    onActiveOptionChange,
    renderMainContent,
    renderOptionItem,
    renderDetailHeader,
    renderDetailContent,
    fileEditable = true,
    onFileContentChange,
    onBackWard,
    onDetailContentCopy,
    title,
    visible,
    resizable,
    minWidth,
    maxWidth,
    defaultSize,
    motion,
    imgUploadProps,
    showClose = true,
    onCancel,
    afterVisibleChange,
    class: className,
    style,
}: SidebarProps) @{
    const mode = track(() => resolveProp(modeProp));
    const detailContent = track(() => resolveProp(detailContentProp));
    const activeKey = track(() => resolveProp(activeKeyProp));
    const options = track(() => resolveProp(optionsProp));
    const localeTracked = LocaleContext.get();
    const locale = track(() => localeTracked?.value ?? zhCN);

    const copyState = track<CopyableState>({ copied: false });
    const copyFoundation = new CopyableFoundation({
        getState: () => untrack(() => copyState.value),
        setState: (patch: Partial<CopyableState>) => { copyState.value = { ...untrack(() => copyState.value), ...patch }; },
    });

    const backWardStatus = track<'idle' | 'pending'>('idle');

    function handleBackWard(event: MouseEvent) {
        if (isBackWardPending(untrack(() => backWardStatus.value))) return;
        const result = onBackWard?.(event, mode.value);
        if (result && typeof (result as Promise<any>).then === 'function') {
            backWardStatus.value = 'pending';
            (result as Promise<any>).finally(() => { backWardStatus.value = 'idle'; });
        }
    }

    function handleDetailCopy(event: MouseEvent) {
        const content = typeof detailContent.value?.content === 'string' ? detailContent.value.content : '';
        copyFoundation.copy(content, onDetailContentCopy, event);
    }

    const isMainMode = track<boolean>(() => mode.value === 'main');
    const detailHeaderContent = track<any>(() => (renderDetailHeader && !isMainMode.value ? renderDetailHeader(mode.value, detailContent.value) : undefined));

    <>
        <Container
            title={title}
            visible={visible}
            resizable={resizable}
            minWidth={minWidth}
            maxWidth={maxWidth}
            defaultSize={defaultSize}
            motion={motion}
            showClose={showClose}
            onCancel={onCancel}
            afterVisibleChange={afterVisibleChange}
            header={<SidebarHeader isMainMode={isMainMode} title={title} detailHeader={detailHeaderContent} showClose={showClose} onBack={handleBackWard} onCancel={(event) => onCancel?.(event)} />}
            class={className}
            style={style}
        >
            @if (renderDetailContent && !isMainMode.value) {
                <>{renderDetailContent(mode.value)}</>
            } @else if (isMainMode.value && renderMainContent) {
                <>{renderMainContent(activeKey.value)}</>
            } @else if (isMainMode.value) {
                <Options options={options} activeKey={activeKey} onActiveOptionChange={onActiveOptionChange} renderOptionItem={renderOptionItem} />
            } @else if (mode.value === 'code') {
                <>
                    // 对齐 Semi：详情视图直接渲染单个代码块（不包折叠面板），JsonViewer 撑满高度
                    <CodeItemView item={track(() => (detailContent.value ?? { key: '', content: '' }) as CodeItem)} jsonViewerProps={{ height: '100%' }} />
                    <button type="button" class="lotus-sidebar-copy" onClick={handleDetailCopy}>
                        {copyState.value.copied ? locale.value.Typography.copied : locale.value.Typography.copy}
                    </button>
                </>
            } @else if (mode.value === 'file') {
                <FileItem content={track(() => (detailContent.value as FileContentItem | undefined)?.content ?? "")} editable={fileEditable} onContentChange={onFileContentChange} imgUploadProps={imgUploadProps} />
            }
        </Container>

        <style>
            .lotus-sidebar-copy {
                margin-top: 8px;
                border: 1px solid var(--lotus-color-border);
                background: var(--lotus-color-bg-0);
                color: var(--lotus-color-text-1);
                border-radius: var(--lotus-border-radius-small);
                padding: 2px 8px;
                font-size: 12px;
                cursor: pointer;
            }
        </style>
    </>
}
