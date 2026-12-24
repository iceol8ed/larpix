{
  flake.modules.homeManager.menus = { pkgs, ... }:
    let
      toggle = ''
        if ${pkgs.procps}/bin/pgrep -x fuzzel >/dev/null 2>&1; then
          ${pkgs.procps}/bin/pkill -x fuzzel
          exit 0
        fi
      '';

      fuzzel = "${pkgs.fuzzel}/bin/fuzzel --no-icons";

      appMenu = pkgs.writeShellScriptBin "app-menu" ''
        ${toggle}
        exec ${fuzzel}
      '';

      calcMenu = pkgs.writeShellScriptBin "calc-menu" ''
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

      clipMenu = pkgs.writeShellScriptBin "clip-menu" ''
        ${toggle}
        index="$HOME/Pictures/Screenshots/.index"
        rendered="$(
          while IFS=$'\t' read -r id preview; do
            [ -n "$id" ] || continue
            case "$preview" in
              "[[ binary data "*)
                if [ -f "$index" ]; then
                  hash="$(${pkgs.cliphist}/bin/cliphist decode "$id" |
                    ${pkgs.coreutils}/bin/sha256sum | ${pkgs.coreutils}/bin/cut -d' ' -f1)"
                  name="$(${pkgs.gawk}/bin/awk -F'\t' -v h="$hash" \
                    '$1 == h { print $2; exit }' "$index")"
                  if [ -n "$name" ]; then
                    preview="$name"
                  fi
                fi
                ;;
            esac
            printf '%s\t%s\n' "$id" "$preview"
          done < <(${pkgs.cliphist}/bin/cliphist list)
        )"
        sel="$(printf '%s\n' "$rendered" | ${pkgs.coreutils}/bin/cut -f2- | ${fuzzel} --dmenu --lines=6)"
        [ -n "$sel" ] || exit 0
        id="$(
          while IFS=$'\t' read -r id preview; do
            if [ "$preview" = "$sel" ]; then
              printf '%s' "$id"
              break
            fi
          done <<< "$rendered"
        )"
        [ -n "$id" ] || exit 0
        printf '%s' "$id" | ${pkgs.cliphist}/bin/cliphist decode | ${pkgs.wl-clipboard}/bin/wl-copy
      '';

      displayOff = pkgs.writeShellScriptBin "display-off" ''
        pid_file="$XDG_RUNTIME_DIR/display-off-swayidle.pid"
        trap '${pkgs.coreutils}/bin/rm -f "$pid_file"' EXIT

        resume_command="${pkgs.wlopm}/bin/wlopm --on '*'; ${pkgs.procps}/bin/pkill -TERM -F '$pid_file'"

        ${pkgs.swayidle}/bin/swayidle -w \
          timeout 1 "${pkgs.wlopm}/bin/wlopm --off '*'" \
          resume "$resume_command" &
        idle_pid=$!
        printf '%s\n' "$idle_pid" > "$pid_file"
        wait "$idle_pid" || true
      '';

      powerMenu = pkgs.writeShellScriptBin "power-menu" ''
        ${toggle}
        choice="$(printf '%s\n' 'Display off' Suspend Reboot Shutdown |
          ${fuzzel} --dmenu --lines=4)"
        case "$choice" in
          'Display off') exec ${displayOff}/bin/display-off ;;
          Suspend) exec ${pkgs.systemd}/bin/systemctl suspend ;;
          Reboot) exec ${pkgs.systemd}/bin/systemctl reboot -i ;;
          Shutdown) exec ${pkgs.systemd}/bin/systemctl poweroff -i ;;
        esac
      '';
    in
    {
      programs.fuzzel = {
        enable = true;
        settings = {
          main = {
            font = "JetBrainsMono Nerd Font:size=13";
            dpi-aware = "no";
            prompt = "\"> \"";
            terminal = "foot -e";
            lines = 8;
          };
          border = {
            width = 0;
            radius = 0;
          };
          colors = {
            background = "000000ff";
            border = "96cafdff";
            counter = "eeeeeeff";
            input = "d1d1d1ff";
            match = "b5dcfeff";
            placeholder = "989898ff";
            prompt = "d1d1d1ff";
            selection = "4e4e4eff";
            selection-match = "b5dcfeff";
            selection-text = "eeeeeeff";
            text = "d1d1d1ff";
          };
        };
      };

      home.packages = [
        appMenu
        calcMenu
        clipMenu
        displayOff
        powerMenu
      ];
    };
}
