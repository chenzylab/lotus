import { Cropper } from '@lotus/ripple';

const DEMO_SRC =
    'data:image/svg+xml;base64,' +
    btoa(
        unescape(
            encodeURIComponent(
                '<svg xmlns="http://www.w3.org/2000/svg" width="800" height="600">' +
                    '<rect width="800" height="600" fill="#eef2ff"/>' +
                    '<circle cx="250" cy="300" r="180" fill="#60a5fa"/>' +
                    '<rect x="450" y="120" width="280" height="360" fill="#f472b6"/>' +
                    '</svg>',
            ),
        ),
    );

export function PreviewCropperDemo() @{
    <div style={{ display: 'flex', gap: '16px', alignItems: 'flex-start' }}>
        <div style={{ width: '300px', height: '220px' }}>
            <Cropper
                src={DEMO_SRC}
                aspectRatio={4 / 3}
                preview={() => document.getElementById('lotus-cropper-preview-demo')}
                cropperBoxStyle={{ outline: '2px solid var(--lotus-color-primary)' }}
                style={{ width: '100%', height: '100%' }}
                aria-label="实时预览 Cropper"
            />
        </div>
        <div id="lotus-cropper-preview-demo" style={{ width: '160px', height: '160px', background: 'var(--lotus-color-fill-1)' }} />
    </div>
}
