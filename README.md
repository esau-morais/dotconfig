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

`~/.claude/skills/*` are symlinks into `~/.agents/skills`, managed by the
[skills CLI](https://github.com/vercel-labs/skills). `install.sh` installs:

- `tdd`, `code-review` from `mattpocock/skills`
- `unslop`, `no-comments` from `cursor/plugins` (pstack)
- `vercel-react-best-practices`, `web-design-guidelines` from `vercel-labs/agent-skills`

`prompt`, `pr-generator`, `qa-test-case-map` and the opencode commands in
`~/.agents/commands` are local and not tracked.
