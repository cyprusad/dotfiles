# Environment audit · 2026-12-31

## Baseline and drift

Apple Silicon arm64, macOS 26.6.2. Homebrew chezmoi 2.68.0 used ~/.local/share/chezmoi with a local state database and no config file. Clean main tracking origin/main, SSH origin for cyprusad/dotfiles, 39 tracked and 39 managed files. No previous OS exclusions or machine profiles. Git's filesystem monitor socket failed in the sandbox. Audit commands disabled it for their own processes only.

| Class | Evidence and decision |
| --- | --- |
| Shared | Apple Git 2.50.1 and jq 1.7.1, Homebrew gh, lazygit, bat, direnv, fd, ripgrep, fzf, Neovim 0.11.5 and chezmoi. Ghostty 1.4.0 and Rex 1.0.1 are app bundles outside the installed casks. User fonts include 0xProto Nerd Font. Include Git for modern preferences and LFS support, use built-in jq where present. |
| Optional | Standalone Try Ruby script, uv/uvx and uv tools JupyterLab, Pyright and Ruff. Local herdr binary. Homebrew Node, Ruby, Python, Gradle, CocoaPods, Watchman, Starship, media/PDF utilities. npm globals include pnpm, Vercel and Expo ngrok. NVM, Bun, Android Studio and SDK settings. No global runtime provisioning. |
| Personal | zk, notebook aliases and scripts, GitHub username, LeetCode and Parrot. Obsidian, Anki, Things, Agenda, media and messaging apps, Syncthing and Tailscale stay outside work provisioning. |
| Machine-specific | Actual developer paths, Java 17 cask, Android paths, Hex cask, Raycast, Keychron Assistant, MonitorControl, app preferences, local overrides and accessibility grants. No active tmux config, .zprofile or .zshenv found. .profile sources the local bin environment. LazyGit has an empty Application Support config and private state. |
| Sensitive | Keep SSH and password manager data, Git identity, signing, gh auth, credential stores, direnv approvals, notebook data, developer accounts, histories, app databases, server lists, keys and tokens local. Authentication stores were inventoried by metadata only. |
| Broken or stale | Git required missing git-lfs. Installed tree-sitter library provided no CLI on ordinary PATH, although Mason had one. Zsh assumed Oh My Zsh, fzf and Try and hardcoded a Bun path. Git identity was embedded. README targeted HOME. Finder files and generated editor tags were tracked. Python debugger fallback selected a non-existent path because Lua strings are truthy. |

