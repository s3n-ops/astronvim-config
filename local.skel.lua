-- Machine-local settings. Template, kept in the repository.
--
-- `just install` copies it to lua/local.lua when that file is missing and
-- never overwrites it. lua/local.lua is ignored by git.
--
-- Name only what differs from the defaults in lua/settings.lua.

return {
  -- colorscheme = "astrodark",
  -- background = "dark",
  -- icons = false,

  -- languages = { rust = false, nushell = false },

  -- Behind a proxy or where only approved binaries may run:
  -- mason_install = false,

  -- Optional modules:
  -- features = {
  --   tts = false,
  --   zellij = false,
  -- },

  -- Steps of `just upgrade` after `git pull`:
  -- upgrade = { plugins = true, tools = false },

  -- Turn plugins off, by "owner/repo":
  -- disable = { "folke/zen-mode.nvim" },

  -- Plugins for this machine only:
  -- extra = { { "tpope/vim-fugitive", cmd = "Git" } },
}
