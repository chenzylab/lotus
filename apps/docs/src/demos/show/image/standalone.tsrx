import { track } from 'ripple';
import { Button, ImagePreview } from '@lotus/ripple';

function svgSrc(width: number, height: number, color: string) {
    return 'data:image/svg+xml;base64,' +
        btoa(`<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}"><rect width="${width}" height="${height}" fill="${color}"/></svg>`);
}

const SRC_LIST = [svgSrc(800, 400, '#60a5fa'), svgSrc(400, 800, '#f472b6'), svgSrc(600, 600, '#34d399')];

export function StandaloneImagePreviewDemo() @{
    const visible = track(false);

    <>
        <Button onClick={() => { visible.value = true; }}>打开预览</Button>
        <ImagePreview
            src={SRC_LIST}
            visible={visible}
            infinite
            showTooltip
            previewTitle="示例图片"
            onVisibleChange={(v: boolean) => { visible.value = v; }}
        />
    </>
}
