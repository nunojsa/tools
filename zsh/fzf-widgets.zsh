# SPDX-License-Identifier: GPL-2.0
#
# fzf ZLE widgets:
#   Ctrl+Alt+F - search files/directories
#                Enter opens the selection in $EDITOR, Alt+Enter inserts the path
#   Ctrl+Alt+L - search git log
#                Alt+Enter toggles a full-window diff, Alt+Up/Down scroll it
#                (in the full-window diff, Up/Down/PgUp/PgDn scroll it too)
#   Ctrl+Alt+V - search shell variables
#
# Copied from omarchy-zsh 1.5.0 (/usr/share/omarchy-zsh/shell/zoptions, the
# "fzf ZLE widgets" block), re-indented with tabs. To check for upstream changes:
#   diff <(sed -n "/^# fzf ZLE widgets/,/^# Plugins/p" /usr/share/omarchy-zsh/shell/zoptions | sed "\$d" | unexpand -t2 --first-only) <(tail -n +12 ~/.tools/zsh/fzf-widgets.zsh)

# fzf ZLE widgets
if command -v fzf &>/dev/null; then
	# fzf file/directory search widget (Ctrl+Alt+F)
	fzf-file-widget() {
		local fd_cmd=$(command -v fdfind || command -v fd || echo "fd")
		local current_token="${LBUFFER##* }"
		local expanded_token=""
		if [[ -n "$current_token" ]]; then
			expanded_token=$(eval echo "$current_token" 2>/dev/null || echo "$current_token")
		fi

		# --expect prints the key that ended fzf (empty for Enter) on the first line
		local out prefix=""
		if [[ "$expanded_token" == */ ]] && [[ -d "$expanded_token" ]]; then
			prefix="$expanded_token"
			out=$($fd_cmd --color=always --base-directory="$expanded_token" 2>/dev/null | \
				fzf --multi --ansi --expect=alt-enter --prompt="Directory $expanded_token> " \
					--preview="[[ -d $expanded_token{} ]] && ls -lah $expanded_token{} || bat --color=always --style=numbers $expanded_token{} 2>/dev/null || cat $expanded_token{}")
		else
			out=$($fd_cmd --color=always 2>/dev/null | \
				fzf --multi --ansi --expect=alt-enter --prompt="Directory> " --query="$expanded_token" \
					--preview="[[ -d {} ]] && ls -lah {} || bat --color=always --style=numbers {} 2>/dev/null || cat {}")
		fi

		local -a lines=("${(@f)out}")
		local key="${lines[1]}"
		local -a picks=("${(@)lines[2,-1]}")
		picks=("${(@)picks:#}")
		if (( ${#picks} )); then
			[[ -n "$prefix" ]] && picks=("${prefix}"${^picks})
			if [[ "$key" == alt-enter ]]; then
				LBUFFER="${LBUFFER%$current_token}${(j: :)${(q)picks}} "
			else
				zle -I
				${=${EDITOR:-nvim}} "${picks[@]}" </dev/tty
			fi
		fi
		zle reset-prompt
	}
	zle -N fzf-file-widget
	bindkey '^[^F' fzf-file-widget  # Ctrl+Alt+F

	# fzf git log search widget (Ctrl+Alt+L)
	fzf-git-log-widget() {
		if ! git rev-parse --git-dir >/dev/null 2>&1; then
			echo "Not in a git repository." >&2
			return 1
		fi

		# True while the diff fills the window (Alt+Enter): arrows then scroll it
		local full='[ $((FZF_PREVIEW_COLUMNS * 4)) -gt $((FZF_COLUMNS * 3)) ]'

		local selected
		selected=$(git log --no-show-signature --color=always \
			--format='%C(bold blue)%h%C(reset) - %C(cyan)%ad%C(reset) %C(yellow)%d%C(reset) %C(normal)%s%C(reset)  %C(dim normal)[%an]%C(reset)' \
			--date=short | \
			fzf --ansi --multi --scheme=history --prompt="Git Log> " \
				--preview='git show --color=always --stat --patch {1}' \
				--preview-window=right:50%:wrap \
				--bind 'alt-enter:change-preview-window(99%|)' \
				--bind 'alt-down:preview-half-page-down,alt-up:preview-half-page-up' \
				--bind "up:transform:$full && echo preview-up || echo up" \
				--bind "down:transform:$full && echo preview-down || echo down" \
				--bind "page-up:transform:$full && echo preview-page-up || echo page-up" \
				--bind "page-down:transform:$full && echo preview-page-down || echo page-down" | \
			awk '{print $1}' | \
			xargs -I {} git rev-parse {} 2>/dev/null | \
			tr '\n' ' ')

		if [[ -n "$selected" ]]; then
			LBUFFER="${LBUFFER}${selected}"
		fi
		zle reset-prompt
	}
	zle -N fzf-git-log-widget
	bindkey '^[^L' fzf-git-log-widget  # Ctrl+Alt+L

	# fzf variables search widget (Ctrl+Alt+V)
	fzf-variables-widget() {
		local current_token="${LBUFFER##* }"
		local cleaned_token="${current_token#\$}"

		local selected
		selected=$(typeset -p | awk '{print $1, $2}' | sort -u | awk '{print $2}' | \
			fzf --multi --prompt="Variables> " --preview-window=wrap \
				--preview='echo {} && typeset -p {} 2>/dev/null || echo "No details available"' \
				--query="$cleaned_token")

		if [[ -n "$selected" ]]; then
			if [[ "$current_token" == \$* ]]; then
				selected="\$${selected}"
			fi
			LBUFFER="${LBUFFER%$current_token}${selected} "
		fi
		zle reset-prompt
	}
	zle -N fzf-variables-widget
	bindkey '^[^V' fzf-variables-widget  # Ctrl+Alt+V
fi

