#!/bin/bash
set -euo pipefail
fail() { echo "STOP  $*" >&2; exit 1; }
profile=${1:-}
case "$profile" in work|personal) ;; *) fail "Usage: $0 work|personal [--plan]" ;; esac
[[ $# -le 2 && ( $# == 1 || $2 == --plan ) ]] || fail "Expected --plan"
[[ $(uname -s) == Darwin ]] || fail "macOS only"
case $(uname -m) in
  arm64) prefix=/opt/homebrew ;;
  x86_64) prefix=/usr/local ;;
  *) fail "Unsupported architecture" ;;
esac
repo="$HOME/.local/share/chezmoi"
url=https://github.com/cyprusad/dotfiles.git
echo "$profile on $(uname -m), Homebrew at $prefix"
echo "Use $repo, install packages/Brewfile, clone missing Oh My Zsh, preview, ask before apply."
if [[ $profile == personal ]]; then echo "Also install packages/Brewfile.personal"; fi
if [[ ${2:-} == --plan ]]; then exit 0; fi

xcode-select -p >/dev/null 2>&1 || fail "Run xcode-select --install first"
xcrun --find clang >/dev/null 2>&1 || fail "Install approved Command Line Tools with xcode-select --install"
[[ -x $prefix/bin/brew ]] || fail "Install approved Homebrew first (https://brew.sh/)"
shellenv=$("$prefix/bin/brew" shellenv bash)
eval "$shellenv"
export GIT_TERMINAL_PROMPT=0 HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1
unset HOMEBREW_BUNDLE_INSTALL_CLEANUP
if [[ ! -e $repo && ! -L $repo ]]; then
  git clone --depth=1 "$url" "$repo"
fi
cd "$repo" || fail "Check source directory"
[[ -d .git && -f packages/Brewfile && -f .chezmoi.toml.tmpl ]] || fail "Unexpected or incomplete checkout"
case $(git config --local --get remote.origin.url) in
  "$url"|git@github.com:cyprusad/dotfiles.git) ;;
  *) fail "Unexpected origin. Verify checkout manually." ;;
esac
changes=$(git status --porcelain --untracked-files=normal)
[[ -z $changes ]] || fail "Review local changes before provisioning"
command -v chezmoi >/dev/null || brew install chezmoi
[[ $(chezmoi source-path) == "$repo" ]] || fail "Check chezmoi source directory"
[[ $(chezmoi execute-template '{{ .chezmoi.destDir }}') == "$HOME" ]] || fail "Unexpected home"
config=$(chezmoi execute-template '{{ .chezmoi.configFile }}')
if [[ ! -e $config && ! -L $config ]]; then
  chezmoi init --promptChoice "Profile=$profile"
fi
[[ $(chezmoi execute-template '{{ get . "profile" }}') == "$profile" ]] || fail "Profile mismatch or missing. Review local chezmoi config."
if [[ $profile == personal && -f $HOME/.gitconfig ]] &&
   git config --file "$HOME/.gitconfig" --get-regexp '^user\.(email|name)$' >/dev/null; then
  for field in name email; do
    git config --file "$HOME/.gitconfig.local" --get "user.$field" >/dev/null 2>&1 || fail "Migrate Git identity first (README.md)"
  done
fi

brew bundle install --no-upgrade --file=packages/Brewfile
if [[ $profile == personal ]]; then
  brew bundle install --no-upgrade --file=packages/Brewfile.personal
fi
omz="$HOME/.oh-my-zsh"
if [[ ! -e $omz && ! -L $omz ]]; then
  git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$omz"
fi
[[ -r $omz/oh-my-zsh.sh ]] || fail "Existing Oh My Zsh directory incomplete"
# File names only. Content diffs can reveal local secrets.
chezmoi status
printf 'Apply this %s configuration? Type apply to continue: ' "$profile"
if ! read -r answer || [[ $answer != apply ]]; then echo "Configuration deferred"; exit 0; fi
chezmoi apply --less-interactive
echo "Finish Rex, Git identity, approved credentials, SSH/SSO, signing, gh and LazyVim per docs/work-mac-setup.md"
bash scripts/doctor.sh
