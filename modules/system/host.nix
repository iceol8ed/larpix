let
  hostname = "larpix";
in
{ inputs, self, ... }:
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

  flake.nixosConfigurations.${hostname} = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      inputs.home-manager.nixosModules.home-manager
    ] ++ builtins.attrValues self.modules.nixos;
  };
}
