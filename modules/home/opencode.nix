{ lib, ... }:
{
  flake.modules.homeManager.opencode = {
    programs.opencode = {
      enable = true;
      tui = lib.mkForce { };
      cli = {
        theme.name = "vercel";
        diffs.wrap = "word";
        session = {
          sidebar = "hide";
          scrollbar = false;
          thinking = "hide";
        };
        animations = true;
        tabs = {
          mode = "off";
        };
      };
    };
  };
}
