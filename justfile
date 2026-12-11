set shell := ["bash", "-euo", "pipefail", "-c"]

# Config name. `nvim` replaces ~/.config/nvim; any other name installs side
# by side and starts with `NVIM_APPNAME=<name> nvim`.
appname := env_var_or_default("NVIM_APPNAME", "nvim")
config_home := env_var_or_default("XDG_CONFIG_HOME", env_var("HOME") / ".config")
data_home := env_var_or_default("XDG_DATA_HOME", env_var("HOME") / ".local/share")
target := config_home / appname

# Installs the parsers AstroNvim and the language packs ask for and waits for
# them, up to ten minutes. A parser already being built is waited for.
ts_wait := "lua local ok, ts = pcall(require, 'nvim-treesitter') if ok then ts.install(require('astrocore').config.treesitter.ensure_installed or {}, { summary = true }):wait(600000) end"

_default:
    @just --list --unsorted

# Link this clone as the Neovim config, create lua/local.lua and install the plugins.
install:
    #!/usr/bin/env bash
    set -euo pipefail
    repo="$(pwd -P)"
    target="{{ target }}"

    command -v nvim >/dev/null || { echo "nvim not found. Install Neovim 0.12 or newer first." >&2; exit 1; }
    command -v git >/dev/null || { echo "git not found." >&2; exit 1; }

    if [[ -L "$target" && "$(readlink -f "$target")" == "$repo" ]]; then
        echo "  kept          $target -> $repo"
    elif [[ -e "$target" || -L "$target" ]]; then
        echo "Refusing to replace $target: it exists and is not this clone." >&2
        echo "Back it up and remove it, or install side by side:" >&2
        echo "  NVIM_APPNAME=astronvim-config just install" >&2
        exit 1
    else
        mkdir -p "$(dirname "$target")"
        ln -s "$repo" "$target"
        echo "  linked        $target -> $repo"
    fi

    if [[ -e lua/local.lua ]]; then
        echo "  kept          lua/local.lua"
    else
        cp local.skel.lua lua/local.lua
        echo "  created       lua/local.lua (from local.skel.lua)"
    fi

    # The first start installs AstroNvim, the plugin versions it pins, and
    # the plugins of this config. AstroNvim then builds the treesitter
    # parsers in the background; quitting at once would cut them off.
    echo "Installing plugins ..."
    NVIM_APPNAME="{{ appname }}" nvim --headless "+{{ ts_wait }}" +qa
    # Mason downloads from GitHub. A blocked download must not fail the
    # install: the editor works without the tool, `just doctor` names it.
    echo "Installing language tools with Mason ..."
    NVIM_APPNAME="{{ appname }}" nvim --headless "+MasonToolsInstallSync" +qa \
        || echo "Some Mason tools failed. Run 'just doctor' and see :Mason." >&2
    # Mason may have just brought the tree-sitter CLI the parsers need.
    echo "Installing treesitter parsers ..."
    NVIM_APPNAME="{{ appname }}" nvim --headless "+{{ ts_wait }}" +qa
    echo "Done. Start with: $([[ "{{ appname }}" == nvim ]] && echo nvim || echo "NVIM_APPNAME={{ appname }} nvim")"

# Update the plugins, within the versions AstroNvim pins.
update:
    NVIM_APPNAME="{{ appname }}" nvim --headless "+Lazy! update" +qa

# GitHub signs the squash merges on main with its web-flow key. Every new
# commit must carry a valid signature by that key, checked in a throwaway
# keyring, before anything is merged. The fingerprint is the one of the
# clone before the pull. If GitHub changes its key, pull once by hand after
# the pull request that changes it here.
github_signer := "968479A1AFF927E37D1A566BB5690EEEBB952194"

# The merge is fast-forward only and stops instead of merging local changes.
# just read this file before the pull, so the steps run from the pulled
# file: a change to them takes effect in the same run.
# Pull commits signed by GitHub, then update plugins and tools.
upgrade:
    #!/usr/bin/env bash
    set -euo pipefail
    cd '{{ justfile_directory() }}'
    command -v gpg >/dev/null || { echo "gpg not found. It checks the signatures of pulled commits." >&2; exit 1; }
    git fetch --quiet
    new="$(git rev-list --reverse HEAD..@{upstream})"
    if [[ -n "$new" ]]; then
        gnupg="$(mktemp -d)"
        cleanup() { GNUPGHOME="$gnupg" gpgconf --kill all 2>/dev/null || true; rm -rf "$gnupg"; }
        trap cleanup EXIT
        curl -fsSL https://github.com/web-flow.gpg | GNUPGHOME="$gnupg" gpg --quiet --import 2>/dev/null
        for commit in $new; do
            if ! GNUPGHOME="$gnupg" git verify-commit --raw "$commit" 2>&1 \
                | grep -q '^\[GNUPG:\] VALIDSIG .* {{ github_signer }}$'; then
                echo "Not signed by GitHub: $(git log -1 --format='%h %s' "$commit")" >&2
                echo "Nothing was merged." >&2
                exit 1
            fi
        done
        echo "$(wc -w <<<"$new") new commit(s), all signed by GitHub."
        cleanup
        trap - EXIT
    fi
    git merge --ff-only @{upstream}
    exec just --justfile '{{ justfile() }}' _upgrade-steps

