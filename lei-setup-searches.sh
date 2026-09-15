#!/bin/sh

# SPDX-License-Identifier:	GPL-2.0

# Re-create my lei saved searches on a new box.
# Run "lei up --all" afterwards (or from cron) to refresh them.

set -e

if ! command -v lei >/dev/null 2>&1; then
	echo "error: lei not found in PATH" >&2
	exit 1
fi

MAIL="$HOME/Mail"

save() {
	out="$1"; shift
	lei q -I https://lore.kernel.org/all/ --threads --dedupe=mid \
		-o "maildir:$MAIL/$out" "$@"
}

# Everything from Analog Devices folks, except linux-iio traffic and my own mail
save linux-analog \
	'(f:analog.com AND NOT tc:linux-iio@vger.kernel.org AND NOT f:nuno.sa@analog.com AND NOT f:devnull+nuno.sa.analog.com@kernel.org) AND rt:3.weeks.ago..'

# The linux-iio list
save linux-iio \
	'l:linux-iio@vger.kernel.org AND rt:3.weeks.ago..'

# Threads I'm involved in (as author or Cc), minus linux-iio
save linux-threads \
	'f:nuno.sa@analog.com AND rt:2.months.ago.. OR ( f:devnull+nuno.sa.analog.com@kernel.org OR a:noname.nuno@gmail.com OR ( tc:nuno.sa@analog.com AND NOT tc:linux-iio@vger.kernel.org )) AND rt:3.weeks.ago..'
