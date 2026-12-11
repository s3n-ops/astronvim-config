return {
  "MeanderingProgrammer/render-markdown.nvim",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
  },
  opts = {
    heading = {
      enabled = true,
      sign = true,
      backgrounds = {
        "RenderMarkdownH1BgSubtle",
        "RenderMarkdownH2BgSubtle",
        "RenderMarkdownH3BgSubtle",
        "RenderMarkdownH4BgSubtle",
        "RenderMarkdownH5BgSubtle",
        "RenderMarkdownH6BgSubtle",
      },
    },
    code = {
      sign = true,
      width = "block",
    },
  },
  config = function(_, opts)
    require("render-markdown").setup(opts)

    local apply_custom_highlights = function()
      -- Define subtle tinted backgrounds based on Solarized accent colors
      vim.api.nvim_set_hl(0, "RenderMarkdownH1BgSubtle", { bg = "#f5e6de", fg = "#cb4b16" }) -- Pale Orange
      vim.api.nvim_set_hl(0, "RenderMarkdownH2BgSubtle", { bg = "#f4ebd3", fg = "#b58900" }) -- Pale Yellow
      vim.api.nvim_set_hl(0, "RenderMarkdownH3BgSubtle", { bg = "#e3edf5", fg = "#268bd2" }) -- Pale Blue
      vim.api.nvim_set_hl(0, "RenderMarkdownH4BgSubtle", { bg = "#e1f0ee", fg = "#2aa198" }) -- Pale Cyan
      vim.api.nvim_set_hl(0, "RenderMarkdownH5BgSubtle", { bg = "#eef0d5", fg = "#859900" }) -- Pale Green
      vim.api.nvim_set_hl(0, "RenderMarkdownH6BgSubtle", { bg = "#f4e1eb", fg = "#d33682" }) -- Pale Magenta
    end

    -- Apply highlights immediately
    apply_custom_highlights()

    -- Re-apply highlights whenever the colorscheme is loaded to prevent overrides
    vim.api.nvim_create_autocmd("ColorScheme", {
      pattern = "*",
      callback = apply_custom_highlights,
    })
  end,
}
