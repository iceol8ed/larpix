{
  flake.modules.homeManager.helix = { lib, ... }: {
    programs.helix.enable = true;

    stylix.targets.helix = {
      transparent = lib.mkForce false;
      colors.override = {
        base01 = "1a1a1a";
        base01-hex = "1a1a1a";
        base02 = "3a3a3a";
        base02-hex = "3a3a3a";
        base04 = "d1d1d1";
        base04-hex = "d1d1d1";
        base0F = "ff6b60";
        base0F-hex = "ff6b60";
      };
    };
  };

  flake.modules.nixos.helix = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.helix ];
  };
}
