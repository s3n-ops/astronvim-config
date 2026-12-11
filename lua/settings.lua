-- Settings of this config: defaults, overridden by lua/local.lua.
--
-- lua/local.lua is machine-local and ignored by git. `just install` creates
-- it from local.skel.lua. Without it the defaults below apply, so a fresh
-- clone starts without any further step.

local defaults = {
  colorscheme = "NeoSolarized",
  background = "light", -- "light" | "dark", used by NeoSolarized
  icons = true, -- false without a Nerd Font

  -- Language packs from AstroCommunity. A pack brings treesitter parsers,
  -- language server, linters, formatters and, where available, a debugger.
  languages = {
    ansible = true,
    bash = true,
    docker = true,
    go = true,
    helm = true,
    json = true,
    just = true,
    lua = true,
    markdown = true,
    nushell = true,
    rust = true,
    terraform = true,
    toml = true,
    yaml = true,
  },

  -- false: Mason installs nothing on its own. Use this behind a proxy that
  -- blocks GitHub downloads, or where only approved binaries may run. Tools
  -- found on PATH are used either way.
  mason_install = true,

  -- Optional modules of this config. true/false, or a table with `enabled`.
  features = {
    -- AI assistant (CodeCompanion over ACP). Needs the adapter's command on
    -- PATH. adapter: a CodeCompanion ACP preset, e.g. "claude_code",
    -- "codex", "gemini_cli", "opencode".
    -- command: overrides the preset's binary.
    ai = { enabled = false, adapter = "claude_code" },
    tts = true, -- read the visual selection aloud, needs spd-say
    zellij = true, -- <C-h/j/k/l> across Zellij panes, only inside Zellij
  },

  -- What `just upgrade` does after `git pull`.
  upgrade = {
    plugins = true, -- install, clean and update plugins within AstroNvim's pins
    tools = true, -- update the Mason tools
    acp = true, -- update claude-agent-acp, only while features.ai is on
  },

  -- Plugins to turn off, by "owner/repo", including AstroNvim's own.
  disable = {},

  -- Extra lazy.nvim specs for this machine only.
  extra = {},
}

local function report(msg, level)
  vim.schedule(function() vim.notify("lua/local.lua: " .. msg, level) end)
end

-- Loaded with loadfile rather than require: lazy.nvim's module loader turns
-- a syntax error into an unreadable error object.
local function load_local()
  local path = vim.fn.stdpath "config" .. "/lua/local.lua"
  if not vim.uv.fs_stat(path) then return {} end -- a missing file is fine
  local chunk, load_err = loadfile(path)
  if not chunk then
    report(load_err, vim.log.levels.ERROR)
    return {}
  end
  local ok, result = pcall(chunk)
  if not ok then
    report(tostring(result), vim.log.levels.ERROR)
    return {}
  end
  if type(result) ~= "table" then
    report("must return a table", vim.log.levels.ERROR)
    return {}
  end
  return result
end

local user = load_local()

-- Unknown keys are usually typos. Name them instead of ignoring them.
for key in pairs(user) do
  if defaults[key] == nil then report("unknown setting " .. tostring(key), vim.log.levels.WARN) end
end
if type(user.features) == "table" then
  for key in pairs(user.features) do
    if defaults.features[key] == nil then report("unknown feature " .. tostring(key), vim.log.levels.WARN) end
  end
end
if type(user.upgrade) == "table" then
  for key, value in pairs(user.upgrade) do
    if defaults.upgrade[key] == nil then
      report("unknown upgrade step " .. tostring(key), vim.log.levels.WARN)
    elseif type(value) ~= "boolean" then
      report("upgrade." .. key .. " must be true or false", vim.log.levels.WARN)
    end
  end
end

local M = vim.tbl_deep_extend("force", defaults, user)

-- Whether a feature is on: `name = true` or `name = { enabled = true }`.
function M.on(name)
  local value = M.features[name]
  if type(value) == "table" then return value.enabled == true end
  return value == true
end

return M
