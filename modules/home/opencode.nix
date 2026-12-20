{ lib, ... }:
{
  flake.modules.homeManager.opencode = {
    programs.opencode = {
      enable = true;
      tui = lib.mkForce { };
      cli = {
        theme = {
          name = "stylix";
          mode = "dark";
        };
        diffs.wrap = "word";
        session = {
          sidebar = "auto";
          scrollbar = false;
          thinking = "hide";
        };
        animations = true;
        tabs = {
          indicators = "numbers";
          layout = "horizontal";
          mode = "off";
        };
      };
    };
  };
}
