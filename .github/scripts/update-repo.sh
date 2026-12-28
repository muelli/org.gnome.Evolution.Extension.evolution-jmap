#!/bin/bash
# SPDX-FileCopyrightText: 2026 Tobias Mueller <muelli@cryptobitch.de>
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Keeps older versions of the extension in the repo, and makes a delta from each of them
# to the newest version. The debug extension is large, so only its newest version stays.
# usage: [TITLE=...] update-repo.sh <repo> <number-of-older-versions> [gpg-key]
set -euo pipefail
usage="usage: update-repo.sh <repo> <number-of-older-versions> [gpg-key]"
repo=${1:?$usage} keep=${2:?$usage} key=${3:-}
ref=runtime/org.gnome.Evolution.Extension.evolution-jmap/x86_64/stable
update=(flatpak build-update-repo --title="${TITLE:-evolution-jmap (test builds)}")
[ -z "$key" ] || update+=(--gpg-sign="$key")

ostree prune --repo="$repo" --refs-only --depth=0 --retain-branch-depth="$ref=$keep"

# This makes the deltas for a first install and from the previous version, and deletes the others.
"${update[@]}" --generate-static-deltas --static-delta-ignore-ref='*.Debug' "$repo"

new=$(ostree rev-parse --repo="$repo" "$ref")
for old in $(ostree log --repo="$repo" "$ref" | awk '/^commit / {print $2}' | tail -n +3); do
  ostree static-delta generate --repo="$repo" --if-not-exists --from="$old" --to="$new"
done

# Without --generate-static-deltas this only lists the new deltas in the summary.
"${update[@]}" "$repo"
