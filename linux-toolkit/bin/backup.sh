#!/usr/bin/env bash
set -euo pipefail
umask 077
[[ $# == 2 ]] || { echo 'Usage: backup.sh SOURCE_DIRECTORY BACKUP_DIRECTORY' >&2; exit 2; }
src=$(realpath -e -- "$1")
[[ -d "$src" && "$src" != / ]] || exit 2
mkdir -p -- "$2"
dst=$(realpath -e -- "$2")
[[ "$dst/" != "$src/"* ]] || { echo 'Backup destination must be outside source' >&2; exit 2; }
archive=$(mktemp "$dst/backup-$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX.tar.gz")
trap 'rm -f -- "$archive" "$archive.sha256"' ERR
tar -czf "$archive" -C "$src" .
(cd "$dst"; sha256sum -- "${archive##*/}" > "${archive##*/}.sha256")
printf '%s\n' "$archive"
