# astronvim-config

Personal [AstroNvim](https://astronvim.com) v7 configuration, maintained by
[s3n-ops](https://github.com/s3n-ops). Set up for DevOps work: Kubernetes
manifests and Helm charts, Terraform, Ansible, Go, Bash and Nushell.

It is tolerant of missing tools. A language server that cannot be installed
leaves that language without it; the editor still starts. `just doctor`
shows what is there and what is missing.

## Quick start on a new machine

1. Install the prerequisites. Neovim 0.12 or newer, git, a C compiler, curl,
   tar and unzip are required. `just`, ripgrep, fd and lazygit are
   recommended. A [Nerd Font](https://www.nerdfonts.com) in the terminal
   shows the icons.

   ```sh
   # openSUSE Tumbleweed
   sudo zypper install neovim git gcc make curl tar unzip ripgrep fd just lazygit
   # Omarchy and Arch
   sudo pacman -S --needed neovim git base-devel curl tar unzip ripgrep fd just lazygit
   # Debian or Ubuntu. Their nvim package is often older than 0.12;
   # take it from the Neovim releases page then.
   sudo apt install git build-essential curl tar unzip ripgrep fd-find just
   # macOS
   brew install neovim git just ripgrep fd lazygit
   ```

2. Clone the repository.

   ```sh
   git clone https://github.com/s3n-ops/astronvim-config.git ~/.local/src/astronvim-config
   cd ~/.local/src/astronvim-config
   ```

3. Install. This links the clone to `~/.config/nvim`, creates
   `lua/local.lua` and installs the plugins. AstroNvim pins the versions of
   its own plugins.

   ```sh
   just install
   ```

   If `~/.config/nvim` already exists, `just install` stops and changes
   nothing. Install side by side instead:

   ```sh
   NVIM_APPNAME=astronvim-config just install
   NVIM_APPNAME=astronvim-config nvim
   ```

4. Check the result.

   ```sh
   just doctor
   ```

5. Start `nvim`. Treesitter parsers are built the first time a file type
   is opened.

### Without just

```sh
git clone https://github.com/s3n-ops/astronvim-config.git ~/.config/nvim
cp ~/.config/nvim/local.skel.lua ~/.config/nvim/lua/local.lua
nvim --headless +qa
nvim
```

## Machine-local settings

`lua/local.lua` overrides the defaults in `lua/settings.lua` and is ignored
by git. Name only what differs:

```lua
return {
  colorscheme = "astrodark",
  languages = { rust = false },
  -- Behind a proxy that blocks GitHub downloads, or where only approved
  -- binaries may run. Tools on PATH are used either way.
  mason_install = false,
}
```

Optional parts are switched in the same file:

```lua
return {
  features = { ai = { enabled = true }, tts = false },
  disable = { "folke/zen-mode.nvim" }, -- any plugin, AstroNvim's included
  extra = { { "tpope/vim-fugitive", cmd = "Git" } }, -- this machine only
}
```

The AI assistant ([CodeCompanion](https://github.com/olimorris/codecompanion.nvim)
over ACP) is off by default. The default adapter `claude_code` needs
[claude-agent-acp](https://github.com/agentclientprotocol/claude-agent-acp) on
`PATH` and `CLAUDE_CODE_OAUTH_TOKEN` from `claude setup-token`. Other
CodeCompanion ACP adapters work with `features.ai.adapter`, e.g. `codex`.

`just install-acp` installs claude-agent-acp with [pnpm](https://pnpm.io). It takes only
releases older than a week and runs no build scripts of dependencies, which
keeps out most supply chain attacks on fresh releases. npm has no such age
limit, and the standalone release archives carry no attestation to verify.

## Upgrade

From any directory, through the link that `just install` made:

```sh
just -f ~/.config/nvim/justfile upgrade
```

It runs `git pull --ff-only` in the clone and stops there if the pull cannot
fast-forward. Then it runs the steps switched on in `lua/local.lua`, all on
by default:

```lua
return {
  upgrade = { plugins = true, tools = true, acp = false },
}
```

`plugins` installs, removes and updates plugins within AstroNvim's pins,
`tools` updates the Mason tools, and `acp` runs `just install-acp` while
`features.ai` is on.

## Recipes

| Recipe | What it does |
|---|---|
| `just install` | Link the config, create `lua/local.lua`, install plugins and tools |
| `just doctor` | List required, recommended and language tools |
| `just upgrade` | `git pull`, then update plugins, tools and claude-agent-acp |
| `just update` | Update plugins within the versions AstroNvim pins |
| `just install-acp` | Optional: claude-agent-acp for the AI assistant, via pnpm |
| `just check` | stylua, selene, Lua syntax check, gitleaks |
| `just smoke` | Cold start in throwaway directories |
| `just staging <dir> [ref]` | Install a commit in a bubblewrap sandbox, see below |
| `just staging-run <dir> [cmd]` | Run nvim or a command in that sandbox |

## Staging

Before a change goes to the live config, `just staging` installs a commit as
on a new machine, on Linux with [bubblewrap](https://github.com/containers/bubblewrap):

```sh
just staging ~/nvim-staging          # clone HEAD, just install, just doctor
just staging ~/nvim-staging my-branch
just staging-run ~/nvim-staging      # start nvim in the sandbox
```

The sandbox sees `/usr`, `/etc` and `/opt` read-only, has network access and
uses `<dir>/home` as its home. The real home is out of reach, so tools in
`~/.local/bin` or `~/.cargo/bin` are missing there, as on a fresh machine.
A `<dir>/local.lua` is copied to `lua/local.lua` of the clone. Plugins and
Mason tools stay in `<dir>` between runs; delete `<dir>` for a cold start.

## Languages

Each language is an [AstroCommunity](https://github.com/AstroNvim/astrocommunity)
pack: ansible, bash, docker, go, helm, json, just, lua, markdown, nushell,
rust, terraform, toml and yaml (schemas from SchemaStore). Turn one off in
`lua/local.lua`.

For a Kubernetes manifest, name its schema in the first line:

```yaml
# yaml-language-server: $schema=https://raw.githubusercontent.com/yannh/kubernetes-json-schema/master/master-standalone-strict/deployment.json
```

## Contributing

This is a personal configuration. Pull requests follow
[GITHUB_RELEASE_POLICY.md](GITHUB_RELEASE_POLICY.md).

## AI Disclosure

Development was assisted by AI tools (Claude).

## License

MIT License. See [LICENSE](LICENSE) for details.
