return {
  {
    "folke/edgy.nvim",
    optional = true,
    opts = function(_, opts)
      -- drop auto-pinned Neo-tree side panes so opening files doesn't spawn extra splits
      for _, pos in ipairs({ "left", "right", "top", "bottom" }) do
        if opts[pos] then
          opts[pos] = vim.tbl_filter(function(view)
            return not (type(view) == "table" and view.ft == "neo-tree")
          end, opts[pos])
        end
      end
    end,
  },
}
