# Aliases
alias vi=nvim
alias pn=pnpm
alias lg=lazygit
alias cl=claude
alias oc=opencode
alias oc2=opencode2
alias ca=cursor-agent
alias kc=kiro-cli
alias dot='/usr/bin/git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
alias fo='pomodoro focus'
alias br='pomodoro break'

# Pomodoro
set -g pomo_focus 30
set -g pomo_break 5

function pomodoro
    set -l type $argv[1]
    if test "$type" = focus
        set -l mins $pomo_focus
    else if test "$type" = break
        set -l mins $pomo_break
    else
        echo "Usage: pomodoro focus|break"
        return 1
    end
    echo $type | lolcat
    timer {$mins}m
    if command -q spd-say
        spd-say "'$type' session done"
    else if command -q powershell.exe
        powershell.exe -NoProfile -Command "Add-Type -AssemblyName System.Speech; (New-Object System.Speech.Synthesis.SpeechSynthesizer).Speak('$type session done')" &>/dev/null
    end
end

set -U fish_greeting ""
set -g fish_key_bindings fish_hybrid_key_bindings

# PATH and env vars are set in conf.d/paths.fish

# opencode
fish_add_path /home/emots/.opencode/bin
