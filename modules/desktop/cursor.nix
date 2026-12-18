{ inputs, ... }:
{
  flake.modules.homeManager.cursor = { pkgs, ... }:
    let
      macos27-cursor = pkgs.stdenvNoCC.mkDerivation {
        pname = "macos27-cursors";
        version = "0-unstable";
        src = inputs.macos27-cursors;
        installPhase = ''
          mkdir -p $out/share/icons/macOS27-GoldenGate
          cp -r themes/linux/macOS27-GoldenGate/* $out/share/icons/macOS27-GoldenGate/
        '';
      };
    in
    {
      home.pointerCursor = {
        enable = true;
        package = macos27-cursor;
        name = "macOS27-GoldenGate";
        size = 19;
        x11.enable = true;
      };

      xresources.properties = {
        "Xcursor.theme" = "macOS27-GoldenGate";
        "Xcursor.size" = 19;
      };

      home.sessionVariables = {
        XCURSOR_THEME = "macOS27-GoldenGate";
        XCURSOR_SIZE = "19";
      };
    };
}
