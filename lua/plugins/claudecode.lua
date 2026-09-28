return {
  "coder/claudecode.nvim",
  -- avante is the default agent and owns <leader>a, so the LazyVim claudecode
  -- keymaps below are disabled. But LazyVim lazy-loads this plugin ONLY through
  -- those keys (no cmd/event/ft), so with every key disabled the plugin never
  -- loads and its :ClaudeCode* commands are never registered (E492). Add cmd
  -- triggers so the commands themselves load the plugin on demand.
  cmd = {
    "ClaudeCode",
    "ClaudeCodeFocus",
    "ClaudeCodeOpen",
    "ClaudeCodeClose",
    "ClaudeCodeStart",
    "ClaudeCodeStop",
    "ClaudeCodeStatus",
    "ClaudeCodeSend",
    "ClaudeCodeAdd",
    "ClaudeCodeTreeAdd",
    "ClaudeCodeSelectModel",
    "ClaudeCodeDiffAccept",
    "ClaudeCodeDiffDeny",
  },
  keys = {
    { "<leader>a", false, mode = { "n", "v" } },
    { "<leader>ac", false },
    { "<leader>af", false },
    { "<leader>ar", false },
    { "<leader>aC", false },
    { "<leader>ab", false },
    { "<leader>as", false, mode = "v" },
    { "<leader>as", false, ft = { "NvimTree", "neo-tree", "oil" } },
    { "<leader>aa", false },
    { "<leader>ad", false },
  },
}
