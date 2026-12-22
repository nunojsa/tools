# SPDX-License-Identifier: GPL-2.0
#
# Omarchy integration for zsh. Does nothing on machines without Omarchy.
#
# Everything is sourced from upstream files, so nothing here needs syncing:
#  - env, aliases and functions come from Omarchy's own bash config (zsh compatible
#    and always current with the installed omarchy package)
#  - tool init (mise, zoxide, fzf key bindings, starship, try) comes from the
#    omarchy-zsh package, the zsh-specific counterpart of bash/init
#
# omarchy-zsh's zoptions is deliberately NOT sourced: history, completion and key
# bindings are handled by zsh-history.zsh and zsh-complete.zsh.

[[ -r /usr/share/omarchy/default/bash/envs ]] || return

source /usr/share/omarchy/default/bash/envs
source /usr/share/omarchy/default/bash/aliases
source /usr/share/omarchy/default/bash/functions

[[ -r /usr/share/omarchy-zsh/shell/inits ]] && source /usr/share/omarchy-zsh/shell/inits
