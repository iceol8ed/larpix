{
  flake.modules.homeManager.base = { pkgs, ... }: {
    home.stateVersion = "26.05";

    fonts.fontconfig.enable = true;

    home.packages = with pkgs; [
      impala
      bluetui
      wiremix
      pamixer
      playerctl
      signal-desktop
      localsend
      codex
      python3
      zip
      unzip
      microfetch

      noto-fonts-cjk-sans
    ];
  };
}