# The steps are read from lua/settings.lua, which applies lua/local.lua with
# its checks; --clean keeps the plugins from loading for that.
_upgrade-steps:
    #!/usr/bin/env bash
    set -euo pipefail
    cd '{{ justfile_directory() }}'
    plugins=false tools=false
    while IFS='=' read -r key value; do
        case "$key=$value" in
            plugins=true | tools=true) printf -v "$key" true ;;
        esac
    done < <(NVIM_APPNAME="{{ appname }}" nvim --clean --headless --cmd 'set rtp^={{ justfile_directory() }}' \
        -c 'lua local s = require "settings"; for _, k in ipairs { "plugins", "tools" } do io.write(k, "=", tostring(s.upgrade[k] == true), "\n") end' \
        -c qa 2>/dev/null)
    if [[ "$plugins" == true ]]; then
        echo "Updating plugins ..."
        NVIM_APPNAME="{{ appname }}" nvim --headless "+Lazy! sync" "+{{ ts_wait }}" +qa
    fi
    if [[ "$tools" == true ]]; then
        # nvim leaves its last line open.
        printf '\nUpdating language tools with Mason ...\n'
        NVIM_APPNAME="{{ appname }}" nvim --headless "+MasonToolsUpdateSync" +qa \
            || echo "Some Mason tools failed. See :Mason." >&2
    fi
    printf '\n'
    echo "Done. Steps: plugins=$plugins tools=$tools"

# Show which required and optional tools are present. Reports, never fails on a missing language tool.
doctor:
    #!/usr/bin/env bash
    set -uo pipefail
    mason_bin="{{ data_home }}/{{ appname }}/mason/bin"
    missing_required=0

    where() {
        if command -v "$1" >/dev/null 2>&1; then echo "system"
        elif [[ -x "$mason_bin/$1" ]]; then echo "mason"
        else echo "-"; fi
    }
    row() { printf '  %-30s %s\n' "$1" "$2"; }

    echo "Required"
    if command -v nvim >/dev/null; then
        version="$(nvim --version | head -1)"
        if nvim --headless -c 'if has("nvim-0.12") | qa | else | cq | endif' 2>/dev/null; then
            row nvim "$version"
        else
            row nvim "$version (needs 0.12 or newer)"; missing_required=1
        fi
    else
        row nvim "-"; missing_required=1
    fi
    for tool in git curl tar unzip; do
        state="$(where "$tool")"; row "$tool" "$state"
        [[ "$state" == "-" ]] && missing_required=1
    done
    cc_found="-"
    for c in cc gcc clang; do command -v "$c" >/dev/null && { cc_found="$c"; break; }; done
    row "C compiler (treesitter)" "$cc_found"
    [[ "$cc_found" == "-" ]] && missing_required=1
    row tree-sitter "$(where tree-sitter)"

    echo "Recommended"
    for tool in rg fd lazygit; do row "$tool" "$(where "$tool")"; done

    echo "Languages (system = on PATH, mason = installed by Mason)"
    for tool in \
        ansible-language-server ansible-lint \
        bash-language-server shellcheck shfmt \
        docker-language-server hadolint \
        gopls goimports dlv golangci-lint \
        helm_ls \
        lua-language-server stylua selene \
        marksman \
        nu \
        rust-analyzer codelldb \
        terraform terraform-ls tflint \
        taplo \
        yaml-language-server; do
        row "$tool" "$(where "$tool")"
    done

    if [[ $missing_required -ne 0 ]]; then
        echo "A required tool is missing, see above." >&2
        exit 1
    fi

