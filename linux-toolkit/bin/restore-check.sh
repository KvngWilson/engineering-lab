#!/usr/bin/env bash
set -euo pipefail
[[ $# == 1 ]] || { echo 'Usage: restore-check.sh ARCHIVE' >&2; exit 2; }
archive=$(realpath -e -- "$1")
(cd "$(dirname "$archive")"; sha256sum -c -- "${archive##*/}.sha256")
tar -tzf "$archive"
echo 'Checksum and archive listing verified; no files extracted.'
