{ inputs, ... }:
{
  flake.modules.nixos.portals = { pkgs, ... }: {
    imports = [ inputs.xdp-termfilepickers.nixosModules.default ];

    xdg.portal = {
      enable = true;
      wlr.enable = true;

      config.mango = {
        default = [ "wlr" ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
      };
    };

    services.xdg-desktop-portal-termfilepickers = {
      enable = true;
      package = inputs.xdp-termfilepickers.packages.${pkgs.stdenv.hostPlatform.system}.default;
      desktopEnvironments = [ "mango" ];
      config.terminal_command = [ (pkgs.lib.getExe pkgs.foot) "--app-id=foot-yazi" "-e" ];
    };

    systemd.user.services.xdg-desktop-portal-termfilepickers = {
      after = [ "mango-session.target" ];
      partOf = [ "mango-session.target" ];
      wantedBy = [ "mango-session.target" ];
      path = [ pkgs.nushell ];
    };
  };
}
