#!/usr/bin/env bash
# Runs Godot on this checkout with user:// moved inside it (tests/out/user), so worktrees that run at the same
# time never share a save, a log or a shader cache, and nothing here can touch the player's real files.
#
#   tests/run.sh import             import assets. Run it once in a new checkout and after adding files
#   tests/run.sh test [case...]     the headless self-check: ok or FAIL lines, exit 1 on a failure
#   tests/run.sh boot               the main scene, headless, for 5 seconds; exit 1 on any error
#   tests/run.sh shots [list...]    screenshots into tests/out/shots/ (see tests/shots.gd)
#   tests/run.sh render [list...]   marketing renders, keyed to transparent PNGs (see tests/render.gd)
#   tests/run.sh bot [args...]      the balance bot, tests/balance.tscn, headless
#   tests/run.sh clip <name> [k=v...]  records tests/clips/<name>.gd to $MEDIA/<name>.mp4 (see tests/clips.gd)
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
# ErrorCount in tests/test.gd), so it is let through, as is anything else a command adds to `ignore`.
ignore='^ERROR: Error opening (gamepad|joystick) at index'
clean() {
	local out status=0
	out=$("$@" 2>&1) || status=$?
	printf '%s\n' "$out"
	if grep -E '^(SCRIPT )?ERROR' <<<"$out" | grep -vE "$ignore" >/dev/null; then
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
	render)
		# Under Hyprland, Godot runs on the real GPU in a window on the hidden special workspace "render", so nothing
		# opens on the screen in use (toggle it with `hyprctl dispatch togglespecialworkspace render` to watch).
		# Elsewhere, on a virtual display (llvmpipe). Either way the pictures come from offscreen viewports.
		out="$root/tests/out/render" && mkdir -p "$out"
		if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
			rm -f "$out/log" "$out/status"
			cat >"$out/run.sh" <<-EOF
				cd ${root@Q} && export XDG_DATA_HOME=${XDG_DATA_HOME@Q}
				${shell[*]@Q} $(command -v godot || echo godot) --path . --display-driver x11 --audio-driver Dummy res://tests/render.tscn -- ${*@Q} >${out@Q}/log 2>&1
				echo \$? >${out@Q}/status
			EOF
			hyprctl -q dispatch exec "[workspace special:render silent] bash $out/run.sh"
			for ((i = 0; i < 1800; i++)); do [[ -f $out/status ]] && break; sleep 1; done
			[[ -f $out/status ]] || { echo "run.sh: no render after 30 minutes; see $out/log" >&2; exit 1; }
			clean cat "$out/log"
			(($(<"$out/status") == 0)) || exit "$(<"$out/status")"
		else
			clean "${shell[@]}" xvfb-run -a godot --path "$root" --display-driver x11 --audio-driver Dummy res://tests/render.tscn -- "$@"
		fi
		# Each loop's frames to an mp4 beside the stills, encoded as the clips are.
		ffmpeg=(ffmpeg) && command -v ffmpeg >/dev/null || ffmpeg=(nix develop "$root" -c ffmpeg)
		for frames in "$out"/frames/*/*/; do
			[[ -f $frames/fps ]] || continue
			mp4=$root/docs/business/media/render/$(basename "$(dirname "$frames")")/$(basename "$frames").mp4
			"${ffmpeg[@]}" -y -loglevel error -framerate "$(<"$frames/fps")" -i "$frames/%04d.png" \
				-vf scale=out_range=tv:out_color_matrix=bt709,format=yuv420p -color_range tv -colorspace bt709 \
				-color_primaries bt709 -color_trc bt709 -c:v libx264 -preset slow -crf 16 -movflags +faststart "$mp4"
			echo "$mp4"
		done ;;
	bot) exec "${godot[@]}" --headless res://tests/balance.tscn -- "$@" ;;
	clip)
		# Records tests/clips/<name>.gd with the movie maker (tests/clips.gd), then encodes the AVI to $MEDIA/<name>.mp4.
		# The screen fits a 1920 x 1080 or a 1080 x 1920 window. The game mix peaks at 0 dB, so the audio goes through a
		# limiter at -3 dB run at 4 times the rate, to land under -1 dB true peak after the AAC encoder's overshoot (the
		# limiter lets some transients through, and the movie maker's audio differs a little from run to run).
		# ponytail: tuned on one clip; the true peak is printed at the end, so lower the limit if a clip goes over -1.
		name=${1:?run.sh: clip <name> [knob=value...]}
		avi="$root/tests/out/clips/$name.avi" media=${MEDIA:-$root/docs/business/media/raw}
		mkdir -p "$root/tests/out/clips" "$media"
		# The movie maker records at the project's window size override, read as Godot starts, so an override.cfg for
		# this run sets it from the size= knob or the clip's `var size := Vector2i(w, h)` line, and the JPEG quality
		# of the AVI to the top. The audio streams still playing at exit are the movie maker's leak, let through.
		size=1920x1080
		[[ $(<"$root/tests/clips/$name.gd") =~ var\ size\ :=\ Vector2i\(([0-9]+),\ *([0-9]+)\) ]] && size=${BASH_REMATCH[1]}x${BASH_REMATCH[2]}
		for arg; do [[ $arg == size=* ]] && size=${arg#size=}; done
		trap 'rm -f "$root/override.cfg" "$avi"' EXIT
		printf '[display]\n\nwindow/size/window_width_override=%s\nwindow/size/window_height_override=%s\n\n[editor]\n\nmovie_writer/video_quality=1.0\n' \
			"${size%x*}" "${size#*x}" >"$root/override.cfg"
		ignore+='|^ERROR: [0-9]+ resources still in use at exit'
		clean "${shell[@]}" xvfb-run -a -s "-screen 0 1920x1920x24" godot --path "$root" --display-driver x11 \
			--write-movie "$avi" --fixed-fps 60 res://tests/clips.tscn -- "$@"
		ffmpeg=(ffmpeg) && command -v ffmpeg >/dev/null || ffmpeg=(nix develop "$root" -c ffmpeg)  # a shell opened before ffmpeg joined it
		# The AVI is full-range JPEG; the mp4 is the usual limited-range BT.709 that every player reads the same way.
		"${ffmpeg[@]}" -y -loglevel error -i "$avi" -vf scale=out_range=tv:out_color_matrix=bt709,format=yuv420p \
			-color_range tv -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -preset slow -crf 16 \
			-af "aresample=192000,alimiter=limit=0.7:level=0:latency=1,aresample=48000" -c:a aac -b:a 192k \
			-movflags +faststart "$media/$name.mp4"
		"${ffmpeg[@]}" -hide_banner -nostats -i "$media/$name.mp4" -vn -af ebur128=peak=true -f null - 2>&1 | sed -n "/True peak/{n;s/ *Peak: */true peak /p}"
		echo "$media/$name.mp4" ;;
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
