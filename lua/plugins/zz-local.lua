-- Machine-local plugin changes from lua/local.lua: `disable` turns plugins
-- off, `extra` adds specs. Named zz- so lazy.nvim imports it last.

local settings = require "settings"

---@type LazySpec
local specs = {}

-- lazy.nvim calls `enabled` before it drops the plugin's fragments. A name
-- that no other spec uses has only this fragment, which is usually a typo.
-- The spec is read more than once, `vim.g` keeps it to one message per name.
local function disabled(name)
  return function()
    local meta = require("lazy.core.config").spec.meta
    local plugin = meta and meta.plugins[name:match "[^/]+$"]
    local key = "local_disable_warned_" .. name:gsub("%W", "_")
    if plugin and #plugin._.frags <= 1 and not vim.g[key] then
      vim.g[key] = true
      vim.schedule(function() vim.notify("lua/local.lua: disable: unknown plugin " .. name, vim.log.levels.WARN) end)
    end
    return false
  end
end

for _, name in ipairs(settings.disable) do
  table.insert(specs, { name, enabled = disabled(name) })
end
vim.list_extend(specs, settings.extra)

return specs
