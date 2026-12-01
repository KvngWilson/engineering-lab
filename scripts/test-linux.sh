#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/source" "$tmp/dest" "$tmp/restore"
printf 'test backup\n' > "$tmp/source/file.txt"
archive=$(bash "$ROOT/linux-toolkit/bin/backup.sh" "$tmp/source" "$tmp/dest")
bash "$ROOT/linux-toolkit/bin/restore-check.sh" "$archive"
tar -xzf "$archive" -C "$tmp/restore"
cmp "$tmp/source/file.txt" "$tmp/restore/file.txt"
if bash "$ROOT/linux-toolkit/bin/backup.sh" "$tmp/source" "$tmp/source/nested"; then
    echo 'Nested backup should have failed' >&2; exit 1
fi
printf x >> "$archive"
if bash "$ROOT/linux-toolkit/bin/restore-check.sh" "$archive"; then
    echo 'Corrupt backup should have failed' >&2; exit 1
fi
echo 'Backup, restore, destination safety and corruption tests passed.'
