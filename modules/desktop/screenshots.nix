{
  flake.modules.homeManager.screenshots = { pkgs, ... }:
    let
      screenshotDir = "$HOME/Pictures/Screenshots";
      copyShot = ''
        hash="$(${pkgs.coreutils}/bin/sha256sum "$file" | ${pkgs.coreutils}/bin/cut -d' ' -f1)"
        printf '%s\t%s\n' "$hash" "$(${pkgs.coreutils}/bin/basename "$file")" >> "$screenshot_dir/.index"
        ${pkgs.wl-clipboard}/bin/wl-copy < "$file"
      '';

      screenshotArea = pkgs.writeShellScriptBin "screenshot-area" ''
        set -euo pipefail
        geometry="$(${pkgs.slurp}/bin/slurp)" || exit 0
        screenshot_dir="${screenshotDir}"
        ${pkgs.coreutils}/bin/mkdir -p "$screenshot_dir"
        file="$screenshot_dir/$(${pkgs.coreutils}/bin/date +'%Y-%m-%d_%H-%M-%S').png"
        ${pkgs.grim}/bin/grim -g "$geometry" "$file"
        ${copyShot}
      '';

      screenshotFull = pkgs.writeShellScriptBin "screenshot-full" ''
        set -euo pipefail
        screenshot_dir="${screenshotDir}"
        ${pkgs.coreutils}/bin/mkdir -p "$screenshot_dir"
        file="$screenshot_dir/$(${pkgs.coreutils}/bin/date +'%Y-%m-%d_%H-%M-%S').png"
        ${pkgs.grim}/bin/grim "$file"
        ${copyShot}
      '';
    in
    {
      home.packages = [
        pkgs.grim
        pkgs.slurp
        pkgs.gawk
        screenshotArea
        screenshotFull
      ];
    };
}
