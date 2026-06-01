-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here

local function sketchyvim_update_mode()
  local mode = vim.fn.mode()
  local label = "NORMAL"
  if mode == "i" or mode == "ic" or mode == "ix" then
    label = "INSERT"
  elseif mode == "v" or mode == "V" or mode == "\22" then
    label = "VISUAL"
  elseif mode == "c" then
    label = "CMD"
  elseif mode == "R" or mode == "Rc" or mode == "Rx" then
    label = "REPLACE"
  elseif mode == "s" or mode == "S" or mode == "\19" then
    label = "SELECT"
  elseif mode == "t" then
    label = "TERM"
  end

  local cache_dir = vim.fn.expand("~/.cache/sketchyvim")
  vim.fn.mkdir(cache_dir, "p")
  vim.fn.writefile({ label }, cache_dir .. "/mode")
end

vim.api.nvim_create_autocmd({ "ModeChanged", "VimEnter" }, {
  callback = sketchyvim_update_mode,
})
