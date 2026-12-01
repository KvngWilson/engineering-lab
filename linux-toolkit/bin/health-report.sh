#!/usr/bin/env bash
set -euo pipefail
printf '=== Host health report: %s ===\n' "$(date -u +%FT%TZ)"
printf '\n--- System ---\n'; uname -srmo; uptime
printf '\n--- Memory ---\n'; free -h
printf '\n--- Filesystems ---\n'; df -hT -x tmpfs -x devtmpfs
printf '\n--- Highest CPU processes ---\n'; ps -eo pid,comm,%cpu,%mem --sort=-%cpu | sed -n '1,11p'
printf '\n--- Failed systemd units ---\n'
if command -v systemctl >/dev/null && [[ -d /run/systemd/system ]]; then systemctl --failed --no-pager; else echo 'systemd unavailable'; fi
printf '\n--- Listening sockets ---\n'; if command -v ss >/dev/null; then ss -lntu; else echo 'ss unavailable'; fi
