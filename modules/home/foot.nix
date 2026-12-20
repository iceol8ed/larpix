{
  flake.modules.homeManager.foot = {
    programs.foot = {
      enable = true;
      settings.text-bindings."\\x15" = "Mod4+BackSpace";
    };
  };
}