Temporary inventory counted 180 formulae and two casks. Leaves and taps included development and unrelated personal software. No wholesale package export. [Ghostty](https://formulae.brew.sh/cask/ghostty) and [font](https://formulae.brew.sh/cask/font-0xproto-nerd-font) are conditional to respect existing installations. The [Git LFS](https://formulae.brew.sh/formula/git-lfs) and [Tree-sitter CLI](https://formulae.brew.sh/formula/tree-sitter-cli) gaps are addressed by the manifest.

### Shell and Git

Live Zsh added Homebrew Ruby and lg and dropped the four journal functions. Followed the live version. zk subcommands remain available personally. Oh My Zsh used robbyrussell, git and direnv with example-only custom content and upstream update defaults. The clone now updates explicitly. PATH deduplication covers local bin directly, replacing the redundant uv environment source. The same interactive rc serves login, non-login, Rex, Ghostty and interactive SSH. Noninteractive SSH does not rely on aliases. Local Try uses the older Ruby interface. Work has no personal runtime initializers.

Git preferences matched source. Retained nvim tools, bat, aliases, rebase, merge, filters and explicit gh: and ssh:gh: shorthands. HTTPS URLs stay HTTPS. No global custom hooks, credential helper, signing or SSH command in the managed file. System, account and per-repository policy remain separate. Do not run Git LFS setup that rewrites global configuration indiscriminately.

### Terminals, editor and agents

Ghostty matched source with 16 active settings. No explicit theme, font, clipboard or shell integration overrides in inspected active config. The Application Support config had no observed active settings. Rex was unmanaged. The app supplies a versioned server and CLI under macOS Application Support. Preferences also live under Library/Preferences. Original download channel unknown. Only seven rex.bind calls were imported. No Lua modules, remote declarations, actions, session restore rules or startup commands. Server, app and agent state were excluded without enumerating hosts.

Neovim drift comprised two Finder files, 53 added and 52 removed lockfile lines and a locally deleted Claude Code spec. Unmanaged LeetCode Lua and a workflow Markdown file were present. Imported only the plugin for personal use. Other active Lua files matched. Both profiles retain Telescope, dictionary completion, smart splits, jk and double-semicolon mappings, text wrapping, Python Pyright, Ruff formatting and linting, pytest and venv selection. Existing extras include TS, Tailwind, Prisma, JSON, YAML and SQL. LazyVim defaults to unnamedplus locally and leaves SSH clipboard selection to Neovim. Linux needs a working provider such as wl-clipboard on Wayland. Use a project venv with debugpy for debugging.

Lazy clones over HTTPS and checks updates. Plugins, native extensions, Treesitter parsers, Mason tools and LSPs may download or run code. The lockfile covers plugins only. Mason had language servers, debuggers, ShellCheck, shfmt and stylua. Mermaid has a browser preview server and optional mmdc. Parrot can send text and staged diffs to a provider. LeetCode uses an external account. Both are excluded from work specs and lockfile.

Codex is a standalone symlink into its package directory. OpenCode is a Brew formula with local configuration and package state. No Pi or Claude CLI found on PATH. Rex reported the shared skill for Codex and OpenCode and a Codex hook. No reusable agent files imported. Keep instructions, commands, skills, hooks, rules, MCP declarations, trust, agent caches, histories and credentials local unless separately reviewed. See the [optional setup](work-mac-setup.md#optional-agents).

## Public repository review

A local pattern scan of working files and reachable blobs across 20 baseline commits found no confirmed embedded credentials. Older .gitconfig and dot_gitconfig include author identity. Historical .vim/.netrwhist, .vim/.VimballRecord, dot_zshrc and dot_config/nvim/private_tags contain path or identity metadata. Values omitted. Historical Minuet settings matched environment variable names and Parrot reads environment variables. No confirmed personal network endpoints. No history edits, account changes or revocations. This scan cannot rule out arbitrary secrets. Gitleaks was absent. Consider a redacted Gitleaks history scan before publishing. Removing files from HEAD leaves history accessible.

New scripts use no authentication, sudo, login-shell changes, automatic agent setup or deletion. Bootstrap trusts the reviewed source, Homebrew packages and the upstream Oh My Zsh default branch. Versions can change between installs. Application is a separate, confirmed step. Doctor avoids identity output and network authentication. A matching template cannot prove the absence of private state elsewhere.

## Verification on this Mac

* **Passed** Bash syntax and Mason ShellCheck, Zsh syntax, both shell modes, temporary homes with spaces, both profiles and missing data, repeated apply with empty status, Git local identity precedence and no default global author, excluded repo files, simulated Linux template data. Missing profile emits a chezmoi migration warning.
* **Passed** isolated interactive terminal with Oh My Zsh, theme, NVM, Try function, direnv, fzf widget, lg and unique PATH. Warm medians in milliseconds for five non-TTY runs after warmup, non-login/login respectively, were 250/255 before and 256/254 personal after. A preliminary 304/305 prompted lazy Try loading. Minimal work fixture without Oh My Zsh was 56/58. Fixtures used selected dependencies and a temporary HOME. Real terminal latency varies.
* **Passed** Rex config check, Ghostty config validation, Brewfile Ruby syntax, local Bundle listing and isolated headless LazyVim loading with copied plugin cache, downloads/checker disabled and lazygit executable visible. No real plugin installs.
* **Passed with substitutes** temporary Git checkout with Brew stub, real chezmoi, no-op plan, decline preserving an existing shell file, two apply cycles, work-only manifest selection, profile mismatch and dirty-tree refusal. Expected doctor failures included the stubbed framework and missing CLI packages.
* **Failed on unchanged personal host** doctor reported missing git-lfs and tree-sitter CLI, unset profile and old Git identity policy. Optional mmdc absent. A Homebrew API cache refresh was blocked by sandbox permissions. Existing inventory and official package pages were used.
* **Not exercised** clean Mac, actual installation or upgrades, MDM, authenticated access, Intel hardware, native Linux, full graphical shortcuts, clipboard transfer, live remote connections, fresh editor downloads or live apply.
