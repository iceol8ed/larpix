{
  flake.modules.homeManager.screenshots = { pkgs, ... }:
    let
      screenshotArea = pkgs.writeShellScriptBin "screenshot-area" ''
        set -euo pipefail
        geometry="$(${pkgs.slurp}/bin/slurp)" || exit 0
        ${pkgs.grim}/bin/grim -g "$geometry" - | ${pkgs.wl-clipboard}/bin/wl-copy
      '';

      screenshotFull = pkgs.writeShellScriptBin "screenshot-full" ''
        set -euo pipefail
        screenshot_dir="$HOME/Pictures/Screenshots"
        mkdir -p "$screenshot_dir"
        ${pkgs.grim}/bin/grim "$screenshot_dir/$(date +'%Y-%m-%d_%H-%M-%S').png"
      '';
    in
    {
      home.packages = [
        pkgs.grim
        pkgs.slurp
        screenshotArea
        screenshotFull
      ];
    };
}
