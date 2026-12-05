# List git aliases as a table.
git config --get-regexp '^alias\.' \
  | sed 's/^alias\.//' \
  | awk '{ name = $1; $1 = ""; printf "%-10s %s\n", name, substr($0, 2) }' \
  | sort \
  | less -SR