# Format check, lint, syntax check and secret scan. Runs in CI as the required status check.
check:
    #!/usr/bin/env bash
    set -euo pipefail
    mason_bin="{{ data_home }}/{{ appname }}/mason/bin"
    tool() {
        if command -v "$1" >/dev/null 2>&1; then command -v "$1"
        elif [[ -x "$mason_bin/$1" ]]; then echo "$mason_bin/$1"
        else echo "Missing: $1" >&2; return 1; fi
    }
    mapfile -t lua_files < <(git ls-files --cached --others --exclude-standard -- '*.lua')

    echo "stylua"
    "$(tool stylua)" --check "${lua_files[@]}"
    echo "selene"
    "$(tool selene)" --quiet "${lua_files[@]}"
    echo "luac"
    for f in "${lua_files[@]}"; do "$(tool luac)" -p "$f"; done
    echo "gitleaks"
    "$(tool gitleaks)" git --no-banner --redact .
    "$(tool gitleaks)" dir --no-banner --redact .
    echo "ok (${#lua_files[@]} Lua files)"

# Format the Lua files with stylua.
fmt:
    #!/usr/bin/env bash
    set -euo pipefail
    stylua="$(command -v stylua || echo "{{ data_home }}/{{ appname }}/mason/bin/stylua")"
    git ls-files --cached --others --exclude-standard -z -- '*.lua' | xargs -0 "$stylua"

# <dir>/local.lua, if present, becomes lua/local.lua. Plugins and Mason tools
# stay in <dir> between runs; delete <dir> for a cold start. Linux only.

# Clone <ref> into a bubblewrap sandbox with <dir>/home as home, then install and doctor.
staging dir ref="HEAD":
    #!/usr/bin/env bash
    set -euo pipefail
    home="$(realpath -m "{{ dir }}")/home"
    sha="$(git rev-parse --verify "{{ ref }}^{commit}")"
    mkdir -p "$home"
    rm -rf "$home/astronvim-config"
    git clone -q --no-local . "$home/astronvim-config"
    git -C "$home/astronvim-config" checkout -q "$sha"
    if [[ -f "{{ dir }}/local.lua" ]]; then cp "{{ dir }}/local.lua" "$home/astronvim-config/lua/local.lua"; fi
    echo "Staging $(git log -1 --format='%h %s' "$sha") in $home"
    just staging-run "{{ dir }}" 'just install && just doctor'

# Network stays on; the real home and the session bus are out of reach.

# Run a command in the staging sandbox of <dir>, by default nvim.
staging-run dir +cmd="nvim":
    #!/usr/bin/env bash
    set -euo pipefail
    command -v bwrap >/dev/null || { echo "bwrap not found." >&2; exit 1; }
    home="$(realpath -m "{{ dir }}")/home"
    [[ -d "$home/astronvim-config" ]] || { echo "No staging in {{ dir }}. Run: just staging {{ dir }}" >&2; exit 1; }
    args=(
        --ro-bind /usr /usr --ro-bind /etc /etc --ro-bind-try /opt /opt
        --symlink usr/bin /bin --symlink usr/bin /sbin --symlink usr/lib /lib --symlink usr/lib /lib64
        --ro-bind-try /run/systemd/resolve /run/systemd/resolve
        --dev /dev --proc /proc --tmpfs /tmp
        --bind "$home" "$HOME" --chdir "$HOME/astronvim-config"
        --unshare-all --share-net --hostname staging --die-with-parent
        --clearenv --setenv HOME "$HOME" --setenv USER "$USER"
        --setenv PATH /usr/local/bin:/usr/bin --setenv TERM "${TERM:-xterm-256color}"
        --setenv LANG "${LANG:-C.UTF-8}" --setenv COLORTERM "${COLORTERM:-}"
    )
    exec bwrap "${args[@]}" bash -c {{ quote(cmd) }}

# Cold start with throwaway directories, as on a new machine. Downloads all plugins.
smoke:
    #!/usr/bin/env bash
    set -euo pipefail
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    mkdir -p "$tmp/config"
    git ls-files --cached --others --exclude-standard -z | rsync -a --from0 --files-from=- ./ "$tmp/config/smoke/"
    export XDG_CONFIG_HOME="$tmp/config" XDG_DATA_HOME="$tmp/share" XDG_STATE_HOME="$tmp/state" XDG_CACHE_HOME="$tmp/cache"
    export NVIM_APPNAME=smoke
    nvim --headless "+{{ ts_wait }}" +qa
    # Starts once more with the plugins in place and fails on any error message.
    out="$(nvim --headless +'lua vim.defer_fn(function() vim.cmd "qa" end, 3000)' 2>&1)"
    if grep -qiE 'error|E[0-9]+:' <<<"$out"; then
        echo "$out" >&2
        exit 1
    fi
    echo "ok"
