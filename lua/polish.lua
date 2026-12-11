-- Runs last in the setup process.

-- Scripts without an extension, such as bin/ wrappers, are detected as
-- Nushell by their shebang line.
vim.filetype.add {
  pattern = {
    [".*"] = {
      function(_, bufnr)
        local first = vim.api.nvim_buf_get_lines(bufnr, 0, 1, false)[1] or ""
        if first:match "^#!.*[/ ]nu%s*$" or first:match "^#!.*[/ ]nu%s" then return "nu" end
      end,
      { priority = -math.huge },
    },
  },
}
