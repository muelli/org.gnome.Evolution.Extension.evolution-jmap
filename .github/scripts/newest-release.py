#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Tobias Mueller <muelli@cryptobitch.de>
# SPDX-License-Identifier: AGPL-3.0-or-later
"""Prints the newest release tag of evolution-jmap if the manifest is older.
With --final, prints the newest release that is not a candidate.

usage: newest-release.py <manifest> < releases.json
       newest-release.py --final < releases.json
releases.json is the answer of the GitHub API for the releases.
"""

import json
import re
import sys


def key(tag):
    """The sort key of a plugin tag, or None. A candidate sorts below its release."""
    match = re.fullmatch(r"v(\d+)\.(\d+)\.(\d+)(?:-rc(\d+))?", tag)
    if not match:
        return None
    major, minor, patch, candidate = match.groups()
    number = int(candidate) if candidate else float("inf")
    return int(major), int(minor), int(patch), number


def newer(current, releases):
    if key(current) is None:
        raise ValueError(f"cannot compare the tag of the manifest: {current}")
    tags = [r["tag_name"] for r in releases if not r["draft"] and key(r["tag_name"])]
    newest = max(tags, key=key, default=current)
    return newest if key(newest) > key(current) else None


def newest_final(releases):
    tags = [r["tag_name"] for r in releases if not r["draft"] and key(r["tag_name"])]
    return max((t for t in tags if "-rc" not in t), key=key, default=None)


def main():
    if sys.argv[1] == "--final":
        print(newest_final(json.load(sys.stdin)) or "", end="")
        return
    manifest = open(sys.argv[1], encoding="utf-8").read()
    current = re.search(r"^ *tag: (\S+)$", manifest, re.M).group(1)
    print(newer(current, json.load(sys.stdin)) or "", end="")


if __name__ == "__main__":
    main()
