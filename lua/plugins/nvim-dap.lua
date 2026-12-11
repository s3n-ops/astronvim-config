-- Rust: launch the package's debug binary with codelldb. Added on top of the
-- AstroNvim setup, which configures signs, UI and the Mason adapters.

local function rust_program()
  local dap = require "dap"
  local result = vim.system({ "cargo", "metadata", "--no-deps", "--format-version", "1" }, { text = true }):wait()
  if result.code ~= 0 then
    vim.notify("cargo metadata failed: " .. (result.stderr or ""), vim.log.levels.ERROR)
    return dap.ABORT
  end
  local ok, metadata = pcall(vim.json.decode, result.stdout)
  if not ok or not metadata.packages or not metadata.packages[1] then
    vim.notify("cargo metadata: no package found", vim.log.levels.ERROR)
    return dap.ABORT
  end
  return metadata.target_directory .. "/debug/" .. metadata.packages[1].name
end

---@type LazySpec
return {
  "mfussenegger/nvim-dap",
  optional = true,
  config = function(plugin, opts)
    require "astronvim.plugins.configs.nvim-dap"(plugin, opts)

    if vim.fn.executable "cargo" == 1 then
      local dap = require "dap"
      dap.configurations.rust = dap.configurations.rust or {}
      table.insert(dap.configurations.rust, {
        name = "Launch package binary (codelldb)",
        type = "codelldb",
        request = "launch",
        program = rust_program,
        cwd = "${workspaceFolder}",
        stopOnEntry = false,
        args = {},
      })
    end
  end,
}
