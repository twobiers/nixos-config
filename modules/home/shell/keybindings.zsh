# GUI-style line editing on top of the emacs keymap.
#
#   Shift + ←/→/Home/End      select by character / to line start or end
#   Shift + Ctrl + ←/→        select by word
#   ←/→, Ctrl + ←/→, Home/End move and drop the selection
#   typing, pasting           replace the selection
#   Del, Backspace            delete the selection (or one character)
#   Ctrl + Del / Backspace    delete a word
#   Ctrl + A                  select the whole line
#
# → / End accept an autosuggestion and Ctrl + → accepts its next word; the
# widgets are registered with zsh-autosuggestions in default.nix.

zmodload zsh/complist # provides the menuselect keymap

# select-<w>: start or extend the selection, then run <w>.
# deselect-<w>: drop the selection, then run <w>.
# Each gets its own function body: plugins re-register widgets under other
# names, so the target can't be derived from $WIDGET.
for w in backward-char forward-char backward-word forward-word beginning-of-line end-of-line; do
  functions[_gui-select-$w]="(( REGION_ACTIVE )) || zle set-mark-command; zle $w -- \"\$@\""
  functions[_gui-deselect-$w]="REGION_ACTIVE=0; zle $w -- \"\$@\""
  zle -N select-$w _gui-select-$w
  zle -N deselect-$w _gui-deselect-$w
done

# gui-<w>: delete the selection if there is one, otherwise run <w>.
for w in delete-char backward-delete-char; do
  functions[_gui-$w]="if (( REGION_ACTIVE )); then zle kill-region; else zle $w -- \"\$@\"; fi"
  zle -N gui-$w _gui-$w
done
unset w

# Typing or pasting over a selection replaces it.
function _gui-self-insert { (( REGION_ACTIVE )) && zle kill-region; zle .self-insert -- "$@" }
function _gui-paste       { (( REGION_ACTIVE )) && zle kill-region; zle .bracketed-paste -- "$@" }
zle -N self-insert _gui-self-insert
zle -N bracketed-paste _gui-paste

function _gui-select-all { MARK=0; CURSOR=$#BUFFER; REGION_ACTIVE=1 }
zle -N gui-select-all _gui-select-all

# Bind a widget to every sequence terminals commonly send for a key.
function _gui-bind {
  local widget=$1 seq; shift
  for seq in "$@"; do [[ -n $seq ]] && bindkey -M emacs "$seq" $widget; done
}

_gui-bind select-backward-char        '^[[1;2D' "${terminfo[kLFT]}"
_gui-bind select-forward-char         '^[[1;2C' "${terminfo[kRIT]}"
_gui-bind select-beginning-of-line    '^[[1;2H' "${terminfo[kHOM]}"
_gui-bind select-end-of-line          '^[[1;2F' "${terminfo[kEND]}"
_gui-bind select-backward-word        '^[[1;6D'
_gui-bind select-forward-word         '^[[1;6C'

_gui-bind deselect-backward-char      '^[[D' '^[OD'
_gui-bind deselect-forward-char       '^[[C' '^[OC'
_gui-bind deselect-backward-word      '^[[1;5D'
_gui-bind deselect-forward-word       '^[[1;5C'
_gui-bind deselect-beginning-of-line  '^[[H' '^[OH' '^[[1~' "${terminfo[khome]}"
_gui-bind deselect-end-of-line        '^[[F' '^[OF' '^[[4~' "${terminfo[kend]}"

_gui-bind gui-delete-char             '^[[3~' "${terminfo[kdch1]}"
_gui-bind gui-backward-delete-char    '^?'
_gui-bind kill-word                   '^[[3;5~'
_gui-bind backward-kill-word          '^H'
_gui-bind gui-select-all              '^A'

# Enter in the completion menu runs the command right away.
bindkey -M menuselect '^M' accept-line

unfunction _gui-bind
