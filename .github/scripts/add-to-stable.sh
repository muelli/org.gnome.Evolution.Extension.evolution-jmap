#!/bin/bash
# SPDX-FileCopyrightText: 2026 Tobias Mueller <muelli@cryptobitch.de>
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Adds the newest build in a repo to the repo of the final releases. The new commit
# follows the last final release, not the last candidate.
# usage: add-to-stable.sh <built-repo> <stable-repo> [gpg-key]
set -euo pipefail
usage="usage: add-to-stable.sh <built-repo> <stable-repo> [gpg-key]"
built=${1:?$usage} stable=${2:?$usage} key=${3:-}
sign=()
[ -z "$key" ] || sign=(--gpg-sign="$key")

# A ref allows no dash before its last part, hence the underscore.
for id in org.gnome.Evolution.Extension.evolution-jmap \
  org.gnome.Evolution.Extension.evolution_jmap.Debug; do
  ref=runtime/$id/x86_64/stable
  flatpak build-commit-from --no-update-summary --src-repo="$built" --src-ref="$ref" \
    "${sign[@]}" "$stable" "$ref"
done
