ea [dot] files

## Setup

```shell
git clone --bare git@github.com:USER/dotconfig.git $HOME/.dotfiles
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dot checkout
dot config --local status.showUntrackedFiles no
dot submodule update --init --recursive
```

Then run `install.sh` to install all dependencies.

### WSL

`install.sh` detects WSL and skips the X11 desktop packages. Skip the desktop
configs too, before `dot checkout`:

```shell
dot config --local core.sparseCheckout true
printf '/*\n!/.config/i3/\n!/.config/i3blocks/\n!/.config/alacritty/\n!/.config/ghostty/\n!/.Xresources\n' > ~/.dotfiles/info/sparse-checkout
```

## Skills

`~/.agents` is a submodule of
[esau-morais/skills](https://github.com/esau-morais/skills), like `.config/nvim`.

Get the latest skills:

```shell
~/.agents/scripts/link.sh
dot commit -m "chore: update skills" .agents
```

The script pulls, then links each skill into `~/.claude/skills`. `install.sh` runs
it too. `~/.claude/CLAUDE.md` and `~/.config/opencode/AGENTS.md` are symlinks to
`~/.agents/AGENTS.md`.

`prompt`, `pr-generator`, `qa-test-case-map` and the opencode commands in
`~/.agents/commands` are local and not tracked.
