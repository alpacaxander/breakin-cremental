#!/usr/bin/env bash
# Runs Godot on this checkout with user:// moved inside it (tests/out/user), so worktrees that run at the same
# time never share a save, a log or a shader cache, and nothing here can touch the player's real files.
#
#   tests/run.sh import             import assets. Run it once in a new checkout and after adding files
#   tests/run.sh test [case...]     the headless self-check: ok or FAIL lines, exit 1 on a failure
#   tests/run.sh boot               the main scene, headless, for 5 seconds; exit 1 on any error
#   tests/run.sh shots [list...]    screenshots into tests/out/shots/ (see tests/shots.gd)
#   tests/run.sh bot [args...]      the balance bot, tests/balance.tscn, headless
#   tests/run.sh export [linux|windows|web|all]   release builds into build/<platform>/, with the licence texts beside them
#   tests/run.sh <godot args...>    anything else goes to godot as it is
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
export XDG_DATA_HOME="$root/tests/out/user"
mkdir -p "$XDG_DATA_HOME"

# Godot and xvfb-run come from the Nix dev shell; use it unless we are already inside it.
shell=()
command -v godot >/dev/null || shell=(nix develop "$root" -c)
godot=("${shell[@]}" godot --path "$root")

# Runs a command, shows its output, and fails if Godot logged an error (Godot itself still exits 0 on those).
# The SDL joypad driver's failure to open a device that reconnected mid-frame is the host's, not ours (see
# ErrorCount in tests/test.gd), so it is let through.
clean() {
	local out status=0
	out=$("$@" 2>&1) || status=$?
	printf '%s\n' "$out"
	if grep -E '^(SCRIPT )?ERROR' <<<"$out" | grep -vE '^ERROR: Error opening (gamepad|joystick) at index' >/dev/null; then
		echo "run.sh: errors above" >&2
		return 1
	fi
	return $status
}

cmd=${1:-}
shift || true
case "$cmd" in
	import) clean "${godot[@]}" --headless --import ;;
	test) exec "${godot[@]}" --headless res://tests/test.tscn -- "$@" ;;
	boot) clean "${godot[@]}" --headless --max-fps 60 --quit-after 300 ;;
	shots) clean "${shell[@]}" xvfb-run -a godot --path "$root" --display-driver x11 --fixed-fps 60 res://tests/shots.tscn -- "$@" ;;
	bot) exec "${godot[@]}" --headless res://tests/balance.tscn -- "$@" ;;
	export)
		# The templates, patchelf and the shell's glibc come from the dev shell (flake.nix), so run inside it.
		[[ -n ${GODOT_EXPORT_TEMPLATES:-} ]] || exec nix develop "$root" -c "$0" export "$@"
		# Linking the templates into our own user dir keeps $HOME untouched. The editor may have made an empty one.
		mkdir -p "$XDG_DATA_HOME/godot" && rm -rf "$XDG_DATA_HOME/godot/export_templates"
		ln -s "$GODOT_EXPORT_TEMPLATES" "$XDG_DATA_HOME/godot/export_templates"
		for platform in $([[ ${1:-all} == all ]] && echo linux windows web || echo "$1"); do
			case $platform in linux) preset=Linux ;; windows) preset=Windows ;; web) preset=Web ;; *) echo "run.sh: no platform $platform" >&2; exit 1 ;; esac
			out="$root/build/$platform"
			rm -rf "$out" && mkdir -p "$out/licences" && touch "$root/build/.gdignore"
			clean "${godot[@]}" --headless --quiet --export-release "$preset"
			clean "${godot[@]}" --headless --quiet -s res://licences/godot.gd -- "$out/licences/godot.txt"
			for font in "$root"/assets/fonts/*/; do cp "$font/OFL.txt" "$out/licences/$(basename "$font")-OFL.txt"; done
			ls -R "$out"
		done
		[[ ${1:-all} =~ ^(linux|all)$ && -f $root/build/linux/breakin-cremental.x86_64 ]] || exit 0  # the web build is checked by hand (docs/architecture.md)
		# Runs the Linux build for 5 seconds, failing on any error, with tests/export.gd added as an autoload by an
		# override.cfg beside it: it checks every kind and upgrade loads and that src/debug/ and the Admin panel are out.
		# ponytail: NixOS runs no generic Linux binary, so this runs a copy pointed at the shell's glibc, headless; on
		# another distro the build runs as it is. A window under xvfb would also need the X11 and GL libraries found.
		run=$(mktemp -d)
		cp "$root/build/linux/breakin-cremental.x86_64" "$run/" && ln -s "$root/build/linux/breakin-cremental.pck" "$run/"
		patchelf --set-interpreter "$(cat "$NIX_CC/nix-support/dynamic-linker")" "$run/breakin-cremental.x86_64"
		printf '[autoload]\n\nExportCheck="*%s/tests/export.gd"\n' "$root" >"$run/override.cfg"
		kinds=$(ls "$root"/data/kinds/*.tres | wc -l) upgrades=$(ls "$root"/data/upgrades/*.tres | wc -l)
		status=0
		clean "$run/breakin-cremental.x86_64" --headless --max-fps 60 --quit-after 300 -- "$kinds" "$upgrades" >"$run/log" || status=1
		cat "$run/log"
		grep -qx ok "$run/log" || { echo "run.sh: the release check failed or did not run" >&2; status=1; }
		rm -rf "$run"
		exit $status ;;
	*) exec "${godot[@]}" ${cmd:+"$cmd"} "$@" ;;
esac
