#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Tobias Mueller <muelli@cryptobitch.de>
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Points the manifest at a release tag and regenerates cargo-sources.json.
# Needs git, python3 with venv, and network.
#
# Usage: ./update-sources.sh <tag>
set -euo pipefail

[[ $# -eq 1 ]] || { echo "usage: $0 <tag>" >&2; exit 1; }
tag="$1"

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
manifest="${dir}/org.gnome.Evolution.Extension.evolution-jmap.yml"
repo_url="https://github.com/muelli/evolution-jmap.git"
tools_url="https://github.com/flatpak/flatpak-builder-tools"
tools_commit="74697c75b630d7330e77250fc13cb5ea688d9479"

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

# An annotated tag has a second "^{}" line with the commit. It sorts last.
commit="$(git ls-remote "${repo_url}" "refs/tags/${tag}" "refs/tags/${tag}^{}" |
	sort -k2 | tail -n 1 | cut -f1)"
[[ -n "${commit}" ]] || { echo "$0: no tag ${tag} in ${repo_url}" >&2; exit 1; }

git init -q "${tmp}/src"
git -C "${tmp}/src" fetch -q --depth 1 "${repo_url}" "${commit}"
git -C "${tmp}/src" show FETCH_HEAD:rust/Cargo.lock >"${tmp}/Cargo.lock"

git init -q "${tmp}/tools"
git -C "${tmp}/tools" fetch -q --depth 1 "${tools_url}" "${tools_commit}"
git -C "${tmp}/tools" checkout -q FETCH_HEAD

python3 -m venv "${tmp}/venv"
"${tmp}/venv/bin/pip" install -q --no-cache-dir \
	'aiohttp>=3.9.5,<4' 'PyYAML>=6.0.2,<7' 'tomlkit>=0.13.3,<1'
"${tmp}/venv/bin/python" "${tmp}/tools/cargo/flatpak-cargo-generator.py" \
	"${tmp}/Cargo.lock" -o "${tmp}/cargo-sources.json"
echo >>"${tmp}/cargo-sources.json"

sed -e "s|^\( *tag: \).*|\1${tag}|" -e "s|^\( *commit: \).*|\1${commit}|" \
	"${manifest}" >"${tmp}/manifest.yml"

cp "${tmp}/cargo-sources.json" "${dir}/cargo-sources.json"
cp "${tmp}/manifest.yml" "${manifest}"
echo "Updated to ${tag} (${commit})"
