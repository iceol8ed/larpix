{
  flake.modules.homeManager.clipboard = { pkgs, ... }:
    let
      uniCopy = pkgs.writeShellScriptBin "uni-copy" ''
        appid="$(${pkgs.mango}/bin/mmsg get focusing-client 2>/dev/null |
          sed -n 's/.*"appid":"\([^"]*\)".*/\1/p')"
        case "$appid" in
          foot*) exec ${pkgs.wtype}/bin/wtype -M ctrl -M shift -k c -m shift -m ctrl ;;
          *) exec ${pkgs.wtype}/bin/wtype -M ctrl -k c -m ctrl ;;
        esac
      '';

      uniPaste = pkgs.writeShellScriptBin "uni-paste" ''
        appid="$(${pkgs.mango}/bin/mmsg get focusing-client 2>/dev/null |
          sed -n 's/.*"appid":"\([^"]*\)".*/\1/p')"
        case "$appid" in
          foot*) exec ${pkgs.wtype}/bin/wtype -M ctrl -M shift -k v -m shift -m ctrl ;;
          *) exec ${pkgs.wtype}/bin/wtype -M ctrl -k v -m ctrl ;;
        esac
      '';
    in
    {
      home.packages = [
        uniCopy
        uniPaste
        pkgs.wl-clipboard
        pkgs.wtype
        pkgs.cliphist
      ];

      systemd.user.services.cliphist = {
        Unit = {
          Description = "cliphist clipboard history store";
          After = [ "mango-session.target" ];
          PartOf = [ "mango-session.target" ];
        };
        Install.WantedBy = [ "mango-session.target" ];
        Service = {
          ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste --watch ${pkgs.cliphist}/bin/cliphist -max-items 10 store";
          Restart = "on-failure";
          RestartSec = 1;
        };
      };
    };
}
