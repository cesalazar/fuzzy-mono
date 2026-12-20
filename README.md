# fuzzy-mono

A tiny [fzf](https://github.com/junegunn/fzf)-powered directory switcher for
monorepos. Pop up a picker with three tabbed lists — your **apps**, your
**packages**, and your **git worktrees** — flip between them with `Ctrl-l` /
`Ctrl-h`, and drop your shell straight into whatever you pick.

```
╭─ my-monorepo ─────────────────────────────────────────────────╮
│  apps   packages  [ worktrees ]    C-h/C-l: switch · enter: cd │
│ worktrees>                                                     │
│ > main                          .                              │
│   feat/checkout-redesign        ../wt/checkout-redesign        │
│   fix/flaky-e2e                 ../wt/flaky-e2e                 │
│   3/3                                                          │
╰────────────────────────────────────────────────────────────────╯
```

The active tab is highlighted in the header, and the prompt (`apps>`,
`packages>`, `worktrees>`) tells you where you are. Start typing to fuzzy-filter
the current list; press `Enter` to `cd` into the selection.

## Why

In a monorepo you spend a lot of time hopping between workspace packages and
between worktrees. `cd apps/<tab><tab>...` gets old. `fuzzy-mono` gives you a
single keystroke to fuzzy-jump anywhere that matters, grouped the way the repo
is actually laid out.

## Requirements

- **bash** (the picker script; works with the bash 3.2 that ships on macOS)
- **[fzf](https://github.com/junegunn/fzf) ≥ 0.36** (needs the `transform` action)
- **git**

Your interactive shell can be anything — zsh, bash, or fish (see
[Shell integration](#shell-integration)).

## Install

Clone the repo and put `mono-picker` on your `PATH`:

```sh
git clone https://github.com/cesalazar/fuzzy-mono.git ~/.fuzzy-mono

# Option A: symlink into a dir already on your PATH
ln -s ~/.fuzzy-mono/mono-picker ~/.local/bin/mono-picker

# Option B: add the repo itself to PATH (in your shell rc)
export PATH="$HOME/.fuzzy-mono:$PATH"
```

Check it works from inside any git repo:

```sh
cd path/to/your/monorepo
mono-picker        # opens the picker; prints the chosen path on Enter
```

## Shell integration

`mono-picker` only _prints_ the selected path — a child process can't change
its parent shell's directory. To actually `cd`, add a small wrapper for your
shell.

### zsh

```sh
# ~/.zshrc  — binds Alt-Shift-M by default
source ~/.fuzzy-mono/mono-picker.zsh
```

Pick a different key by setting `MONO_PICKER_KEY` (a `bindkey` sequence) before
sourcing, e.g. `MONO_PICKER_KEY='^o'` for `Ctrl-o`.

### bash

```sh
# ~/.bashrc  — binds Alt-Shift-M (\eM)
_fzf_mono_cd() { local d; d=$(mono-picker) && [[ -n $d ]] && cd -- "$d"; }
bind -x '"\eM": _fzf_mono_cd'
```

### fish

```fish
# ~/.config/fish/config.fish  — binds Alt-Shift-M (\eM)
function _fzf_mono_cd
    set -l d (mono-picker)
    test -n "$d"; and cd $d
    commandline -f repaint
end
bind \eM _fzf_mono_cd
```

## Keys

| Key              | Action                          |
| ---------------- | ------------------------------- |
| `Ctrl-l`         | Next tab (wraps around)         |
| `Ctrl-h`         | Previous tab (wraps around)     |
| _type_           | Fuzzy-filter the current tab    |
| `Enter`          | `cd` into the highlighted entry |
| `Esc` / `Ctrl-c` | Cancel, stay put                |

## Configuration

All optional. Export before running (the picker re-invokes itself, so the vars
must be exported, not just set).

| Variable            | Default    | Purpose                           |
| ------------------- | ---------- | --------------------------------- |
| `MONO_APPS_DIR`     | `apps`     | Directory backing the first tab   |
| `MONO_PACKAGES_DIR` | `packages` | Directory backing the second tab  |
| `MONO_PICKER_KEY`   | `^[M`      | Launch key (zsh integration only) |

For example, a repo that uses `services/` and `libs/`:

```sh
export MONO_APPS_DIR=services
export MONO_PACKAGES_DIR=libs
```

Each of the first two tabs lists the immediate sub-directories that contain a
`package.json`. The **worktrees** tab lists every entry from
`git worktree list`, showing the branch and a path relative to the main
worktree.

## How it works

The monorepo root is found with `git rev-parse --show-toplevel`, so you can
launch the picker from anywhere inside the repo.

fzf has no native "tabs", so `mono-picker` fakes them: `Ctrl-l` / `Ctrl-h` are
bound to fzf's [`transform`](https://github.com/junegunn/fzf#transform) action,
which bumps a tab index (kept in a temp file) modulo 3 and emits a
`change-header + change-prompt + reload` action string. The script re-invokes
itself (`mono-picker list|hdr|switch <idx>`) to produce each list and header on
demand. Each list line carries the absolute path in a hidden second column
(`--with-nth=1 --nth=1` keep it out of the display and the search), which the
shell wrapper recovers on `Enter`.

## Credits

Inspired by [fzf-marks](https://github.com/urbainvaes/fzf-marks) by Urbain Vaes,
and built on [fzf](https://github.com/junegunn/fzf) by Junegunn Choi.

## License

[MIT](LICENSE).
