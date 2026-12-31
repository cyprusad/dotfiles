#!/bin/bash
# Offline. Never source the user's shell, run agents or print config values.
set -u
cd "$HOME" || exit 1
result=0
report() {
  printf '%-5s %s\n' "$1" "$2"
  if [[ $1 == FAIL ]]; then result=1; fi
}
check() {
  local severity=$1 label=$2
  shift 2
  if "$@" >/dev/null 2>&1; then report PASS "$label"; else report "$severity" "$label"; fi
}
mac=false
if [[ $(uname -s) == Darwin ]]; then
  mac=true
  case $(uname -m) in
    arm64) prefix=/opt/homebrew ;;
    x86_64) prefix=/usr/local ;;
    *) report FAIL "Unsupported Mac architecture"; exit 1 ;;
  esac
  report PASS "macOS $(sw_vers -productVersion) $(uname -m)"
  export PATH="$PATH:$prefix/bin:$HOME/.local/bin"
  check FAIL Homebrew test -x "$prefix/bin/brew"
  check FAIL "Developer tools" xcrun --find clang
else
  report SKIP "macOS, Homebrew and desktop checks"
fi
for cmd in chezmoi git git-lfs gh lazygit nvim tree-sitter rg fd fzf bat direnv jq zsh; do
  check FAIL "$cmd" command -v "$cmd"
done
profile=$(chezmoi execute-template '{{ get . "profile" }}' 2>/dev/null)
case "$profile" in
  personal|work) report PASS "Profile $profile" ;;
  *) report FAIL "Set profile in chezmoi config" ;;
esac
check FAIL "Oh My Zsh" test -s "$HOME/.oh-my-zsh/oh-my-zsh.sh"
check FAIL "Zsh syntax" zsh -fn "$HOME/.zshrc"
nvimdir="$HOME/.config/nvim"
for file in init.lua lua/config/lazy.lua lazyvim.json lazy-lock.json; do
  check FAIL "LazyVim $file" test -s "$nvimdir/$file"
done
check WARN "LazyVim downloaded" test -d "$HOME/.local/share/nvim/lazy/LazyVim"
check FAIL "Git preferences" grep -Fxq true <(git config --global --bool user.useConfigOnly 2>/dev/null)
for field in name email; do
  if [[ -n $(git config --global --get "user.$field" 2>/dev/null) ]]; then
    report PASS "Git author $field present (verify account manually)"
  else
    report WARN "Set Git author $field in ~/.gitconfig.local"
  fi
done
if $mac; then
  apps="$HOME/Applications"
  for app in Ghostty Rex; do
    if [[ -d /Applications/$app.app || -d $apps/$app.app ]]; then
      report PASS "$app"
    else
      report WARN "Install $app"
    fi
  done
  check WARN "0xProto Nerd Font" test -f "$HOME/Library/Fonts/0xProtoNerdFontMono-Regular.ttf"
  check FAIL "Ghostty config" test -s "$HOME/.config/ghostty/config"
  check FAIL "Rex bindings" test -s "$HOME/.config/rex/init.lua"
  if command -v rex >/dev/null; then
    check WARN "Rex config" rex config check
  else
    report WARN "Check Rex CLI inside Rex"
  fi
fi
if [[ $profile == work ]]; then
  for file in .config/zk .config/nvim/lua/plugins/{claude-code,parrot,leetcode}.lua; do
    if [[ -e $file ]]; then report FAIL "Review personal file $file"; fi
  done
  for file in .zshrc .gitconfig .config/rex/init.lua; do
    if [[ -f $file ]] && ! chezmoi cat "$HOME/$file" 2>/dev/null | cmp -s - "$HOME/$file"; then
      report WARN "Review $file against work template"
    fi
  done
  if [[ -n ${REX_CONFIG:-} || -n ${REX_SERVER:-} ]]; then report WARN "Review Rex overrides"; fi
  report SKIP "Verify local overrides, identities and Rex hosts manually"
fi
for cmd in uv bun mmdc; do check WARN "Optional $cmd" command -v "$cmd"; done
check WARN "Optional Try" test -r "$HOME/.local/try.rb"
report SKIP "Authentication and network checks"
exit "$result"
