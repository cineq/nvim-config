return {
  {
    "yetone/avante.nvim",
    opts = {
      provider = "claude",
      behaviour = {
        use_cwd_as_project_root = true,
      },
      providers = {
        claude = {
          endpoint = "http://localhost:4141",
          model = "claude-opus-4.6",
          api_key_name = "ANTHROPIC_AUTH_TOKEN",
          extra_request_body = {
            temperature = 0,
            max_tokens = 8192,
          },
        },
      },
    },
    config = function(_, opts)
      require("avante").setup(opts)

      -- Workaround for upstream bug in avante.nvim:
      -- llm_tools/attempt_completion.lua calls bash.func without `path`,
      -- causing nil-path crash in bash.lua:225.
      -- See: lua/avante/llm_tools/attempt_completion.lua:93
      local bash = require("avante.llm_tools.bash")
      local original_bash_func = bash.func
      bash.func = function(input, bash_opts)
        if input and input.path == nil then input.path = "." end
        return original_bash_func(input, bash_opts)
      end
    end,
  },
}
