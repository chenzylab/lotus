import { FullLabelTree } from './full-label-expand.tsrx';

export function TreeDoubleClickDemo() {
    return <div data-tree-double-click-demo>
        <FullLabelTree mode="default-double" />
        <FullLabelTree mode="virtual-double" />
        <FullLabelTree mode="multiple-double" />
    </div>;
}
