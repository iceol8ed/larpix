{
  flake.modules.homeManager.umu-launcher = { pkgs, ... }: {
    home.packages = [ pkgs.umu-launcher ];

    home.sessionVariables = {
      UMU_RUNTIME_DIR = "$HOME/.local/share/Steam/steamapps/common";
      PROTONPATH = "$HOME/.local/share/Steam/steamapps/common/Proton Hotfix/";
    };
  };
}
