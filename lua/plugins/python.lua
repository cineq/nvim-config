return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ruff = {
          -- Disable formatting from ruff LSP - let conform.nvim handle it
          on_attach = function(client, bufnr)
            client.server_capabilities.documentFormattingProvider = false
            client.server_capabilities.documentRangeFormattingProvider = false
          end,
        },
      },
    },
  },
}
