# Dotfiles with chezmoi

**New company Mac** → [Work Mac setup](docs/work-mac-setup.md). Start with an approved, separate account. Never restore a personal home directory.

[Environment audit and tests](docs/environment-audit.md) · [chezmoi](https://www.chezmoi.io/)

## Choose a profile before applying

Rex is Mac-only. Linux keeps Bash, its own plugin pins and xdg-open. Personal Linux also gets the Omarchy desktop, audio and dictation files. Zsh and bootstrap select Homebrew by architecture. Local chezmoi data controls personal features independently of either. The source checkout is public and contains both profiles. Only rendered targets belong in HOME.

| Profile | Targets |
| --- | --- |
| work | Git behavior, Zsh, Ghostty, Rex on Mac, direnv and LazyVim |
| personal | Shared files plus zk, personal shell integrations, Parrot and LeetCode |
| Missing or unknown | Shared targets only. Bootstrap rejects a mismatch. |

Use separate accounts. Ignoring a file does **not** remove an earlier installation. Never convert a personal home into a work home by changing profile.

## Existing personal Mac or Linux machine

Before the first apply, preserve the existing author **on that machine only**. This example for the audited layout refuses to replace an existing local override. If one exists, review and merge identity manually. Keep any signing, credential or company settings local too.

```sh
(
  set -eu
  umask 077
  localfile="$HOME/.gitconfig.local"
  test ! -e "$localfile" && test ! -L "$localfile" || exit 1
  author=$(git config --file "$HOME/.gitconfig" user.name)
  email=$(git config --file "$HOME/.gitconfig" user.email)
  git config --file "$localfile" user.name "$author"
  git config --file "$localfile" user.email "$email"
)
```

After confirming both fields are present, on the audited machine with **no existing chezmoi config** run

```sh
chezmoi init --promptChoice Profile=personal
chezmoi status
chezmoi apply --less-interactive
```

If you already have a chezmoi config, preserve it and add `profile = "personal"` under `[data]` in the active TOML instead of regenerating it. Check with `chezmoi execute-template '{{ get . "profile" }}'`. Review prompts carefully. Unmanaged files such as tags, Finder metadata and notes are left alone. Git reads `~/.gitconfig.local` last in the global file. Repository config can still override it. Use `~/.zshrc.local` for local shell settings.

## Fresh personal Mac

Follow the same Apple tools and Homebrew prerequisites as the work guide. Then run

```sh
git clone --depth=1 https://github.com/cyprusad/dotfiles.git "$HOME/.local/share/chezmoi"
cd "$HOME/.local/share/chezmoi"
bash scripts/bootstrap-mac.sh personal --plan
bash scripts/bootstrap-mac.sh personal
```

Configure identity locally. Personal includes zk only beyond shared packages. Supply your own notebook, approved runtimes and optional tools. For [Try](https://github.com/tobi/try), review the upstream Ruby script and save it at `~/.local/try.rb` with a compatible Ruby available. Zsh loads its function on first use with `~/src/tries`. No installer edits the shell.

## Linux and Omarchy

No package hooks run. Keep distro packages, existing terminal defaults and clipboard providers. Install chezmoi via your distribution if needed. For a new desktop run `chezmoi init https://github.com/cyprusad/dotfiles.git`, choose the appropriate profile, inspect `chezmoi status`, then `chezmoi apply --less-interactive`. Existing machines should migrate first. For a server select shared settings and apply only desired targets, e.g. `chezmoi apply ~/.gitignore_global`. Linux excludes .zshrc. The Mac doctor expects the desktop toolset.

## Optional local review

With an approved Go toolchain, install or update [Nit](https://github.com/msuozzo/nit) from upstream:

```sh
mkdir -p "$HOME/.local/bin"
GOBIN="$HOME/.local/bin" go install github.com/msuozzo/nit@latest
```

Ensure ~/.local/bin is on PATH. Restart Neovim and press `Space gn` for a floating review at the project root, or run `nit` in the repo. Press `?` for help and `q` to quit. Inline comments can edit files. No agent integration is configured.

## Maintenance

From the source directory, run `bash scripts/test.sh` for isolated rendering tests. See [updates and recovery](docs/work-mac-setup.md#updates-and-recovery) for the package and config commands. To add a tool, verify its name with `brew info` or `brew info --cask`, add a direct dependency to the appropriate manifest, guard optional shell use and update doctor and tests. Keep project runtimes in project declarations. Review both profile renders. Edit templates directly or use `chezmoi edit`. Never bulk-import HOME, a work config, a lockfile with internal plugins or agent directories. Recreate a generic change on a personal checkout with synthetic examples and review individual files before staging.
