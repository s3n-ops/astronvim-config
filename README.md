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
  features = { tts = false, zellij = false },
  disable = { "folke/zen-mode.nvim" }, -- any plugin, AstroNvim's included
  extra = { { "tpope/vim-fugitive", cmd = "Git" } }, -- this machine only
}
```

## Upgrade

From any directory, through the link that `just install` made:

```sh
just -f ~/.config/nvim/justfile upgrade
```

It fetches the clone's branch and merges only if every new commit carries a
valid signature by GitHub's web-flow key, which signs the squash merges on
`main`; this needs `gpg`. Otherwise, or if the merge cannot fast-forward, it
stops before anything changes. Then it runs the steps switched on in
`lua/local.lua`, all on by default:

```lua
return {
  upgrade = { plugins = true, tools = false },
}
```

`plugins` installs, removes and updates plugins within AstroNvim's pins,
and `tools` updates the Mason tools.

## Recipes

| Recipe | What it does |
|---|---|
| `just install` | Link the config, create `lua/local.lua`, install plugins and tools |
| `just doctor` | List required, recommended and language tools |
| `just upgrade` | Pull signed commits, then update plugins and tools |
| `just update` | Update plugins within the versions AstroNvim pins |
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
