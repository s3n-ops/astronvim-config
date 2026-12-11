-- Inside Zellij, <C-h/j/k/l> move across Neovim splits and Zellij panes.
-- Outside Zellij the AstroNvim mappings (smart-splits) stay in place.

if not (vim.env.ZELLIJ and require("settings").on "zellij") then return {} end

---@type LazySpec
return {
  {
    "swaits/zellij-nav.nvim",
    cmd = { "ZellijNavigateLeft", "ZellijNavigateDown", "ZellijNavigateUp", "ZellijNavigateRight" },
    opts = {},
  },
  {
    "AstroNvim/astrocore",
    ---@param opts AstroCoreOpts
    opts = function(_, opts)
      local maps = opts.mappings
      maps.n["<C-H>"] = { "<Cmd>ZellijNavigateLeft<CR>", desc = "Move to left split or pane" }
      maps.n["<C-J>"] = { "<Cmd>ZellijNavigateDown<CR>", desc = "Move to below split or pane" }
      maps.n["<C-K>"] = { "<Cmd>ZellijNavigateUp<CR>", desc = "Move to above split or pane" }
      maps.n["<C-L>"] = { "<Cmd>ZellijNavigateRight<CR>", desc = "Move to right split or pane" }
    end,
  },
}
