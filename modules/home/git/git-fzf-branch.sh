# Pick branches (local and remote-tracking) with fzf; prints the selection.
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 1

git branch --all --color \
  | grep -v HEAD \
  | sed 's#.* ##; s#remotes/##' \
  | fzf +s -m +e --ansi --preview-window 'right:70%' \
      --preview 'git log {1} -- | head -200'
