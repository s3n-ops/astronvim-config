-- Mapping and command for lua/visual_shell.lua.

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    mappings = {
      x = {
        -- :<C-U> leaves visual mode first, so '< and '> are set.
        ["<Leader>!"] = {
          ":<C-U>lua require('visual_shell').run(false)<CR>",
          desc = "Replace selection with shell output",
          silent = true,
        },
      },
    },
    commands = {
      VisualShellReplace = {
        function(args)
          if args.range ~= 2 then
            vim.notify("Use it on a visual selection: :'<,'>VisualShellReplace", vim.log.levels.WARN)
            return
          end
          require("visual_shell").run(true)
        end,
        range = true,
        desc = "Pipe the selection through a shell command",
      },
    },
  },
}
