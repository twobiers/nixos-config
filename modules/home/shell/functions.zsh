# Small helpers. Tool-specific ones only define themselves if the tool exists.

# Jump into the chezmoi source dir (while chezmoi still manages part of $HOME).
chezmoi-cd() { cd "$(chezmoi source-path)" }

# Browse git log with fzf; Enter opens the commit. Optional file argument
# limits the preview diff to that file.
gli() {
  local filter
  [[ -n $1 && -f $1 ]] && filter="-- $1"
  git log \
    --graph --color=always --abbrev=7 --format='%C(auto)%h %an %C(blue)%s %C(yellow)%cr' "$@" |
    fzf \
      --ansi --no-sort --reverse --tiebreak=index --height 80% --preview-window=right:60% \
      --preview "f() { set -- \$(echo -- \$@ | grep -o '[a-f0-9]\{7\}'); [ \$# -eq 0 ] || git show --color=always \$1 $filter; }; f {}" \
      --bind "j:down,k:up,alt-j:preview-down,alt-k:preview-up,ctrl-f:preview-page-down,ctrl-b:preview-page-up,q:abort,ctrl-m:execute:
                (grep -o '[a-f0-9]\{7\}' | head -1 |
                xargs -I % sh -c 'git show --color=always % | less -R') << 'FZF-EOF'
                {}
                FZF-EOF"
}

# Simpler git log browser; Ctrl+S toggles sorting.
fglog() {
  git log --graph --color=always \
    --format="%C(auto)%h%d %s %C(black)%C(bold)%cr" "$@" |
    fzf --ansi --no-sort --reverse --tiebreak=index --bind=ctrl-s:toggle-sort \
      --bind "ctrl-m:execute:
        (grep -o '[a-f0-9]\{7\}' | head -1 |
        xargs -I % sh -c 'git show --color=always % | less -R') << 'FZF-EOF'
        {}
        FZF-EOF"
}

# Throwaway shell in an image with the current directory mounted at /xd.
drun() { docker run --rm -it -P -v "$PWD:/xd" --entrypoint /bin/sh "$@" }

# JetBrains launchers block the terminal (https://youtrack.jetbrains.com/issue/TBX-4599);
# start them detached instead.
for _ide in idea goland rider clion datagrip; do
  (( $+commands[$_ide] )) || continue
  functions[$_ide]="{ command $_ide \"\$@\" & } &>/dev/null; disown"
done
unset _ide

[[ $TERM == xterm-kitty ]] && alias icat="kitty +kitten icat"
