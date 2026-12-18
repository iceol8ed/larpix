{
  flake.modules.nixos.gaming = {
    programs.steam.enable = true;
  };

  flake.modules.homeManager.gaming = { pkgs, ... }: {
    home.packages = [ pkgs.umu-launcher ];

    home.sessionVariables = {
      UMU_RUNTIME_DIR = "$HOME/.local/share/Steam/steamapps/common";
      PROTONPATH = "$HOME/.local/share/Steam/steamapps/common/Proton Hotfix/";
    };
  };
}
