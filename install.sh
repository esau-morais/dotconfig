#!/usr/bin/env bash
set -e

IS_WSL=false
grep -qi microsoft /proc/version 2>/dev/null && IS_WSL=true

dot() { git --git-dir="$HOME/.dotfiles" --work-tree="$HOME" "$@"; }

# Third-party installers (bun, pnpm, opencode, ...) append PATH lines to shell
# rc files. Those files are tracked here and already set PATH, so snapshot and
# restore them around each installer.
RC_FILES=(.bashrc .profile .config/fish/config.fish)
RC_SNAPSHOT="$(mktemp -d)"
snapshot_rc() { for f in "${RC_FILES[@]}"; do [ -f "$HOME/$f" ] && install -D "$HOME/$f" "$RC_SNAPSHOT/$f"; done; return 0; }
restore_rc() { for f in "${RC_FILES[@]}"; do [ -f "$RC_SNAPSHOT/$f" ] && cp "$RC_SNAPSHOT/$f" "$HOME/$f"; done; return 0; }

echo "==> Installing system packages..."
sudo apt-get update -qq
sudo apt-get install -y curl git build-essential unzip

echo "==> Installing fish..."
if ! command -v fish &>/dev/null; then
    fish_candidate="$(apt-cache policy fish | awk '/Candidate:/ {print $2}')"
    if [ "${fish_candidate%%.*}" -lt 4 ] 2>/dev/null; then
        sudo apt-add-repository -y ppa:fish-shell/release-4
        sudo apt-get update -qq
    fi
    sudo apt-get install -y fish
fi

echo "==> Installing remaining system packages..."
sudo apt-get install -y \
    neovim \
    ripgrep \
    jq \
    tmux \
    lolcat

if ! $IS_WSL; then
    sudo apt-get install -y \
        xclip \
        picom \
        feh \
        i3 \
        i3blocks \
        xinput
fi

echo "==> Installing Homebrew (linuxbrew)..."
if ! command -v brew &>/dev/null; then
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

echo "==> Installing brew packages..."
brew install \
    fzf \
    fd \
    bat \
    lazygit \
    gh \
    tree-sitter-cli \
    caarlos0/tap/timer

# LazyVim needs nvim >= 0.11.2; older Ubuntu releases ship an older one.
if ! nvim --headless -c 'if has("nvim-0.11.2") | qa | else | cq | endif' 2>/dev/null; then
    brew install neovim
fi

echo "==> Installing Bun..."
if [ ! -x "$HOME/.bun/bin/bun" ]; then
    snapshot_rc
    curl -fsSL https://bun.sh/install | bash
    restore_rc
fi

echo "==> Installing nvm..."
if [ ! -d "$HOME/.nvm" ]; then
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/HEAD/install.sh | PROFILE=/dev/null bash
fi

echo "==> Installing Node.js (LTS) via nvm..."
export NVM_DIR="$HOME/.nvm"
# shellcheck disable=SC1091
source "$NVM_DIR/nvm.sh"
nvm install --lts

echo "==> Installing pnpm (standalone, into \$PNPM_HOME)..."
export PNPM_HOME="$HOME/.local/share/pnpm"
if [ ! -x "$PNPM_HOME/pnpm" ] && [ ! -x "$PNPM_HOME/bin/pnpm" ]; then
    snapshot_rc
    curl -fsSL https://get.pnpm.io/install.sh | env PNPM_HOME="$PNPM_HOME" sh -
    restore_rc
fi

echo "==> Installing Claude Code..."
if [ ! -x "$HOME/.local/bin/claude" ]; then
    snapshot_rc
    curl -fsSL https://claude.ai/install.sh | bash
    restore_rc
fi

echo "==> Installing opencode..."
if [ ! -x "$HOME/.opencode/bin/opencode" ]; then
    snapshot_rc
    curl -fsSL https://opencode.ai/install | bash
    restore_rc
fi

if ! $IS_WSL; then
    echo "==> Installing Ghostty..."
    if ! command -v ghostty &>/dev/null; then
        echo "  Ghostty must be installed manually: https://ghostty.org/download"
    fi
fi

echo "==> Installing tmux plugin manager..."
if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
    git clone -q https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi
"$HOME/.tmux/plugins/tpm/bin/install_plugins" >/dev/null || true

echo "==> Setting fish as default shell..."
FISH_PATH="$(command -v fish)"
if ! grep -qx "$FISH_PATH" /etc/shells; then
    echo "$FISH_PATH" | sudo tee -a /etc/shells
fi
if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$FISH_PATH" ]; then
    sudo usermod -s "$FISH_PATH" "$USER"
fi

echo "==> Installing fisher and fish plugins..."
fish -c "
    curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source
    fisher install jorgebucaran/fisher
    fisher update
"

echo "==> Installing Node.js (LTS) for fish (nvm.fish)..."
fish -c "set -U nvm_default_version lts; nvm install lts"

echo "==> Installing agent skills into ~/.agents/skills..."
# ~/.claude/skills/* are tracked symlinks into ~/.agents/skills.
# Sources: https://skills.sh
npx -y skills add mattpocock/skills -g -a claude-code -a opencode -y \
    -s tdd -s code-review
npx -y skills add cursor/plugins -g -a claude-code -a opencode -y \
    -s unslop -s no-comments
npx -y skills add vercel-labs/agent-skills -g -a claude-code -a opencode -y \
    -s vercel-react-best-practices -s web-design-guidelines

# Upstream unslop sets `disable-model-invocation: true`, which stops the agent
# from loading it on its own. CLAUDE.md and opencode AGENTS.md require it to.
# Rerun this after `npx skills update`.
sed -i '/^disable-model-invocation: true$/d' "$HOME/.agents/skills/unslop/SKILL.md"

missing=()
for link in "$HOME"/.claude/skills/* "$HOME"/.config/opencode/command/*; do
    [ -L "$link" ] && [ ! -e "$link" ] && missing+=("${link#"$HOME"/}")
done
if [ ${#missing[@]} -gt 0 ]; then
    echo ""
    echo "Not on skills.sh (copy them into ~/.agents from your other machine):"
    printf '  %s\n' "${missing[@]}"
fi

rm -rf "$RC_SNAPSHOT"

echo ""
echo "Done! Log out and back in for the shell change to take effect."
if $IS_WSL; then
    echo "On WSL, run 'wsl --shutdown' from Windows and open a new terminal."
    echo "Install 'CaskaydiaCove Nerd Font' on Windows and select it in Windows Terminal."
fi
echo "Then run 'tide configure' to set up your prompt style."
