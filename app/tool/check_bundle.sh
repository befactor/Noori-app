#!/usr/bin/env bash
# The bundle must be signed with the upload key and not with the debug key, or Google Play refuses it.
set -euo pipefail
f=build/app/outputs/bundle/release/app-release.aab
who=$(keytool -printcert -jarfile "$f" | grep -m1 -i 'owner')
echo "$f: $(du -h "$f" | cut -f1); $who"
if echo "$who" | grep -q 'Android Debug'; then echo 'signed with the debug key' >&2; exit 1; fi
