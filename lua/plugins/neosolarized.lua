---@type LazySpec
return {
  "Tsuzat/NeoSolarized.nvim",
  name = "NeoSolarized",
  lazy = true,
  opts = {
    style = require("settings").background,
    transparent = false,
    terminal_colors = true,
    enable_italics = true,
    styles = {
      comments = { italic = true },
      keywords = { italic = true },
      functions = { bold = true },
      variables = {},
      string = { italic = true },
      underline = true,
      undercurl = true,
    },
    on_highlights = function(highlights, colors)
      highlights.DapUIVariable = { fg = colors.yellow }
      highlights.DapUIScope = { fg = colors.fg1, bold = true }
      highlights.DapUIType = { fg = colors.blue }
      highlights.DapUIValue = { fg = colors.red }
      highlights.DapUIModifiedValue = { fg = colors.yellow, bold = true }
      highlights.DapUIDecoration = { fg = colors.fg1 }
      highlights.DapUIThread = { fg = colors.fg1 }
      highlights.DapUIStoppedThread = { fg = colors.fg2 }
      highlights.DapUIFrameName = { fg = colors.fg0 }
      highlights.DapUISource = { fg = colors.yellow }
      highlights.DapUILineNumber = { fg = colors.fg1 }
      highlights.DapUIFloatBorder = { fg = colors.fg1 }
      highlights.DapUIWatchesEmpty = { fg = colors.red }
      highlights.DapUIWatchesValue = { fg = colors.orange }
      highlights.DapUIWatchesError = { fg = colors.red }
      highlights.DapUIBreakpointsPath = { fg = colors.yellow, bold = true }
      highlights.DapUIBreakpointsInfo = { fg = colors.purple }
      highlights.DapUIBreakpointsCurrentLine = { fg = colors.yellow, bold = true }
      highlights.DapUIBreakpointsLine = { fg = colors.fg1, bold = true }
      highlights.DapUIBreakpointsDisabledLine = { fg = colors.fg1 }
      highlights.DapUIPlayPause = { fg = colors.green }
      highlights.DapUIStop = { fg = colors.red }
      highlights.DapUIRestart = { fg = colors.yellow }
      highlights.DapUIStepOver = { fg = colors.blue }
      highlights.DapUIStepInto = { fg = colors.blue }
      highlights.DapUIStepBack = { fg = colors.blue }
      highlights.DapUIStepOut = { fg = colors.blue }
    end,
  },
}
