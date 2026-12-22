# SPDX-License-Identifier: GPL-2.0
#
# Start tmux-desktop.service and attach to its session when opening a terminal.
# Not used by default. To enable it on a machine, install the service once:
#	systemctl --user link ~/.tools/tmux/tmux-desktop.service
# and add this to ~/.customrc:
#	. "$HOME/.tools/tmux/tmux-desktop.sh"

if [ -x "$(command -v tmux)" ] && [ -n "${DISPLAY}" ] && [ -z "${TMUX}" ]; then
	if ! systemctl --user is-active --quiet tmux-desktop.service; then
		systemctl --user start tmux-desktop.service
	fi

	if ! tmux ls | grep $USER | grep -q attached; then
		tmux attach-session -t "${USER}" >/dev/null 2>&1
	fi
fi

