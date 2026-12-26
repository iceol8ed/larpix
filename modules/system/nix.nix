{
  flake.modules.nixos.nix = {
    nixpkgs.config.allowUnfree = true;
    documentation.nixos.enable = false;

    nix = {
      settings = {
        experimental-features = [ "nix-command" "flakes" ];
        auto-optimise-store = true;
        trusted-users = [ "root" "@wheel" ];
        max-jobs = "auto";
        fallback = false;
      };

      gc = {
        automatic = true;
        dates = "weekly";
        persistent = true;
        options = "--delete-older-than 14d";
      };
    };
  };
}
