{
  flake.modules.homeManager.cursor = { pkgs, ... }:
    let
      # nixpkgs ships all 12 Bibata variants; build only the one we use.
      bibata-cursors = pkgs.bibata-cursors.overrideAttrs (_: {
        buildPhase = ''
          runHook preBuild

          ctgen configs/normal/x.build.toml -p x11 \
            -d $bitmaps/Bibata-Modern-Classic \
            -n 'Bibata-Modern-Classic' \
            -c 'Black and rounded edge Bibata XCursors'

          runHook postBuild
        '';
      });
    in
    {
      home.pointerCursor = {
        enable = true;
        package = bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 19;
        x11.enable = true;
      };

      xresources.properties = {
        "Xcursor.theme" = "Bibata-Modern-Classic";
        "Xcursor.size" = 19;
      };

      home.sessionVariables = {
        XCURSOR_THEME = "Bibata-Modern-Classic";
        XCURSOR_SIZE = "19";
      };
    };
}
