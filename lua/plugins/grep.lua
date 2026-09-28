-- Scoped grep: root/cwd are too broad in multi-million-file repos.
-- LazyVim.pick.open() honours opts.cwd regardless of the active picker.
return {
  {
    "LazyVim/LazyVim",
    keys = {
      {
        "<leader>sf",
        function()
          LazyVim.pick.open("live_grep", { cwd = vim.fn.expand("%:p:h") })
        end,
        desc = "Grep (current file dir)",
      },
      {
        "<leader>sF",
        function()
          vim.ui.input({
            prompt = "Grep in dir: ",
            default = vim.fn.expand("%:p:h") .. "/",
            completion = "dir",
          }, function(dir)
            if dir and dir ~= "" then
              LazyVim.pick.open("live_grep", { cwd = vim.fn.expand(dir) })
            end
          end)
        end,
        desc = "Grep (pick dir)",
      },
    },
  },
}
