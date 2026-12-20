# mono-picker - zsh integration
#
# A subprocess cannot change its parent shell's working directory, so the `cd`
# has to happen in a shell widget. Source this file from your ~/.zshrc:
#
#     source /path/to/fuzzy-mono/mono-picker.zsh
#
# It binds Alt-Shift-M by default. To use a different key, set MONO_PICKER_KEY
# to a `bindkey`-style sequence before sourcing (e.g. '^[m' for Alt-m, '^o'
# for Ctrl-o):
#
#     MONO_PICKER_KEY='^o' source /path/to/fuzzy-mono/mono-picker.zsh

# Run the picker, cd into the chosen directory, then refresh the prompt so any
# git/cwd info re-renders.
function fzf-mono-cd() {
  emulate -L zsh
  local dir
  dir=$(mono-picker) || { zle reset-prompt; return }
  [[ -n $dir && -d $dir ]] && builtin cd -- "$dir"
  local precmd
  for precmd in $precmd_functions; do "$precmd"; done
  zle reset-prompt
}
zle -N fzf-mono-cd

# Bind on the main keymap (covers both emacs and vi-insert). vi users who also
# want it in command mode can add:  bindkey -M vicmd "$MONO_PICKER_KEY" fzf-mono-cd
bindkey "${MONO_PICKER_KEY:-^[M}" fzf-mono-cd
