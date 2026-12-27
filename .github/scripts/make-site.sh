#!/bin/bash
# SPDX-FileCopyrightText: 2026 Tobias Mueller <muelli@cryptobitch.de>
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Writes the .flatpakrepo, .flatpakref, landing page and Evolution commit for the Pages site.
# usage: make-site.sh <site-dir> <base-url> <gpg-public-key-file> <evolution-commit>
set -euo pipefail
usage="usage: make-site.sh <site-dir> <base-url> <gpg-public-key-file> <evolution-commit>"
site=${1:?$usage} base=${2:?$usage} key=${3:?$usage} commit=${4:?$usage}

# The repo is never published unsigned.
[ -s "$key" ] || { echo "make-site.sh: no public key in $key" >&2; exit 1; }
gpg_key=$(base64 -w0 "$key")
ext=org.gnome.Evolution.Extension.evolution-jmap
title="evolution-jmap (test builds)"

cat > "$site/evolution-jmap.flatpakrepo" <<REPO
[Flatpak Repo]
Title=$title
Url=$base/repo/
Homepage=$base/
Comment=Unofficial test builds of evolution-jmap
DefaultBranch=stable
GPGKey=$gpg_key
REPO

cat > "$site/evolution-jmap.flatpakref" <<REF
[Flatpak Ref]
Title=$title
Name=$ext
Branch=stable
Url=$base/repo/
SuggestRemoteName=evolution-jmap
IsRuntime=true
RuntimeRepo=https://dl.flathub.org/repo/flathub.flatpakrepo
GPGKey=$gpg_key
REF

cat > "$site/index.html" <<HTML
<!doctype html>
<meta charset="utf-8">
<title>$title</title>
<h1>$title</h1>
<p>JMAP support for Evolution from Flathub. Unofficial builds, may contain release candidates.</p>
<pre>
flatpak remote-add --user --if-not-exists evolution-jmap $base/evolution-jmap.flatpakrepo
flatpak install --user evolution-jmap $ext
flatpak kill org.gnome.Evolution
</pre>
<p><a href="evolution-jmap.flatpakref">evolution-jmap.flatpakref</a></p>
<p><a href="https://github.com/muelli/evolution-jmap">Source and bug reports</a></p>
HTML

printf '%s\n' "$commit" > "$site/evolution-commit.txt"
