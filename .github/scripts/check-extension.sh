#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Tobias Mueller <muelli@cryptobitch.de>
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Installs the extension from a local repo and checks it in the Evolution sandbox.
# Taken from ci/flatpak.sh in muelli/evolution-jmap.
# usage: check-extension.sh <repo-dir>
set -euo pipefail

repo=${1:?usage: check-extension.sh <repo-dir>}
app_id=org.gnome.Evolution
ext_id=org.gnome.Evolution.Extension.evolution-jmap
# A ref allows no dash before its last part, hence the underscore.
debug_id=org.gnome.Evolution.Extension.evolution_jmap.Debug
licenses="share/licenses/${ext_id}"

# Paths relative to the extension's prefix.
expected_files=(
	lib/evolution-data-server/addressbook-backends/libebookbackendjmap.so
	lib/evolution-data-server/calendar-backends/libecalbackendjmap.so
	lib/evolution-data-server/camel-providers/libcameljmap.so
	lib/evolution-data-server/camel-providers/libcameljmap.urls
	lib/evolution-data-server/registry-modules/module-jmap-backend.so
	lib/evolution/modules/module-jmap-configuration.so
	share/metainfo/org.gnome.Evolution.Extension.evolution-jmap.metainfo.xml
	"${licenses}/AGPL-3.0-or-later.txt"
	"${licenses}/copyright"
	"${licenses}/third-party-notices"
)

fail() {
	echo "check-extension.sh: $*" >&2
	exit 1
}

# A second check in the same job has a different repo.
flatpak uninstall --user --noninteractive "${ext_id}" "${debug_id}" >/dev/null 2>&1 || true
flatpak remote-delete --user --force jmap-local >/dev/null 2>&1 || true
flatpak remote-add --user --no-gpg-verify jmap-local "$(realpath "${repo}")"
flatpak install --user --noninteractive jmap-local \
	"runtime/${ext_id}/x86_64/stable" "runtime/${debug_id}/x86_64/stable"

check() {
	flatpak info --user "${ext_id}" >/dev/null 2>&1 ||
		fail "${ext_id} is not installed"

	# This command runs inside the Evolution sandbox, where the extension is
	# mounted.
	# It prints "MISSING <path>" for a missing file.
	# It prints "LDD <path>: <line>" for every unresolved library ldd finds.
	local prefix="/app/evolution/extensions/evolution-jmap"
	local report
	report="$(flatpak run --user --command=sh "${app_id}" -c '
		prefix="$1"
		shift
		for rel in "$@"; do
			path="${prefix}/${rel}"
			if [ ! -f "${path}" ]; then
				echo "MISSING ${rel}"
				continue
			fi
			case "${rel}" in
			*.so)
				ldd "${path}" 2>&1 | grep -F "not found" |
					sed "s|^|LDD ${rel}: |"
				;;
			esac
		done
		echo DONE
	' sh "${prefix}" "${expected_files[@]}")" ||
		fail "could not run a shell inside the ${app_id} sandbox"

	# A shell that dies early prints nothing. That case must not count as a
	# pass.
	grep -qx DONE <<<"${report}" || fail "the sandbox check did not finish: ${report}"
	if grep -v -x DONE <<<"${report}" | grep -q .; then
		grep -v -x DONE <<<"${report}" >&2
		fail "the extension payload is incomplete or links libraries the sandbox does not have"
	fi
	echo "check-extension.sh: all ${#expected_files[@]} files present, every library resolves in the ${app_id} sandbox"
	check_debug
}

# Each entry is a module and a function it exports.
# gdb must give a source line for that function.
debug_probes=(
	lib/evolution-data-server/addressbook-backends/libebookbackendjmap.so:e_module_load
	lib/evolution-data-server/calendar-backends/libecalbackendjmap.so:e_module_load
	lib/evolution-data-server/camel-providers/libcameljmap.so:camel_provider_module_init
	lib/evolution-data-server/registry-modules/module-jmap-backend.so:e_module_load
	lib/evolution/modules/module-jmap-configuration.so:e_module_load
)

check_debug() {
	flatpak info --user "${debug_id}" >/dev/null 2>&1 ||
		fail "${debug_id} is not installed"

	# The --devel flag runs the sandbox with the SDK, which has gdb and
	# readelf.
	# It prints "DEBUGINFO <path>" for a module that still has its debug
	# info, and "NOLINE <path>" when gdb finds no source line.
	local prefix="/app/evolution/extensions/evolution-jmap"
	local report
	report="$(flatpak run --user --devel --command=sh "${app_id}" -c '
		prefix="$1"
		shift
		for probe in "$@"; do
			path="${prefix}/${probe%%:*}"
			if readelf -S -W "${path}" | grep -q " \.debug_info "; then
				echo "DEBUGINFO ${probe%%:*}"
			fi
			line="$(gdb -nx -batch -ex "set debuginfod enabled off" \
				-ex "file ${path}" -ex "info line ${probe#*:}" 2>&1)"
			case "${line}" in
			*"Line "*" of \""*) ;;
			*) echo "NOLINE ${probe%%:*}: $(printf "%s\n" "${line}" | tail -n 1)" ;;
			esac
		done
		echo DONE
	' sh "${prefix}" "${debug_probes[@]}")" ||
		fail "could not run gdb inside the ${app_id} sandbox"

	grep -qx DONE <<<"${report}" || fail "the debug check did not finish: ${report}"
	if grep -v -x DONE <<<"${report}" | grep -q .; then
		grep -v -x DONE <<<"${report}" >&2
		fail "a module keeps its debug info, or gdb cannot name its source lines"
	fi
	echo "check-extension.sh: gdb names source lines in all ${#debug_probes[@]} modules through ${debug_id}"
}

check
