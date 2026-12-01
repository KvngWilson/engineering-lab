#!/usr/bin/env bash
set -euo pipefail
threshold=${1:-85}
[[ "$threshold" =~ ^[0-9]{1,3}$ ]] && ((10#$threshold >= 1 && 10#$threshold <= 100)) || exit 2
df -P -x tmpfs -x devtmpfs | awk -v limit="$threshold" 'NR>1 {p=$5; sub(/%/,"",p); if(p>=limit){print "WARNING",$0; bad=1}} END{exit bad?1:0}'
