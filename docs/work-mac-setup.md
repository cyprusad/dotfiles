# Work Mac setup

## Before starting

Finish corporate enrollment, OS updates, VPN, proxy and developer access requirements. Confirm policy permits public dotfiles, Homebrew, terminal apps, direnv and editor downloads. Use a fresh work account and native Terminal. Keep company-managed files and security controls intact. Stop if policy requires an IT alternative. Never restore personal backups, browser sync, shell history, keychains, agent state or Rex preferences.

Check Apple developer tools. If missing, request them and wait for installation before continuing.

```sh
xcode-select -p || xcode-select --install
xcrun --find clang
uname -m
```

Use managed Homebrew where available. Otherwise use the approved macOS installer from [Homebrew](https://brew.sh/). If the official shell installer is approved and Homebrew is missing, its command is

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Follow company guidance for any installer privileges. Bootstrap expects /opt/homebrew on arm64 or /usr/local on Intel. Avoid Rosetta shells.

## Fetch, review and provision

Use these commands **after** the reviewed changes are available on the public default branch. The shallow clone limits history. If the checkout exists already, skip cloning and verify its origin and contents before using it.

```sh
git clone --depth=1 https://github.com/cyprusad/dotfiles.git "$HOME/.local/share/chezmoi"
cd "$HOME/.local/share/chezmoi"
bash scripts/bootstrap-mac.sh work --plan
less scripts/bootstrap-mac.sh packages/Brewfile
bash scripts/bootstrap-mac.sh work
```

Plan prints intent only. The real run checks Apple tools, loads Homebrew, installs missing chezmoi, initializes or verifies the explicit work profile, runs the shared bundle without blanket upgrades and clones missing Oh My Zsh. It uses the upstream default branch once. Updates are manual. No shell installer, login shell changes, agent hooks or automatic app launches.

Review the filenames in the preview. Type **apply** to authorize configuration or press Return to defer. Decline overwrites of corporate files. To inspect rendered content separately after deferring, open a fresh Zsh terminal and run

```sh
cd "$HOME/.local/share/chezmoi"
case "$(uname -m)" in
  arm64) eval "$(/opt/homebrew/bin/brew shellenv zsh)" ;;
  x86_64) eval "$(/usr/local/bin/brew shellenv zsh)" ;;
esac
chezmoi execute-template '{{ get . "profile" }}'
chezmoi status
chezmoi cat ~/.zshrc
chezmoi cat ~/.gitconfig
bash scripts/bootstrap-mac.sh work
```

Expect work. Keep any full `chezmoi diff` private because existing files can contain sensitive values. Open a new terminal after applying. Optional tools and unset identity may warn.

## Manual authentication checklist

1. Ask whether a password manager is provided or required.
2. Install and authenticate the approved manager manually. Use 1Password desktop or CLI only if permitted. Never import personal state.
3. Set the approved name and email with the commands below. Check for existing overrides first.
4. Obtain or create an approved work SSH key following IT instructions. Keep the private key local.
5. Register only the public key with the correct work GitHub account.
6. Authorize organization SSO if required.
7. Set up any required commit signing per company policy in local configuration.
8. Authenticate GitHub CLI manually using the approved host and protocol.
9. Verify the GitHub login and effective Git author privately, including inside your first work repository.

```sh
git config --file "$HOME/.gitconfig.local" user.name "YOUR APPROVED NAME"
git config --file "$HOME/.gitconfig.local" user.email "YOUR APPROVED EMAIL"
git var GIT_AUTHOR_IDENT
# For GitHub.com with HTTPS, if approved
gh auth login --hostname github.com --web --git-protocol https
gh api user --jq .login
```

Use real work values in place of the placeholders. Git authentication, commit identity and signing are independent. Git LFS filters are configured globally. Follow repository instructions for local hooks when needed.

## Terminals and editor

* Open Ghostty and check right Option as Alt, Ctrl-Shift-Enter splits, Cmd-H/J/K/L navigation and Ctrl-Shift-= balance. Font, colors, shell integration and clipboard use app defaults. Select 0xProto Nerd Font Mono in a local configuration if icons are missing. Check for overrides in macOS Application Support.
* Install the [official Rex Mac app](https://www.superlogical.com/rex/docs/installation) manually after approval (macOS 15+). Move it to Applications and open a **local** terminal. Do not add servers, import preferences or join personal networks. Inside Rex run `rex version` and `rex config check`. Expect seven bindings. Reopen Rex or run `rex config reload` on the local server after edits. Test Ctrl-Shift-Enter, backslash and minus for splits, Cmd-J/L for down/right, Ctrl-Shift-W for close and Ctrl-Shift-= for balance. [Rex supplies its CLI inside terminals](https://www.superlogical.com/rex/docs/automate/cli). Check REX_CONFIG and XDG_CONFIG_HOME if another file loads.
* Start `nvim` from an empty directory **only after approval for plugin downloads and builds**. First launch clones lazy.nvim and installs plugins. Use `:Lazy restore` to align installed versions with the lockfile, then restart. Check `:checkhealth`, `:Mason`, `:checkhealth vim.provider` and `:checkhealth nvim-treesitter`. Test `jk`, `;;`, clipboard and `<leader>gg` in a test repository. The shell alias is `lg`. Apple tools supply a compiler and make. The bundle includes [tree-sitter-cli](https://formulae.brew.sh/formula/tree-sitter-cli). Mason may need approved Node/Python environments before some servers install. Retry after project onboarding. Avoid external preview/share commands with confidential text. Review every .envrc or .env before direnv approval.
* Run `bash "$HOME/.local/share/chezmoi/scripts/doctor.sh"` inside Rex. FAIL returns nonzero. WARN and SKIP require review but do not block. Confirm work authentication manually, then follow company project setup.

## Optional agents

Obtain explicit approval for each tool, model, retention policy, hook and permission. Use the company installer and a fresh work account. For OpenCode, the reference machine uses Homebrew, so review `brew info opencode` before a separately approved install. Codex uses a standalone distribution locally. Leave Pi and Claude absent unless requested. Start with minimal permissions, no inherited instructions, MCP servers, histories, trust lists or remote execution. Review `rex skill status` and `rex skill setup --help` inside Rex only after approval. Setup may install a session hook as well as a skill. Bootstrap runs neither.

## Updates and recovery

From the source directory, inspect upstream changes before merging. Avoid automatic application.

```sh
cd "$HOME/.local/share/chezmoi"
git status --short
git fetch origin main
git diff --stat HEAD FETCH_HEAD
git diff HEAD FETCH_HEAD
# Only after review with a clean tree
git merge --ff-only FETCH_HEAD
chezmoi status
chezmoi apply --less-interactive
bash scripts/doctor.sh
```

Packages are separate. To check for missing dependencies and install them when approved run

```sh
brew bundle check --no-upgrade --verbose --file=packages/Brewfile
brew bundle install --no-upgrade --file=packages/Brewfile
```

Homebrew may upgrade prerequisites needed by a new package. For deliberate updates use `brew update`, `brew outdated`, then a targeted command such as `brew upgrade neovim`. For Oh My Zsh review `git -C ~/.oh-my-zsh status`, the upstream and incoming commits, then `git -C ~/.oh-my-zsh pull --ff-only`. No bundle cleanup or bulk upgrades are needed.

* After interruption, resolve the first error, then repeat the work bootstrap from the existing checkout. It preserves existing repositories. Inspect partial clones, dirty trees and existing Oh My Zsh folders manually. Never force-reset local changes.
* For package errors check `brew doctor`, `brew info PACKAGE`, disk space, managed app locations and approved network access. Ask IT about blocked downloads or conflicting casks. Do not bypass restrictions.
* If profile verification fails, inspect `chezmoi source-path` and the active local config. For a fresh work account with existing custom TOML add `profile = "work"` under `[data]` without replacing other settings. Never switch a previously personal account in place.
* If a terminal fails, use `/bin/zsh -f`, check `zsh -n ~/.zshrc`, review local overrides and restore any affected file from your local backup. Missing optional tools never require copying files from another Mac.
