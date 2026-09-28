return {
  {
    "yetone/avante.nvim",
    version = "v0.1.1",
    -- LazyVim sets auto_set_keymaps=false and only maps <leader>aa/<leader>ae in
    -- normal mode, so a visual selection never reaches avante. Re-add the visual
    -- variants by calling the same api functions avante binds to <Plug>(AvanteAsk)
    -- and <Plug>(AvanteEdit) — running them as a callback keeps visual mode active
    -- so get_visual_selection_and_range() can read the live selection.
    keys = {
      {
        "<leader>aa",
        function()
          require("avante.api").ask()
        end,
        mode = "v",
        desc = "Ask Avante (selection)",
      },
      {
        "<leader>ae",
        function()
          require("avante.api").edit()
        end,
        mode = "v",
        desc = "Edit Avante (selection)",
      },
    },
    opts = {
      -- NOTE: an explicit `provider` here makes config.lua treat it as pinned, and
      -- the model saved by :AvanteModels (~/.config/avante.nvim/config.json) is only
      -- restored when its last_provider matches this value (config.lua:1341-1345).
      -- :AvanteSwitchProvider is session-only and never persists, so a mismatch here
      -- means avante silently drops back to this provider on every restart.
      provider = "openai",
      behaviour = {
        use_cwd_as_project_root = true,
      },
      selection = {
        enabled = true,
        hint_display = "immediate",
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
        openai = {
          endpoint = "https://api.openai.com/v1",
          model = "gpt-5.6-sol",
          api_key_name = "OPENAI_API_KEY",
          -- Avante's stock resolver only routes *-codex models to /v1/responses, so
          -- every other gpt-5 lands on /v1/chat/completions while still keeping
          -- reasoning_effort (set_allowed_params only strips it for non-reasoning
          -- models). OpenAI rejects that combination as soon as tools are sent:
          -- "Function tools with reasoning_effort are not supported ... use
          -- /v1/responses or set reasoning_effort to 'none'". Route every reasoning
          -- model to the Response API instead, mirroring openai.is_reasoning_model.
          use_response_api = function(conf)
            local model = conf and conf.model
            if type(model) ~= "string" then
              return false
            end
            return model:match("^o%d+") ~= nil or (model:match("gpt%-5") ~= nil and model ~= "gpt-5-chat")
          end,
          -- Keep the conversation stateless. With this true (avante's default),
          -- parse_messages DROPS the `function_call` items from the input and
          -- relies on previous_response_id to carry them server-side
          -- (openai.lua:295). The moment that id is missing — a stream that
          -- errored before response.completed, a cancelled turn — the request
          -- still carries `function_call_output` items with nothing to match
          -- them, and OpenAI rejects it with "No tool call found for function
          -- call output with call_id ...". False makes avante emit the matching
          -- function_call items inline, which is self-healing.
          support_previous_response_id = false,
          extra_request_body = {
            -- Becomes max_output_tokens on the Response API, which also has to
            -- cover reasoning tokens — keep it well above the visible reply size.
            max_completion_tokens = 32768,
          },
        },
      },
      mode = "agentic",
    },
    config = function(_, opts)
      -- Second half of the support_previous_response_id fix above. Even with that
      -- set false, parse_curl_args still hijacks any request containing tool
      -- results whenever a response id happens to be cached, replacing the whole
      -- input with just the function outputs (openai.lua:896-906). That silently
      -- drops history — including a brand new user message — and desyncs as soon
      -- as the id is stale. Clear the cached id before every request so avante
      -- always sends the full, self-contained input.
      -- Must run before setup(): the provider functor is a copy of this module
      -- taken when it is first materialised (providers/init.lua:160).
      local openai = require("avante.providers.openai")
      local original_parse_curl_args = openai.parse_curl_args
      openai.parse_curl_args = function(self, prompt_opts)
        self.last_response_id = nil
        return original_parse_curl_args(self, prompt_opts)
      end

      require("avante").setup(opts)
      -- Workaround for upstream bug in avante.nvim:
      -- llm_tools/attempt_completion.lua calls bash.func without `path`,
      -- causing nil-path crash in bash.lua:225.
      -- See: lua/avante/llm_tools/attempt_completion.lua:93
      local bash = require("avante.llm_tools.bash")
      local original_bash_func = bash.func
      bash.func = function(input, bash_opts)
        if input and input.path == nil then
          input.path = "."
        end
        return original_bash_func(input, bash_opts)
      end
    end,
  },
}
