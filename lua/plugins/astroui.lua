---@type LazySpec
return {
  "AstroNvim/astroui",
  ---@type AstroUIOpts
  opts = {
    -- AstroUI falls back to its default theme when this one cannot be loaded.
    colorscheme = require("settings").colorscheme,
  },
}
