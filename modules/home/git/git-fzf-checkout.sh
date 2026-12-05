# Check out a branch or tag picked with fzf. Extra arguments go to git checkout.
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 1

tags=$(git tag | awk '{ print "\x1b[31;1mtag\x1b[m\t" $1 }')
branches=$(git branch --all \
  | grep -v HEAD \
  | sed 's#.* ##; s#remotes/##' \
  | awk '{ print "\x1b[34;1mbranch\x1b[m\t" $1 }')

target=$(printf '%s\n%s\n' "$branches" "$tags" | grep -v '^$' \
  | fzf +s +m +e --ansi -d '\t' -n 2 --preview-window 'right:70%' \
      --preview 'git log --graph --color --date=human {2} -- | head -200') \
  || exit 1

git checkout "$@" "$(awk '{ print $2 }' <<<"$target")"
