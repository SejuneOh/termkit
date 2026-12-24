# termkit

**termkit** sets up and maintains a terminal development environment:
Neovim (~40 plugins), zellij, configs for WezTerm / Alacritty, and pinned CLI tools.
Install it with one line. Keep every machine on the same versions with one command.

```bash
curl -fsSL https://raw.githubusercontent.com/SejuneOh/termkit/main/install.sh | bash
```

After that, three commands cover most days:

```bash
termkit update    # pull the repo and bring tools, links, plugins back to the pinned state
termkit doctor    # read-only health check; prints a fix command for each problem
termkit status    # where it is installed, which commit, ahead/behind the remote
```

Targets: **WSL2 (Ubuntu)**, **Linux**, **macOS**. Everything goes into your home directory; termkit never calls `sudo`.

---

## Table of Contents

- [Quick start](#quick-start)
- [Everyday use](#everyday-use)
  - [Get changes made on another machine](#get-changes-made-on-another-machine)
  - [Something looks wrong](#something-looks-wrong)
  - [Change the nvim or zellij config](#change-the-nvim-or-zellij-config)
  - [Terminal configs](#terminal-configs)
  - [Upgrade a tool](#upgrade-a-tool)
  - [Plugin and Mason versions](#plugin-and-mason-versions)
  - [See the state, or uninstall](#see-the-state-or-uninstall)
- [Command reference](#command-reference)
- [What gets installed where](#what-gets-installed-where)
- [Pinned versions](#pinned-versions)
- [Troubleshooting](#troubleshooting)
- [Repository layout](#repository-layout)
- [Neovim](#neovim)
- [Keybindings](#keybindings)
- [Claude Code config (optional)](#claude-code-config-optional)
- [License](#license)

---

## Quick start

**1. Have `git` and `curl`.** If one is missing, the installer stops and prints the command to install it
(for example `sudo apt-get update && sudo apt-get install -y git curl ca-certificates`).

Recommended system packages (termkit reports them but does not install them):

| Package | Needed for | Ubuntu |
|---|---|---|
| C compiler | Treesitter parsers | `sudo apt-get install -y build-essential` |
| `unzip` | Mason packages shipped as zip (e.g. stylua) | `sudo apt-get install -y unzip` |
| `python3-venv` | Mason Python tools (black, isort, pylint) | `sudo apt-get install -y python3-venv` |

On macOS, `xcode-select --install` provides the compiler.

**2. Run the installer.**

```bash
curl -fsSL https://raw.githubusercontent.com/SejuneOh/termkit/main/install.sh | bash
```

Options go after `bash -s --`:

```bash
curl -fsSL https://raw.githubusercontent.com/SejuneOh/termkit/main/install.sh | bash -s -- --dry-run      # print the plan only
curl -fsSL https://raw.githubusercontent.com/SejuneOh/termkit/main/install.sh | bash -s -- --with-claude  # also link ~/.claude
```

| Option | Meaning |
|---|---|
| `--dry-run` | Change nothing; print what would happen. |
| `--with-claude` | Also link the Claude Code config into `~/.claude` (see [Claude Code config](#claude-code-config-optional)). |
| `--ref <branch-or-tag>` | Branch or tag to clone (default `main`). |
| `-h`, `--help` | Usage. |

| Environment variable | Meaning |
|---|---|
| `TERMKIT_HOME` | Where the repo lives (default `~/.local/share/termkit`). |
| `TERMKIT_REPO` | Clone URL (default `https://github.com/SejuneOh/termkit.git`). |

Already have a checkout? `bash install.sh` inside it uses that checkout instead of cloning.
Use this when you want to edit the configs in a folder of your choice.

The installer: checks `git`/`curl` → clones the repo (keeps it if present) → runs `termkit install`, which
installs mise and the pinned tools, links the configs, adds a block to your shell rc, applies terminal
configs, restores plugins, installs Mason packages and parsers, links `termkit` into `~/.local/bin`,
and finishes with `termkit doctor`.

**3. Open a new shell** (or `exec $SHELL -l`) so the shell picks up mise and `~/.local/bin`. Then run `nvim`.

**Windows (WSL).** There is no native Windows installer. Install WSL Ubuntu first
(`wsl --install -d Ubuntu` in PowerShell, then reboot and open Ubuntu), then run the one-liner inside WSL.
The terminal app lives on the **Windows** side: install WezTerm or Alacritty on Windows yourself.
termkit finds it and copies the matching config to the Windows side (see
[Terminal configs](#terminal-configs)). For Alacritty it also installs the font the config uses,
[OpenMono D2 Nerd](./terminals/fonts/openmono-d2-nerd/README.md). For WezTerm, install a Nerd Font yourself.

---

## Everyday use

| Situation | Run |
|---|---|
| Pick up changes pushed from another machine | `termkit update` |
| Something is broken or looks off | `termkit doctor` |
| Edited nvim / zellij config | nothing to apply (links); commit and push |
| Windows-side terminal config differs from the repo | `termkit terminals pull` or `termkit terminals push --force` |
| Bump tool and plugin versions | `termkit upgrade`, review `git diff`, commit (see [Upgrade a tool](#upgrade-a-tool)) |
| See what is installed | `termkit status` |
| Remove termkit | `termkit uninstall` |

Every command that changes something accepts `--dry-run`.

### Get changes made on another machine

```bash
termkit update
```

It runs, in order:

1. `git pull --ff-only` in the repo (skipped if the branch has no upstream).
2. If `bin/termkit` or `lib/` changed in the pull, it restarts itself with the new version.
3. Installs mise if missing, re-links configs, `mise install` for the tools in `mise.toml`.
4. Adds the shell rc block if missing; re-applies `~/.claude` links if Claude was installed.
5. Applies terminal configs (never overwrites a differing copy, see below).
6. `Lazy! restore` (plugins to `nvim/lazy-lock.json`), then Mason packages and Treesitter parsers.
7. Prints what changed (repo commit, tool versions, plugin commits, Mason packages, parsers).

Running it twice changes nothing the second time.
If the pull fails (no network, local changes, diverged history) it warns, continues with the current
checkout, and exits non-zero.

### Something looks wrong

```bash
termkit doctor
```

Read-only. It checks: repo location, tool versions vs `mise.toml`, mise in your shell rc, config links,
terminal configs, Nerd Font, C compiler / `unzip` / `python3-venv`, .NET 10 (for C#),
plugins vs `lazy-lock.json`, then starts nvim headless (in a temporary data folder) to check Mason
packages, Treesitter parsers, plugin load errors and `checkhealth lazy`.

How to read it:

| Line | Meaning |
|---|---|
| `[ ok ]` | Fine. |
| `[warn]` | Works, but something is off (e.g. no Nerd Font found, terminal config differs). |
| `[fail]` | Broken (e.g. wrong tool version, missing link, missing plugin). |
| `고치기: <command>` | The command to fix the line above. Run it. |
| `결과: 문제 N, 경고 M` | Summary: N failures, M warnings. |

Exit code: `0` when there are no failures (warnings allowed), `1` when there is at least one `[fail]`.
Most fixes are `termkit update`. See [Troubleshooting](#troubleshooting) for the common ones.

### Change the nvim or zellij config

`~/.config/nvim` and `~/.config/zellij/config.kdl` are **symlinks** into the repo. Edit the files in the
repo (or through the link) and the change is live at the next nvim / zellij start.

```bash
cd "$(head -1 ~/.config/termkit/home)"   # the repo
git add -p && git commit -m "..." && git push
```

On other machines: `termkit update`.

### Terminal configs

termkit **never installs a terminal app**. It manages the config files under [`terminals/`](./terminals)
for the terminals it finds on this machine.

| Platform | Alacritty | WezTerm | How |
|---|---|---|---|
| macOS / Linux | `~/.config/alacritty/alacritty.toml` ← `terminals/alacritty/macos/alacritty.toml` | `~/.config/wezterm/wezterm.lua` ← `terminals/wezterm/.wezterm.lua` | symlink |
| WSL | `%APPDATA%\alacritty\alacritty.toml` ← `terminals/alacritty/windows/alacritty.toml` | `%USERPROFILE%\.wezterm.lua` ← `terminals/wezterm/.wezterm.lua` | copy |

On WSL the files are **copies**, because Windows apps cannot follow WSL symlinks.
So a copy can drift from the repo, for example when you edit it from the Windows side.

```bash
termkit terminals                  # list: name, link/copy, state, path
termkit terminals push             # apply the repo config (a differing copy is NOT overwritten)
termkit terminals push --force     # overwrite a differing copy (the old one is backed up first)
termkit terminals pull             # copy the live config back into the repo (CR line endings removed)
termkit terminals pull alacritty   # one terminal only (alacritty | wezterm)
```

Keep edits made on the Windows side:

```bash
termkit terminals pull
git -C "$(head -1 ~/.config/termkit/home)" diff -- terminals/   # review
# commit and push, then `termkit update` on the other machines
```

`termkit update` and `termkit doctor` both report a differing copy and suggest `pull` or `push --force`.

### Upgrade a tool

On one machine, in the repo checkout you commit from:

```bash
termkit upgrade --dry-run   # show what would change; touches no repo file
termkit upgrade             # test the new versions, then rewrite mise.toml and nvim/lazy-lock.json
git diff                    # review, then commit and push yourself (upgrade never commits)
termkit update --skip-pull  # bring this machine to the new versions
```

`termkit upgrade`:

1. Finds the latest version of each tool in `mise.toml` (`mise latest`; Node follows the LTS line).
2. Runs `Lazy! update` in a **throwaway nvim environment** (temporary `XDG_CONFIG_HOME` / `XDG_DATA_HOME` /
   `XDG_STATE_HOME` / `XDG_CACHE_HOME` under `$TMPDIR`). Your `~/.config/nvim`, `~/.local/share/nvim`
   and your global mise config are not changed; existing plugin folders are only copied as a head start.
3. Tests the candidates there: every tool reports the new version, nvim loads the updated plugins with
   no errors, `checkhealth lazy` has no ERROR. New tool versions are installed next to the old ones in
   mise's data folder (`mise prune` cleans up later).
4. Only if everything passes, writes the new `mise.toml` and `nvim/lazy-lock.json`. On any failure the
   two files stay as they were. It refuses to run if either file has uncommitted changes.

Other machines pick the new versions up with `termkit update`. To undo, revert the commit (or
`git checkout -- mise.toml nvim/lazy-lock.json` before committing) and run `termkit update`.
You can still edit a version in [`mise.toml`](./mise.toml) by hand; `termkit doctor` flags any machine
still on another version.

To use C#, uncomment `dotnet = "10"` in `mise.toml` and run `termkit update`.

### Plugin and Mason versions

- Plugins are pinned by commit in [`nvim/lazy-lock.json`](./nvim/lazy-lock.json).
  `termkit update` runs `Lazy! restore`, so every machine gets exactly those commits.
- To upgrade: `termkit upgrade` (above). Running `:Lazy update` in nvim also works: it rewrites
  `nvim/lazy-lock.json` through the link; commit it. Other machines: `termkit update`.
- Mason packages and Treesitter parsers are listed by **name** in
  [`nvim/lua/config/ensure.lua`](./nvim/lua/config/ensure.lua). Add or remove a name, commit,
  `termkit update`. Their versions are not pinned.

### See the state, or uninstall

```bash
termkit status             # fetches to compute ahead/behind
termkit status --offline   # no fetch
```

`status` shows the repo path, platform, branch and commit, ahead/behind the upstream, local changes,
components (`core`, `claude`), mise version, installed vs pinned tool versions, plugin and Mason counts,
and terminals.

```bash
termkit uninstall --dry-run
termkit uninstall
```

`uninstall` removes only what termkit owns: links that point into the repo (core, Claude, linked
terminal configs), the termkit block in your shell rc files, and `~/.config/termkit`.
It keeps: backups (`*.backup-<timestamp>`, listed at the end), `~/.claude/settings.json`,
WSL copies on the Windows side (configs and font), mise and its tools, plugins (`~/.local/share/nvim`), and the repo.
It prints the commands to remove those yourself (`mise implode`, `rm -rf ...`).

---

## Command reference

From `bin/termkit` (`termkit help`).

| Command | Options | What it does |
|---|---|---|
| `termkit update` | `--dry-run`, `--with-claude`, `--skip-pull` | Pull → tools → links → shell rc → (Claude) → terminals → plugins → Mason / parsers → summary of changes. |
| `termkit upgrade` | `--dry-run` | Maintainer: find latest tools / plugins, test them in a temporary environment, then update `mise.toml` and `nvim/lazy-lock.json` (no commit). |
| `termkit doctor` | (`--dry-run` accepted, same thing) | Read-only check. Exit 1 if any `[fail]`. |
| `termkit status` | `--offline` | Install location, commit, ahead/behind, versions, terminals. |
| `termkit terminals [list]` | | Detected terminals and config state. |
| `termkit terminals push [name]` | `--force`, `--dry-run` | Apply repo config. A differing copy is overwritten only with `--force` (after a backup). |
| `termkit terminals pull [name]` | `--dry-run` | Copy the live config (e.g. Windows side) into the repo for review. |
| `termkit uninstall` | `--dry-run` | Remove termkit links, shell rc block and `~/.config/termkit`. |
| `termkit install` | `--dry-run`, `--with-claude` | Full install. Normally called by `install.sh`. |
| `termkit help` | | Usage (also `-h`, `--help`). |

`--with-claude` is remembered (in `~/.config/termkit/components`), so later `termkit update` keeps the
Claude links in sync without the flag.

Environment variables read by `termkit`:

| Variable | Meaning |
|---|---|
| `TERMKIT_HOME` | Repo location. Otherwise: the checkout `termkit` runs from, then the path in `~/.config/termkit/home`, then `~/.local/share/termkit`. |
| `TERMKIT_WIN_HOME` | WSL path of your Windows user folder, if auto-detection fails (e.g. `$(wslpath -u 'C:\Users\<name>')`). |
| `XDG_CONFIG_HOME`, `XDG_DATA_HOME` | Respected for `~/.config` and `~/.local/share`. |
| `MISE_CONFIG_DIR`, `MISE_DATA_DIR` | Respected for mise's config and data folders. |
| `TERMKIT_PLATFORM` | Testing only: force `linux`, `macos` or `wsl`. |
| `TERMKIT_REMOTE` | Testing only: `1` / `0` forces the container-or-SSH check used for the Nerd Font hint. |

Exit codes: `0` ok, `1` something failed, `2` unknown command / option or repo not found.

---

## What gets installed where

| Path | What | How |
|---|---|---|
| `~/.local/share/termkit` | The repo (or `TERMKIT_HOME`, or the checkout you ran `install.sh` from) | git clone |
| `~/.config/termkit/home` | Recorded repo path | file |
| `~/.config/termkit/components` | `claude` if installed with `--with-claude` | file |
| `~/.local/bin/mise` | mise (only if no mise was found) | official installer |
| `~/.local/share/mise` | Tools from `mise.toml` | `mise install` |
| `~/.config/mise/conf.d/termkit.toml` | → `mise.toml` (makes the pinned versions global) | symlink |
| `~/.local/bin/termkit` | → `bin/termkit` | symlink |
| `~/.local/bin/termkit-scrollback` | → `bin/termkit-scrollback` (zellij `scrollback_editor`) | symlink |
| `~/.config/nvim` | → `nvim/` | symlink |
| `~/.config/zellij/config.kdl` | → `zellij/config.kdl` | symlink |
| Terminal configs | See [Terminal configs](#terminal-configs) | symlink, or copy on WSL |
| `%LOCALAPPDATA%\Microsoft\Windows\Fonts` | OpenMono D2 Nerd (WSL with Alacritty on Windows) | copy, registered for the current Windows user |
| `~/.local/share/nvim/lazy`, `.../mason`, `.../site/parser` | Plugins, Mason packages, parsers | nvim headless |
| `~/.profile`, `~/.bashrc`, `~/.zshrc` | Block between `# >>> termkit >>>` and `# <<< termkit <<<` | appended |
| `~/.claude/...` | Only with `--with-claude` (see below) | per-item symlinks |

Shell rc block: `~/.profile` puts `~/.local/bin` and the mise shims on `PATH` (for non-interactive login
shells). `~/.bashrc` and `~/.zshrc` (zsh only if `~/.zshrc` exists or `$SHELL` is zsh) put `~/.local/bin`
on `PATH` and run `eval "$(mise activate <shell>)"`. A file that already has an active `mise activate`
line is left alone.

**Backups.** Anything termkit would replace is moved to `<path>.backup-<YYYYmmdd-HHMMSS>`
(`-1`, `-2`, ... if that name exists). `terminals push --force` copies the old file the same way.

---

## Pinned versions

Tools, from [`mise.toml`](./mise.toml):

| Tool | Version | mise backend |
|---|---|---|
| Neovim | 0.13.0 | `aqua:neovim/neovim` |
| Node | 24.11.1 | core |
| ripgrep | 14.1.0 | `aqua:BurntSushi/ripgrep` |
| fzf | 0.44.1 | `aqua:junegunn/fzf` |
| lazygit | 0.61.1 | `aqua:jesseduffield/lazygit` |
| tree-sitter CLI | 0.27.2 | `aqua:tree-sitter/tree-sitter` |
| zellij | 0.46.1 | `aqua:zellij-org/zellij` |
| .NET | 10 (commented out, optional) | core |

mise itself, when termkit installs it, is pinned by `MISE_PINNED_VERSION` in `bin/termkit`.

| What | Where |
|---|---|
| Plugin commits | [`nvim/lazy-lock.json`](./nvim/lazy-lock.json) |
| LSP servers, formatters, linters (Mason), Treesitter parsers | [`nvim/lua/config/ensure.lua`](./nvim/lua/config/ensure.lua) |

`ensure.lua` today: LSP `lua_ls ts_ls pyright html cssls jsonls yamlls bashls dockerls marksman taplo`;
tools `stylua prettier black isort eslint_d pylint roslyn netcoredbg` (netcoredbg is skipped on macOS: the Mason registry still points at an osx-amd64 build that 3.2.0 no longer ships); parsers for lua, vim, vimdoc,
javascript, typescript, tsx, html, css, json, yaml, markdown, bash, python, go, rust, c_sharp, sql.

---

## Troubleshooting

`termkit doctor` prints these messages (in Korean). The left column quotes the start of each.

| doctor says | Cause | Fix |
|---|---|---|
| `nvim 0.x (mise.toml: ...)` / `... 없음` (fail) | Tool missing or wrong version | `termkit update`; check that your shell activates mise |
| `... 이지만 mise 가 아닌 <path> 가 먼저 잡힘` (warn) | Another install (apt, brew) comes first in `PATH` | Open a new shell or `exec $SHELL -l`; remove or reorder the other install |
| `.bashrc·.zshrc 에 mise activate 없음` | Shell rc block missing | `termkit update`, then a new shell |
| `<name>: <path> - 없음 / 깨진 링크 / 복사본...` | Config link missing, broken or replaced by a file | `termkit update` (the existing file is backed up) |
| `C 컴파일러 없음` | No `cc`/`gcc`/`clang`; parsers cannot build | `sudo apt-get install -y build-essential` (macOS: `xcode-select --install`), then `termkit update` |
| `unzip 없음` | Zip-packaged Mason tools cannot install | `sudo apt-get install -y unzip`, then `termkit update` |
| `python3 venv 없음` | Mason Python tools cannot install | `sudo apt-get install -y python3-venv`, then `termkit update` |
| `Nerd Font 를 찾지 못함` | No Nerd Font where the terminal runs | Install one from [nerd-fonts releases](https://github.com/ryanoasis/nerd-fonts/releases) on the machine running the terminal (Windows, for WSL) |
| `OpenMono D2 Nerd ...` (warn) | The font used by the Alacritty config is missing, different or not registered on Windows | `termkit terminals push`, then restart Alacritty |
| `Nerd Font 는 이 세션에서 확인하지 않음` (info) | Inside a container or SSH session: the font belongs to the terminal you connect from | Nothing to do here |
| `Windows 사용자 폴더를 찾지 못해 ...` | WSL could not run `powershell.exe` / `cmd.exe` to find `%USERPROFILE%` | `TERMKIT_WIN_HOME=$(wslpath -u 'C:\Users\<name>') termkit doctor` (set it for `update`/`terminals` too) |
| `<terminal>: 저장소와 다름` (warn) | WSL copy differs from the repo | `termkit terminals pull <name>` to keep it, or `termkit terminals push --force <name>` to replace it |
| `dotnet 은 있지만 .NET 10 런타임이 없음` | Roslyn LSP needs .NET 10 | Uncomment `dotnet` in `mise.toml`, `termkit update` |
| `플러그인 버전이 lazy-lock 과 다름` / `플러그인 없음` | Plugins drifted from the lock file | `termkit update` |
| `Mason 패키지 없음` / `treesitter 파서 N개 없음` | Install failed, often due to missing system tools | Install the system tools above, then `termkit update` |
| `설치 위치 기록 없음` / `기록된 위치(...)와 지금 쓰는 위치가 다름` | `~/.config/termkit/home` missing or points elsewhere | Re-run `bash install.sh` from the repo you want to use |

More (C# / Roslyn, inotify limits): [`docs/TROUBLESHOOTING.md`](./docs/TROUBLESHOOTING.md).

**Test container.** [`test/docker/Dockerfile`](./test/docker/Dockerfile) builds plain Ubuntu 24.04 with a
non-root user for trying the installer (see the comments in the file).

---

## Repository layout

```
.
├── install.sh              one-line installer (curl | bash, or bash install.sh in a checkout)
├── bin/termkit             the termkit command
├── lib/nvim-sync.lua       headless helper for termkit: Mason, parsers, status
├── mise.toml               pinned tool versions
├── nvim/                   Neovim config (~/.config/nvim)
│   ├── init.lua            leader key, bootstraps lazy.nvim
│   ├── lazy-lock.json      plugin commits
│   ├── lsp/                vim.lsp.config server definitions
│   ├── ftplugin/           per-filetype settings
│   └── lua/config/         options, keymaps, ensure.lua (Mason / parser lists)
│       lua/plugins/        one file per plugin
├── zellij/config.kdl       zellij config
├── terminals/              terminal configs only (apps are not installed)
│   ├── wezterm/.wezterm.lua
│   ├── alacritty/{macos,windows}/alacritty.toml
│   └── fonts/openmono-d2-nerd/   font for Windows Alacritty, with its licenses
├── claude/                 optional Claude Code config (~/.claude)
├── docs/                   keymaps, database, troubleshooting, roadmap
├── test/docker/            install test image
└── SETUP.json              machine-readable summary for AI assistants
```

---

## Neovim

Plugin manager: **lazy.nvim**, bootstrapped in `nvim/init.lua`. Leader is `\`.
Plugin specs: `nvim/lua/plugins/` (one file each). Options and keymaps: `nvim/lua/config/`.
LSP servers: `nvim/lsp/` (native `vim.lsp.config`).

| Area | Plugins |
|---|---|
| UI | onedark.nvim (warm), lualine, bufferline, alpha-nvim, noice (+ nui, nvim-notify), which-key, render-markdown |
| Navigation | nvim-tree, fzf-lua, flash, harpoon, aerial, smart-splits |
| Sessions, windows | auto-session, vim-maximizer, toggleterm |
| Editing | nvim-treesitter (+ context), indent-blankline, nvim-autopairs, nvim-surround, substitute, nvim-spectre, nvim-ufo, vim-illuminate, todo-comments. Comments use built-in `gc` / `gcc`. |
| Completion | blink.cmp, LuaSnip, friendly-snippets |
| LSP | mason, mason-lspconfig, mason-tool-installer, nvim-lspconfig, SchemaStore |
| Format / lint / diagnostics | conform, nvim-lint, trouble |
| Git | gitsigns, lazygit.nvim, octo.nvim |
| Debug / test | nvim-dap (+ dap-ui, virtual-text), neotest (+ neotest-dotnet) |
| .NET | roslyn.nvim, easy-dotnet.nvim |
| Database | vim-dadbod, vim-dadbod-ui, vim-dadbod-completion ([`docs/DATABASE.md`](./docs/DATABASE.md)) |
| Claude Code | claudecode.nvim |

### C# (Roslyn + .NET 10)

The Roslyn language server needs the **.NET 10 runtime**. Without it the server exits at startup and
there is no C# completion, hover or go-to-definition. Enable `dotnet = "10"` in `mise.toml` and run
`termkit update`; `termkit doctor` checks it.

`easy-dotnet.nvim` runs with its own LSP disabled (`lsp` and `projx_lsp` `enabled = false`), so only
roslyn.nvim starts a server. Details and the inotify limit fix: [`docs/TROUBLESHOOTING.md`](./docs/TROUBLESHOOTING.md).

---

## Keybindings

Quick subset. Full list: [`docs/NVIM_KEYMAPS.md`](./docs/NVIM_KEYMAPS.md). zellij: [`zellij/README.md`](./zellij/README.md).
Alacritty: [`terminals/alacritty/README.md`](./terminals/alacritty/README.md).

**Neovim** (leader `\`)

| Keys | Action |
|---|---|
| `\ee` / `\ef` | Toggle file explorer / reveal current file |
| `\ff` `\fr` `\fs` `\fb` `\fh` | Find files / recent / live grep / buffers / help |
| `\ft` | TODO comments list |
| `Tab` / `Shift+Tab` | Next / previous buffer |
| `\1`..`\4` | Harpoon slots |
| `\5`..`\9` | Go to buffer by number |
| `\bp` / `\bd` | Pick buffer / close buffer (keeps the window) |
| `Alt+h/j/k/l` | Move between splits |
| `Alt+Arrow` | Resize split |
| `\sv` `\sh` `\se` `\sx` `\sm` | Vertical / horizontal split, equalize, close, maximize |
| `\ws` / `\wr` | Save / restore session |
| `\gg` | lazygit |
| `]t` / `[t` | Next / previous TODO |
| `gs` + motion | Substitute with register |
| `Ctrl+s` | Save |
| `Esc Esc` (terminal mode) | Leave terminal mode |
| `\uu` / `\cd` | Undo tree (`:Undotree`) / diff against another file (`:DiffTool`) |

**WezTerm**

| Keys | Action |
|---|---|
| `Ctrl+Shift+d` / `Ctrl+Shift+D` | Split left-right / top-bottom |
| `Ctrl+Shift+w` | Close pane |
| `Ctrl+Shift+z` | Zoom pane |
| `Ctrl+c` / `Ctrl+v` | Copy (if selection, else SIGINT) / paste |
| `Alt+s` / `Alt+n` | Workspace switcher / previous workspace |

WezTerm on Windows starts in WSL (`default_domain = "WSL:Ubuntu"`).

---

## Claude Code config (optional)

With `--with-claude` (install or update), termkit links items from [`claude/`](./claude) into `~/.claude`
one by one: `CLAUDE.md`, `statusline-command.sh`, `usage-fetch.py`, `agents/`, `hooks/`, and each
`skills/<name>/`. Existing items are moved to `*.backup-<timestamp>`.

`~/.claude/settings.json` is **generated** from `claude/settings.json` (`__HOME__` replaced by your home)
only when it does not exist. It is never overwritten; `termkit doctor` warns when it differs from the
template. `skills/project-launcher/projects.json` is created from the `.example` file on first install.

| Path | Role |
|---|---|
| `CLAUDE.md` | Global instructions |
| `settings.json` | Hooks, statusline, permissions (template) |
| `statusline-command.sh`, `usage-fetch.py` | Two-line statusline with usage |
| `agents/dotnet-api-developer.md` | Subagent for ASP.NET Core API work |
| `hooks/session-start.sh`, `hooks/notify-windows.sh` (WSL only), `hooks/readable-inject.sh` (needs `jq`) | Hooks |
| `skills/{obsidian,pr-draft,project-launcher,readable}/` | Skills |

Per-machine variables, only if you use the matching skill:
`CLAUDE_OBSIDIAN_VAULT` (obsidian skill, session-start hook), `CLAUDE_PR_TEMPLATE_PATH` and
`CLAUDE_PR_OUTPUT_DIR` (pr-draft skill).

---

## License

MIT, except the font in [`terminals/fonts/openmono-d2-nerd`](./terminals/fonts/openmono-d2-nerd/README.md#license),
which is under the SIL Open Font License 1.1.
