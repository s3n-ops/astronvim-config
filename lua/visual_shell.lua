-- Replace the visual selection with the output of a shell command.
--
--   <Leader>! in visual mode   replace with the command's output
--   :'<,'>VisualShellReplace   pipe the selection through the command
--
-- Works on characterwise and linewise selections. Block selections are
-- refused: their columns differ per line and need a different edit.

local M = {}

local MAX_OUTPUT = 10000

-- The last visual selection as 0-based buffer positions plus its text.
local function last_selection(mode)
  local first, last = vim.fn.getpos "'<", vim.fn.getpos "'>"
  local srow, erow = first[2] - 1, last[2] - 1
  local last_line = vim.api.nvim_buf_get_lines(0, erow, erow + 1, false)[1] or ""
  local scol, ecol
  if mode == "V" then
    scol, ecol = 0, #last_line
  else
    scol = first[3] - 1
    -- '> points at the first byte of the last character. Multibyte
    -- characters need the rest of their bytes, and `$` gives a huge column.
    local tail = last_line:sub(last[3])
    ecol = math.min(#last_line, last[3] - 1 + #vim.fn.strcharpart(tail, 0, 1))
  end
  return {
    srow = srow,
    scol = scol,
    erow = erow,
    ecol = ecol,
    text = vim.fn.getregion(first, last, { type = mode }),
  }
end

---@param use_stdin boolean pass the selection to the command on stdin
function M.run(use_stdin)
  local mode = vim.fn.visualmode()
  if mode == "\22" then
    vim.notify("Block selections are not supported", vim.log.levels.WARN)
    return
  end

  local command = vim.fn.input(use_stdin and "Filter through: " or "Replace with output of: ")
  if command == "" then return end

  local sel = last_selection(mode)
  local stdin = use_stdin and table.concat(sel.text, "\n") or nil
  local output = vim.fn.system(vim.fn.expandcmd(command), stdin)

  if vim.v.shell_error ~= 0 then
    vim.notify(("Command failed (exit code %d): %s"):format(vim.v.shell_error, command), vim.log.levels.ERROR)
    return
  end
  if output == "" then
    vim.notify("Command produced no output: " .. command, vim.log.levels.WARN)
    return
  end
  if #output > MAX_OUTPUT then
    vim.notify("Command output too large (>10 KB): " .. command, vim.log.levels.ERROR)
    return
  end

  local lines = vim.split((output:gsub("\n$", "")), "\n", { plain = true })
  vim.api.nvim_buf_set_text(0, sel.srow, sel.scol, sel.erow, sel.ecol, lines)
end

return M
