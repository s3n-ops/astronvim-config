-- Mason installs the tools the language packs ask for.
--
-- nvim-treesitter builds parsers with the tree-sitter CLI, which AstroNvim
-- does not install. Mason provides it unless one is on PATH already.
--
-- With `mason_install = false` Mason installs nothing on its own. The packs
-- still add their tools to the install lists, so the lists are emptied here,
-- after lua/community.lua. Mason itself stays available for :Mason.

if require("settings").mason_install then
  ---@type LazySpec
  return {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    optional = true,
    opts = function(_, opts)
      if vim.fn.executable "tree-sitter" == 0 then
        opts.ensure_installed = require("astrocore").list_insert_unique(opts.ensure_installed, { "tree-sitter-cli" })
      end
    end,
  }
end

local function clear(_, opts) opts.ensure_installed = {} end

---@type LazySpec
return {
  { "WhoIsSethDaniel/mason-tool-installer.nvim", optional = true, opts = clear },
  { "mason-org/mason-lspconfig.nvim", optional = true, opts = clear },
  { "jay-babu/mason-null-ls.nvim", optional = true, opts = clear },
  { "jay-babu/mason-nvim-dap.nvim", optional = true, opts = clear },
}
