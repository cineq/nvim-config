-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Buffer switching that respects winfixbuf (avoids E1513 in Avante/neo-tree windows).
-- If current window has winfixbuf=true, jump to a non-winfixbuf window first.
local function with_normal_win(action)
  return function()
    if vim.wo.winfixbuf then
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local ok, fixed = pcall(vim.api.nvim_get_option_value, "winfixbuf", { win = win })
        if ok and not fixed then
          vim.api.nvim_set_current_win(win)
          break
        end
      end
    end
    vim.cmd(action)
  end
end

vim.keymap.set("n", "<S-h>", with_normal_win("BufferLineCyclePrev"), { desc = "Prev Buffer" })
vim.keymap.set("n", "<S-l>", with_normal_win("BufferLineCycleNext"), { desc = "Next Buffer" })
vim.keymap.set("n", "[b", with_normal_win("BufferLineCyclePrev"), { desc = "Prev Buffer" })
vim.keymap.set("n", "]b", with_normal_win("BufferLineCycleNext"), { desc = "Next Buffer" })
