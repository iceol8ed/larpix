{
  flake.modules.homeManager.helix = {
    programs.helix = {
      enable = true;
      settings = {
        theme = "tokyonight_transparent";
        editor = {
          line-number = "relative";
          cursor-shape = {
            normal = "block";
            insert = "bar";
            select = "underline";
          };
        };
      };
    };

    xdg.configFile."helix/themes/tokyonight_transparent.toml".text = ''
      inherits = "tokyonight"
      "ui.background" = {}
      "ui.help" = {}
      "ui.menu" = {}
      "ui.popup" = {}
      "ui.window" = {}
      "ui.virtual.whitespace" = { fg = "none" }
    '';
  };

  flake.modules.nixos.helix = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.helix ];
  };
}
