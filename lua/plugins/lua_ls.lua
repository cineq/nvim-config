return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        lua_ls = {
          settings = {
            Lua = {
              diagnostics = {
                globals = { "vim", "describe", "it", "before_each", "after_each", "assert" },
              },
              workspace = {
                checkThirdParty = false,
                library = {
                  -- tutaj trzymasz globalne stuby/typy:
                  [vim.fn.stdpath("config") .. "/lua/types"] = true,
                },
              },
            },
          },
        },
      },
    },
  },
}
