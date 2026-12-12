#!/bin/bash
# shot.sh name [args...]: launch Draft with the given defaults and save a picture
U=6BBE42A1-75A6-4061-B0AB-3D30B41E3393; cd "${TMPDIR:-/tmp}"; mkdir -p out; n=$1; shift
xcrun simctl launch --terminate-running-process $U com.ahmad.SpendWiseDraft "$@" >/dev/null 2>&1
perl -e 'select(undef,undef,undef,3.0)'
xcrun simctl io $U screenshot out/$n.png >/dev/null 2>&1; sips -Z 1000 out/$n.png --out out/${n}_s.png >/dev/null
