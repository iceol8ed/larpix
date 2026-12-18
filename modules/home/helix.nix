let
  themeFile = ../themes/vantablack.toml;
  configText = ''
    theme = "vantablack"
  '';
in
{
  flake.modules.homeManager.helix = {
    xdg.configFile."helix/config.toml".text = configText;
    xdg.configFile."helix/themes/vantablack.toml".source = themeFile;
  };

  flake.modules.nixos.helix = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.helix ];

    systemd.tmpfiles.rules = [
      "d /root/.config/helix 0755 root root -"
      "d /root/.config/helix/themes 0755 root root -"
      "L+ /root/.config/helix/config.toml - - - - ${pkgs.writeText "helix-root-config.toml" configText}"
      "L+ /root/.config/helix/themes/vantablack.toml - - - - ${themeFile}"
    ];
  };
}
