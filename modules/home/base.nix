{
  flake.modules.homeManager.base = { pkgs, ... }: {
    home.stateVersion = "26.05";

    home.packages = with pkgs; [
      steam
      (prismlauncher.override { jdks = [ jdk25 ]; })
      impala
      bluetui
      wiremix
      pamixer
      playerctl
      localsend
      codex
      zip
      unzip
      microfetch
      btop
    ];
  };
}
