#!/usr/bin/env bash
# Link every skill in ~/.agents/skills-repo into ~/.agents/skills and ~/.claude/skills.
# Safe to rerun. Real folders and links to other places are left alone and reported.
set -euo pipefail

agents="$HOME/.agents"
claude="$HOME/.claude"
repo="$agents/skills-repo"

if [ ! -d "$repo/skills" ]; then
    echo "Missing $repo. Run: dot submodule update --init .agents/skills-repo" >&2
    exit 1
fi
mkdir -p "$agents/skills" "$claude/skills"

link() {
    local target="$1" path="$2"
    if [ -L "$path" ] || [ -e "$path" ]; then
        [ "$(readlink -f "$path")" = "$(readlink -f "$(dirname "$path")/$target")" ] ||
            echo "  kept your own ${path#"$HOME"/}"
    else
        ln -s "$target" "$path"
        echo "  linked ${path#"$HOME"/}"
    fi
}

# Drop links to skills that were removed from the repo.
for path in "$agents"/skills/*; do
    [ -L "$path" ] && [ ! -e "$path" ] || continue
    case "$(readlink "$path")" in
        ../skills-repo/skills/*)
            name="$(basename "$path")"
            rm "$path"
            echo "  removed .agents/skills/$name"
            if [ -L "$claude/skills/$name" ] &&
                [ "$(readlink "$claude/skills/$name")" = "../../.agents/skills/$name" ]; then
                rm "$claude/skills/$name"
            fi
            ;;
    esac
done

for dir in "$repo"/skills/*/; do
    name="$(basename "$dir")"
    link "../skills-repo/skills/$name" "$agents/skills/$name"
    link "../../.agents/skills/$name" "$claude/skills/$name"
done

# automate-me and create-verification-skill read ../../docs from their folder.
link "skills-repo/docs" "$agents/docs"
link "../.agents/skills-repo/docs" "$claude/docs"
