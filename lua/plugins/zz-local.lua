-- Machine-local plugin changes from lua/local.lua: `disable` turns plugins
-- off, `extra` adds specs. Named zz- so lazy.nvim imports it last.

local settings = require "settings"

---@type LazySpec
local specs = {}

for _, name in ipairs(settings.disable) do
  table.insert(specs, { name, enabled = false })
end
vim.list_extend(specs, settings.extra)

-- A name missing from lazy-lock.json is usually a typo. The spec is read more
-- than once, the guard keeps it to one message.
if #settings.disable > 0 and not vim.g.local_disable_checked then
  vim.g.local_disable_checked = true
  local ok, lock = pcall(
    function() return vim.json.decode(table.concat(vim.fn.readfile(vim.fn.stdpath "config" .. "/lazy-lock.json"), "\n")) end
  )
  if ok and type(lock) == "table" then
    for _, name in ipairs(settings.disable) do
      if lock[name:match "[^/]+$"] == nil then
        vim.schedule(function() vim.notify("lua/local.lua: disable: unknown plugin " .. name, vim.log.levels.WARN) end)
      end
    end
  end
end

return specs
