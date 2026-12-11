-- Language servers.
--
-- The language packs install their servers with Mason. A server that is
-- already on PATH is enabled as well, so the config still works where Mason
-- cannot download (proxy, `mason_install = false`). Enabling the same server
-- twice is harmless: both routes end in vim.lsp.enable().

local settings = require "settings"

-- lspconfig name -> executable, per language in settings.languages.
local system_servers = {
  ansible = { ansiblels = "ansible-language-server" },
  bash = { bashls = "bash-language-server" },
  docker = { dockerls = "docker-langserver", docker_compose_language_service = "docker-compose-langserver" },
  go = { gopls = "gopls" },
  helm = { helm_ls = "helm_ls" },
  json = { jsonls = "vscode-json-language-server" },
  just = { just = "just-lsp" },
  lua = { lua_ls = "lua-language-server" },
  markdown = { marksman = "marksman" },
  rust = { rust_analyzer = "rust-analyzer" },
  terraform = { terraformls = "terraform-ls" },
  toml = { taplo = "taplo" },
  yaml = { yamlls = "yaml-language-server" },
}

local function available_servers()
  local servers = {}
  for language, entries in pairs(system_servers) do
    if settings.languages[language] then
      for server, executable in pairs(entries) do
        if vim.fn.executable(executable) == 1 then table.insert(servers, server) end
      end
    end
  end
  table.sort(servers)
  return servers
end

-- Nushell resolves `use` paths through --include-path. In a project with
-- mod/ or lib/ next to the root marker those directories are passed on, so
-- the language server finds the project's own modules.
local function nushell_cmd(dispatchers, config)
  local cmd = { "nu", "--no-config-file", "--lsp" }
  local root = config.root_dir
  if root then
    local dirs = vim.tbl_filter(
      function(dir) return vim.fn.isdirectory(dir) == 1 end,
      { root .. "/mod", root .. "/lib" }
    )
    if #dirs > 0 then
      -- Nushell separates include paths with the record separator (0x1e).
      cmd = { "nu", "--include-path", table.concat(dirs, "\30"), "--no-config-file", "--lsp" }
    end
  end
  return vim.lsp.rpc.start(cmd, dispatchers, { cwd = root })
end

---@type LazySpec
return {
  "AstroNvim/astrolsp",
  ---@param opts AstroLSPOpts
  opts = function(_, opts)
    opts.servers = require("astrocore").list_insert_unique(opts.servers, available_servers())

    opts.formatting = opts.formatting or {}
    -- yamlls reformats Kubernetes manifests and Ansible playbooks in ways the
    -- linters reject.
    opts.formatting.disabled = require("astrocore").list_insert_unique(opts.formatting.disabled, { "yamlls" })

    -- ansible-vim, from the ansible pack, sets the filetype `ansible` under
    -- Neovim since April 2026. ansiblels only listens to `yaml.ansible`.
    if settings.languages.ansible then
      opts.config = require("astrocore").extend_tbl(opts.config or {}, {
        ansiblels = { filetypes = { "yaml.ansible", "ansible" } },
      })
    end

    if settings.languages.nushell and vim.fn.executable "nu" == 1 then
      opts.config = require("astrocore").extend_tbl(opts.config or {}, {
        nushell = {
          cmd = nushell_cmd,
          root_markers = { "mod", "lib", "bin", "conf", ".git" },
        },
      })
    end
  end,
}
