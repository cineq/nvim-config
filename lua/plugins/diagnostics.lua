return {
  {
    "neovim/nvim-lspconfig",
    -- ROOT CAUSE of "diagnostics don't refresh after I fix/paste code":
    --
    --   vim/lsp/sync.lua:136: assertion failed!  (compute_start_range)
    --
    -- That assert is `assert(prev_lines[firstline])`. nvim keeps a mirror of
    -- the buffer's previous contents (_changetracking buf_state.lines) and
    -- diffs against it to build an incremental textDocument/didChange. When
    -- the mirror desyncs from the real buffer, the assert throws *inside the
    -- nvim_buf_attach on_lines callback* (lsp.lua:938) -- so send_changes
    -- aborts and the didChange notification is NEVER SENT. The server keeps
    -- analysing a stale copy of the file and its diagnostics freeze at the
    -- pre-correction state. Same root cause as copilot's repeated
    -- "getCompletions: RangeError: Illegal value for lineNumber".
    --
    -- _changetracking.lua:355 only takes the buggy incremental path when the
    -- client's group resolves to TextDocumentSyncKind.Incremental, and
    -- get_group() (line 66) demotes Incremental -> Full whenever
    -- flags.allow_incremental_sync is false. So forcing that flag off on
    -- EVERY client makes compute_diff unreachable.
    --
    -- vim.lsp.config("*") only covers servers configured through
    -- vim.lsp.config/lspconfig. Clients started directly by a plugin
    -- (copilot.lua, avante, none-ls) call vim.lsp.start() themselves and
    -- would keep incremental sync -- one such client on the buffer is enough
    -- to reproduce the crash. So we also wrap vim.lsp.start.
    --
    -- The flag must be set BEFORE the client attaches to a buffer:
    -- changetracking.init() snapshots per-group state at attach time, and
    -- changing the group afterwards trips the "changetracking.init must have
    -- been called for all LSP clients" error at _changetracking.lua:343.
    -- Both hooks below run pre-attach; do NOT move this to LspAttach.
    init = function()
      vim.lsp.config("*", {
        flags = { allow_incremental_sync = false },
      })

      local orig_start = vim.lsp.start
      ---@diagnostic disable-next-line: duplicate-set-field
      vim.lsp.start = function(config, opts)
        if type(config) == "table" then
          config.flags = config.flags or {}
          config.flags.allow_incremental_sync = false
        end
        return orig_start(config, opts)
      end
    end,
    opts = {
      diagnostics = {
        -- Secondary: LazyVim defaults this to false, which withholds the
        -- on-screen redraw of diagnostics until you leave insert mode.
        update_in_insert = true,
      },
    },
  },
}
