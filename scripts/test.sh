#!/bin/bash
# Keep fixtures available for inspection. Only child processes see this HOME.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
echo "Fixtures in $tmp"
for script in "$root"/scripts/*.sh; do bash -n "$script"; done
for profile in work personal legacy; do
  (
    export HOME="$tmp/$profile home"
    mkdir -p "$HOME"
    cd "$HOME"
    cm() { env -i PATH="$PATH" HOME="$HOME" chezmoi -S "$root" "$@"; }
    if [[ $profile != legacy ]]; then
      cm init --promptChoice "Profile=$profile"
    fi
    cm apply
    cm apply
    changes=$(cm status)
    [[ -z $changes && ! -e README.md && ! -e packages && ! -e docs && ! -e scripts ]]
    zsh -fn .zshrc
    for mode in -ic -lic; do
      # shellcheck disable=SC2016
      env -i PATH=/usr/bin:/bin HOME="$HOME" TERM=xterm-256color zsh "$mode" 'alias lg >/dev/null && [[ $EDITOR == nvim ]]' </dev/null
    done
    lock=.config/nvim/lazy-lock.json
    jq -e 'has("LazyVim")' "$lock" >/dev/null
    if [[ $profile == personal ]]; then
      [[ -d .config/zk && -f .config/nvim/lua/plugins/parrot.lua ]]
      jq -e 'has("leetcode.nvim")' "$lock" >/dev/null
    else
      [[ ! -e .config/zk && ! -e .config/nvim/lua/plugins/parrot.lua && ! -e .config/nvim/lua/plugins/leetcode.lua ]]
      if grep -Eq 'ZK_NOTEBOOK|GITHUB_USERNAME|NVM_DIR|[.]bun/|Zettelkasten|parrot.nvim|leetcode.nvim' .zshrc "$lock"; then exit 1; fi
    fi
    [[ $(git config --global --get user.useConfigOnly) == true ]]
    if git config --global --get-regexp '^user\.(name|email)$' >/dev/null; then exit 1; fi
    [[ $(git ls-remote --get-url https://github.com/cyprusad/dotfiles.git) == https://github.com/cyprusad/dotfiles.git ]]
    git config --file .gitconfig.local user.email fixture@example.invalid
    [[ $(git config --global --get user.email) == fixture@example.invalid ]]
    linux=$(cm --override-data '{"chezmoi":{"os":"linux"}}' managed)
    [[ $linux != *rex/init.lua* && $linux == *nvim/init.lua* ]]
    [[ $linux != *.zshrc* ]]
    if [[ $profile == personal ]]; then
      [[ $linux == *hyprland.lua* ]]
    else
      [[ $linux != *hyprland.lua* ]]
    fi
    cm --override-data '{"chezmoi":{"os":"linux"}}' cat "$HOME/$lock" | jq -e 'has("aether.nvim") and (has("claude-code.nvim") | not)' >/dev/null
    [[ ! -d .config/voxtype && ! -d .config/hypr ]]
    echo "PASS $profile"
  )
done
