{
  flake.modules.homeManager.menus = { pkgs, ... }:
    let
      fuzzelConfig = pkgs.writeText "fuzzel.ini" ''
        [main]
        font=JetBrainsMono Nerd Font:size=13
        dpi-aware=no
        prompt="> "
        terminal=foot -e
        lines=8

        [border]
        width=0
        radius=0

        [colors]
        background=000000ee
        text=ffffffff
        prompt=ffffffff
        input=ffffffff
        placeholder=8e8e93ff
        selection=ffffffff
        selection-text=000000ff
        match=ffffffff
        selection-match=000000ff
      '';

      toggle = ''
        if ${pkgs.procps}/bin/pgrep -f "fuzzel.*fuzzel\.ini" >/dev/null 2>&1; then
          ${pkgs.procps}/bin/pkill -f "fuzzel.*fuzzel\.ini"
          exit 0
        fi
      '';

      fuzzel = "${pkgs.fuzzel}/bin/fuzzel --config ${fuzzelConfig} --no-icons";

      menuApp = pkgs.writeShellScriptBin "menu-app" ''
        ${toggle}
        exec ${fuzzel}
      '';

      menuFiles = pkgs.writeShellScriptBin "menu-files" ''
        ${toggle}
        rel="$(${pkgs.fd}/bin/fd --type f --exclude .git . "$HOME" |
          sed "s|^$HOME/||" |
          ${fuzzel} --dmenu --prompt="/ ")"
        [ -n "$rel" ] || exit 0
        exec ${pkgs.util-linux}/bin/setsid -f ${pkgs.xdg-utils}/bin/xdg-open "$HOME/$rel" >/dev/null 2>&1
      '';

      menuCalc = pkgs.writeShellScriptBin "menu-calc" ''
        ${toggle}
        expr="$(</dev/null ${fuzzel} --dmenu --lines=0 --prompt="= ")"
        [ -n "$expr" ] || exit 0
        if ans="$(printf '%s\n' "$expr" | ${pkgs.bc}/bin/bc -l 2>/dev/null)" && [ -n "$ans" ]; then
          printf '%s' "$ans" | ${pkgs.wl-clipboard}/bin/wl-copy -n
          ${fuzzel} --dmenu --prompt-only "= $ans" >/dev/null 2>&1
        else
          ${fuzzel} --dmenu --prompt-only "= error" >/dev/null 2>&1
        fi
      '';

      menuClip = pkgs.writeShellScriptBin "menu-clip" ''
        ${toggle}
        sel="$(${pkgs.cliphist}/bin/cliphist list |
          ${fuzzel} --dmenu --lines=6)"
        [ -n "$sel" ] || exit 0
        printf '%s' "$sel" | ${pkgs.cliphist}/bin/cliphist decode | ${pkgs.wl-clipboard}/bin/wl-copy
      '';

      menuPower = pkgs.writeShellScriptBin "menu-power" ''
        ${toggle}
        choice="$(printf '%s\n' Suspend Reboot Shutdown |
          ${fuzzel} --dmenu --lines=3)"
        case "$choice" in
          Suspend) exec ${pkgs.systemd}/bin/systemctl suspend ;;
          Reboot) exec ${pkgs.systemd}/bin/systemctl reboot -i ;;
          Shutdown) exec ${pkgs.systemd}/bin/systemctl poweroff -i ;;
        esac
      '';
    in
    {
      home.packages = [
        menuApp
        menuFiles
        menuCalc
        menuClip
        menuPower
      ];
    };
}
