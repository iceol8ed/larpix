let
  hostname = "larpix";
in
{ inputs, self, ... }:
let
  configuration = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.home-manager.nixosModules.home-manager
    ] ++ builtins.attrValues self.modules.nixos;
  };
in
{
  flake.modules.nixos.host = { lib, ... }: {
    options.host.name = lib.mkOption {
      type = lib.types.str;
      description = "System hostname.";
    };

    options.host.username = lib.mkOption {
      type = lib.types.str;
    };

    config = {
      host.name = hostname;
      host.username = "ice";
      nixpkgs.hostPlatform = "x86_64-linux";
    };
  };

  flake.nixosConfigurations = {
    ${hostname} = configuration;
  };
}
