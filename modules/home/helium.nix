{ inputs, ... }:
{
  flake.modules.nixos.helium = {
    nixpkgs.overlays = [ inputs.helium.overlays.default ];
  };

  flake.modules.homeManager.helium = { pkgs, ... }: {
    home.packages = [ pkgs.helium ];
  };
}
