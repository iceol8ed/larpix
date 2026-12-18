{
  flake.modules.homeManager.base = { pkgs, ... }: {
    home.stateVersion = "26.05";

    fonts.fontconfig.enable = true;
    fonts.fontconfig.defaultFonts = {
      monospace = [ "JetBrainsMono Nerd Font" ];
      sansSerif = [ "Noto Sans" ];
      serif = [ "Noto Serif" ];
      emoji = [ "Noto Color Emoji" ];
    };

    home.packages = with pkgs; [
      impala
      bluetui
      wiremix
      bottom
      pamixer
      playerctl
      signal-desktop
      localsend
      codex
      opencode
      python3
      zip
      unzip
      microfetch

      nerd-fonts.jetbrains-mono
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
    ];
  };
}
