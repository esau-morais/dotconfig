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

`~/.agents/skills-repo` is a submodule of
[esau-morais/skills](https://github.com/esau-morais/skills), like `.config/nvim`.
`~/.agents/link-skills.sh` links each skill into `~/.agents/skills` and
`~/.claude/skills`, and `install.sh` runs it. It keeps any skill folder you
already have there.

Get the latest skills:

```shell
git -C ~/.agents/skills-repo pull
~/.agents/link-skills.sh
dot commit -m "chore: update skills" .agents/skills-repo
```

`~/.claude/CLAUDE.md` and `~/.config/opencode/AGENTS.md` are symlinks to
`AGENTS.md` in that repo, so run `dot submodule update --init` after a pull that
adds it.

`prompt`, `pr-generator`, `qa-test-case-map` and the opencode commands in
`~/.agents/commands` are local and not tracked.
