{
  description = "breakin-cremental - Godot game";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      forAllSystems = f: nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ]
        (system: f nixpkgs.legacyPackages.${system});
    in {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          # xvfb-run: tests/shots.gd renders offscreen. nodejs: assets/audio/gen.mjs synthesises the sounds.
          # patchelf: `tests/run.sh export` runs a copy of the Linux build on NixOS.
          # vorbis-tools: oggenc encodes the music (assets/audio/music/gen.js). ffmpeg: `tests/run.sh clip` encodes its recordings.
          packages = [ pkgs.godot pkgs.xvfb-run pkgs.nodejs pkgs.vorbis-tools pkgs.patchelf pkgs.ffmpeg ];
          # The official export templates for the very Godot above; `tests/run.sh export` links them into its user dir.
          GODOT_EXPORT_TEMPLATES = "${pkgs.godot.export-templates-bin}/share/godot/export_templates";
        };
      });
    };
}
