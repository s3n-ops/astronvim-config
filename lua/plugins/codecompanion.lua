-- AI assistant: CodeCompanion as an ACP client for a CLI agent.
-- Off by default. Enable with `features = { ai = { enabled = true } }` in
-- lua/local.lua.

local settings = require "settings"
if not settings.on "ai" then return {} end
local ai = vim.tbl_extend("keep", type(settings.features.ai) == "table" and settings.features.ai or {}, {
  adapter = "claude_code",
})

-- Default command of CodeCompanion's ACP adapter presets. `ai.command`
-- overrides it, and is required for an adapter missing here.
local commands = {
  auggie_cli = "auggie",
  claude_code = "claude-agent-acp",
  codex = "codex-acp",
  copilot_acp = "copilot",
  gemini_cli = "gemini",
  goose = "goose",
  mistral_vibe = "vibe-acp",
  opencode = "opencode",
}

local command = ai.command or commands[ai.adapter]
local acp = command and vim.fn.exepath(command) or ""
if acp == "" then
  vim.schedule(
    function()
      vim.notify(
        ("features.ai: no command for adapter %s on PATH (%s)"):format(ai.adapter, command or "set ai.command"),
        vim.log.levels.WARN
      )
    end
  )
  return {}
end

---@type LazySpec
return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
    cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions", "CodeCompanionToggle", "CodeCompanionClear" },
    keys = {
      { "<Leader>aa", "<Cmd>CodeCompanionActions<CR>", mode = { "n", "v" }, desc = "CodeCompanion actions" },
      { "<Leader>ac", "<Cmd>CodeCompanionChat Toggle<CR>", mode = { "n", "v" }, desc = "Toggle chat" },
      { "<Leader>ai", "<Cmd>CodeCompanion<CR>", mode = "n", desc = "Inline prompt" },
      { "<Leader>ad", "<Cmd>CodeCompanionChat Add<CR>", mode = "v", desc = "Add to chat" },
    },
    opts = {
      adapters = {
        acp = {
          [ai.adapter] = function()
            local adapter = require("codecompanion.adapters").extend(ai.adapter, {
              commands = { default = { acp } },
            })
            -- The inline strategy calls this; ACP adapters do not define it.
            if not adapter.map_schema_to_params then adapter.map_schema_to_params = function() return {} end end
            return adapter
          end,
        },
      },
      display = {
        position = "float",
        width = 40,
        height = 30,
        border = "rounded",
        bg = "Normal",
      },
      opts = { log_level = "WARN" },
      interactions = {
        chat = { adapter = ai.adapter },
        inline = { adapter = ai.adapter },
      },
    },
    config = function(_, opts)
      local codecompanion = require "codecompanion"
      codecompanion.setup(opts)
      vim.api.nvim_create_user_command("CodeCompanionToggle", function() codecompanion.toggle() end, {
        desc = "Toggle CodeCompanion chat",
      })
      vim.api.nvim_create_user_command("CodeCompanionClear", function()
        local chat = codecompanion.last_chat()
        if chat then chat:clear() end
      end, { desc = "Clear CodeCompanion chat" })
    end,
  },
  {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
      mappings = {
        n = { ["<Leader>a"] = { desc = "AI Companion" } },
        v = { ["<Leader>a"] = { desc = "AI Companion" } },
      },
    },
  },
}
