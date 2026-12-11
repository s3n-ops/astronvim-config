-- AstroCommunity language packs, selected in lua/settings.lua.
-- Imported in lazy_setup.lua before lua/plugins/, so the files there can
-- adjust what the packs set up.

local languages = require("settings").languages

---@type LazySpec
local spec = { "AstroNvim/astrocommunity" }

-- Sorted, so the import order does not depend on table iteration.
local names = vim.tbl_keys(languages)
table.sort(names)
for _, name in ipairs(names) do
  if languages[name] then table.insert(spec, { import = "astrocommunity.pack." .. name }) end
end

return spec
