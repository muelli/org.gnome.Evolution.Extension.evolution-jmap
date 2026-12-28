#!/bin/bash
# SPDX-FileCopyrightText: 2026 Tobias Mueller <muelli@cryptobitch.de>
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Writes the .flatpakrepo and .flatpakref files, the landing page and the state files for the
# Pages site. The state files tell the next run what is published.
# usage: make-site.sh <site-dir> <base-url> <gpg-public-key-file> <evolution-commit> \
#          <stable-version> <stable-evolution-commit>
set -euo pipefail
usage="usage: make-site.sh <site-dir> <base-url> <gpg-public-key-file> <evolution-commit> <stable-version> <stable-evolution-commit>"
site=${1:?$usage} base=${2:?$usage} key=${3:?$usage} commit=${4:?$usage}
stable_version=${5:?$usage} stable_commit=${6:?$usage}

# The repo is never published unsigned.
[ -s "$key" ] || { echo "make-site.sh: no public key in $key" >&2; exit 1; }
gpg_key=$(base64 -w0 "$key")
ext=org.gnome.Evolution.Extension.evolution-jmap

# channel <remote-name> <repo-path> <title> <comment>
channel() {
  cat > "$site/$1.flatpakrepo" <<REPO
[Flatpak Repo]
Title=$3
Url=$base/$2/
Homepage=$base/
Comment=$4
DefaultBranch=stable
GPGKey=$gpg_key
REPO
  cat > "$site/$1.flatpakref" <<REF
[Flatpak Ref]
Title=$3
Name=$ext
Branch=stable
Url=$base/$2/
SuggestRemoteName=$1
IsRuntime=true
RuntimeRepo=https://dl.flathub.org/repo/flathub.flatpakrepo
GPGKey=$gpg_key
REF
}

channel evolution-jmap repo "evolution-jmap (test builds)" "Unofficial test builds of evolution-jmap"
channel evolution-jmap-stable stable/repo "evolution-jmap" "Unofficial builds of the evolution-jmap releases"

cat > "$site/index.html" <<HTML
<!doctype html>
<meta charset="utf-8">
<title>evolution-jmap</title>
<h1>evolution-jmap</h1>
<p>JMAP support for Evolution from Flathub. Unofficial builds. Use one of the two repositories.</p>
<h2>Releases</h2>
<pre>
flatpak remote-add --user --if-not-exists evolution-jmap-stable $base/evolution-jmap-stable.flatpakrepo
flatpak install --user evolution-jmap-stable $ext
flatpak kill org.gnome.Evolution
</pre>
<p><a href="evolution-jmap-stable.flatpakref">evolution-jmap-stable.flatpakref</a></p>
<h2>Releases and release candidates</h2>
<pre>
flatpak remote-add --user --if-not-exists evolution-jmap $base/evolution-jmap.flatpakrepo
flatpak install --user evolution-jmap $ext
flatpak kill org.gnome.Evolution
</pre>
<p><a href="evolution-jmap.flatpakref">evolution-jmap.flatpakref</a></p>
<p><a href="https://github.com/muelli/evolution-jmap">Source and bug reports</a></p>
HTML

printf '%s\n' "$commit" > "$site/evolution-commit.txt"
printf '%s\n' "$stable_commit" > "$site/stable/evolution-commit.txt"
printf '%s\n' "$stable_version" > "$site/stable/version.txt"
