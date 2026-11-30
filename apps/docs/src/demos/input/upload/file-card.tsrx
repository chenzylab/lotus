import { track } from 'ripple';
import { UploadFileCard, Button, type FileItem } from '@lotus/ripple';

const picture =
  'data:image/svg+xml,' +
  encodeURIComponent(
    '<svg xmlns="http://www.w3.org/2000/svg" width="96" height="64"><rect width="96" height="64" fill="#cce5ff"/><circle cx="48" cy="32" r="20" fill="#0064fa"/></svg>',
  );

export function UploadFileCardDemo() @{
  const item = track<FileItem>({
    uid: 'standalone',
    name: '项目说明.pdf',
    size: 2048,
    percent: 0,
    status: 'uploadFail',
    validateMessage: '连接中断，请重试',
  });
  const disabled = track(false);
  const listType = track<'list' | 'picture'>('list');
  const mounted = track(true);
  const log = track('等待操作');

  <section class="demo-upload-file-card">
    <div style="display:flex;gap:8px;flex-wrap:wrap;margin-bottom:16px">
      <Button
        onClick={() => {
          item.value = {
            ...item.value,
            name: '更新后的说明.pdf',
            status: 'uploading',
            percent: 63,
          };
        }}
      >
        更新进度
      </Button>
      <Button
        onClick={() => {
          item.value = { ...item.value, name: '设计稿.svg', status: 'success', url: picture };
          listType.value = 'picture';
        }}
      >
        切换图片卡片
      </Button>
      <Button
        onClick={() => {
          item.value = {
            ...item.value,
            name: '损坏图片.svg',
            status: 'success',
            url: 'data:image/png;base64,invalid',
          };
        }}
      >
        模拟图片失败
      </Button>
      <Button
        onClick={() => {
          item.value = {
            ...item.value,
            url: undefined,
            fileInstance: new File(
              ['<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32"/>'],
              '本地图片.svg',
              { type: 'image/svg+xml' },
            ),
            name: '本地图片.svg',
            status: 'success',
          };
        }}
      >
        替换本地图片
      </Button>
      <Button
        onClick={() => {
          disabled.value = !disabled.value;
        }}
      >
        切换卡片禁用
      </Button>
      <Button
        onClick={() => {
          mounted.value = !mounted.value;
        }}
      >
        挂载或卸载卡片
      </Button>
    </div>
    @if (mounted.value) {
      <UploadFileCard
        item={item}
        listType={listType}
        disabled={disabled}
        showRetry={true}
        showReplace={true}
        showPicInfo={true}
        onPreviewClick={(file) => {
          log.value = `预览：${file.name}`;
        }}
        onRetry={(file) => {
          log.value = `重试：${file.name}`;
          item.value = { ...file, status: 'uploading', percent: 25 };
        }}
        onReplace={(file) => {
          log.value = `替换：${file.name}`;
        }}
        onRemove={(file) => {
          log.value = `移除：${file.name}`;
          mounted.value = false;
        }}
      />
    }
    <output>{log.value}</output>
  </section>
}
