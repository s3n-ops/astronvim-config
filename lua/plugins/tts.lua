-- Read the visual selection aloud with speech-dispatcher (spd-say).

if not require("settings").on "tts" or vim.fn.executable "spd-say" == 0 then return {} end

local function speak_selection()
  local saved = vim.fn.getreg '"'
  vim.cmd "normal! y"
  local text = vim.fn.getreg '"'
  vim.fn.setreg('"', saved)
  -- A period on blank lines makes the speech engine pause there.
  text = text:gsub("\n%s*\n", ".\n")
  -- Passed as an argument list, without a shell, so quotes need no escaping.
  vim.fn.jobstart { "spd-say", "--rate", "+25", "--", text }
end

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    mappings = {
      v = {
        ["<Leader>ts"] = { speak_selection, desc = "Speak selected text" },
      },
      n = {
        ["<Leader>tc"] = { function() vim.fn.jobstart { "spd-say", "-C" } end, desc = "Cancel speech" },
      },
    },
  },
}
