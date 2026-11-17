import { Context } from 'ripple';

/** Dropdown 下发给菜单项的配置（对齐 Semi DropdownContext）。 */
export interface DropdownContextValue {
  showTick?: boolean;
}

export const DropdownContext = new Context<DropdownContextValue>();
