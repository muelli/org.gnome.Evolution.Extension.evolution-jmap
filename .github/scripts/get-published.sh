#!/bin/bash
# SPDX-FileCopyrightText: 2026 Tobias Mueller <muelli@cryptobitch.de>
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Copies the published repo, or makes an empty one if nothing is published there.
# A delta needs the older versions. The debug extension is large and gets no deltas.
# usage: get-published.sh <repo-url> <repo> <number-of-older-versions> <gpg-public-key-file>
set -euo pipefail
usage="usage: get-published.sh <repo-url> <repo> <number-of-older-versions> <gpg-public-key-file>"
url=${1:?$usage} repo=${2:?$usage} keep=${3:?$usage} key=${4:?$usage}
ref=runtime/org.gnome.Evolution.Extension.evolution-jmap/x86_64/stable

ostree init --repo="$repo" --mode=archive-z2
code=$(curl -sS -o /dev/null -w '%{http_code}' "$url/config")
if [ "$code" = 200 ]; then
  ostree remote add --repo="$repo" --gpg-import="$key" published "$url"
  ostree pull --repo="$repo" --mirror --depth=0 published
  ostree pull --repo="$repo" --mirror --depth="$keep" published "$ref"
  ostree remote delete --repo="$repo" published
elif [ "$code" != 404 ]; then
  echo "The published repo answers with $code: $url" >&2
  exit 1
fi
