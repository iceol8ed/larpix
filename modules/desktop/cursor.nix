{
  flake.modules.homeManager.cursor = { pkgs, ... }: {
    home.pointerCursor = {
      enable = true;
      package = pkgs.bibata-cursors;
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
