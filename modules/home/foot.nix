{
  flake.modules.homeManager.foot = {
    programs.foot = {
      enable = true;
      settings = {
        main = {
          dpi-aware = "no";
          font = "JetBrainsMono Nerd Font:size=11";
          initial-color-theme = "dark";
        };
        colors-dark = {
          alpha = "1.0";
          background = "000000";
        };
        colors-light.alpha = "1.0";
        text-bindings."\\x15" = "Mod4+BackSpace";
      };
    };
  };
}
