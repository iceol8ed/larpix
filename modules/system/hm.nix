{ config, ... }:
let
  homeManagerModules = builtins.attrValues config.flake.modules.homeManager;
in
{
  flake.modules.nixos.home-manager = { config, ... }: {
    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.backupFileExtension = "hmb";
    home-manager.extraSpecialArgs.hostName = config.networking.hostName;
    home-manager.users.${config.host.username} = {
      imports = homeManagerModules;
    };
  };
}
