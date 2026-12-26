#!/bin/bash
# Executed inside the running Moodle web container with a terminal.
set -euo pipefail
export LC_ALL=C
[[ -t 0 ]] || { echo 'Run admin-reset from an interactive terminal.' >&2; exit 1; }

printf 'New password for admin: ' >&2
IFS= read -rs password || exit 1
printf '\n' >&2
# Moodle's CLI trims input and reads at most 2048 bytes.
if [[ -z "$password" || "$password" == [[:space:]]* || "$password" == *[[:space:]] || ${#password} -ge 2048 ]]; then
    echo 'Enter a nonempty password under 2048 bytes without leading or trailing whitespace.' >&2
    exit 1
fi
printf 'Confirm new password: ' >&2
IFS= read -rs confirmation || exit 1
printf '\n' >&2
if [[ "$password" != "$confirmation" ]]; then
    echo 'Passwords do not match.' >&2
    exit 1
fi

printf '%s\n' "$password" | php /var/www/html/admin/cli/reset_password.php --username=admin
