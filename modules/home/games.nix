{
  flake.modules.homeManager.games = { pkgs, lib, ... }:
    let
      gamesDir = "/ssd/Games";

      # Per-game overrides keyed by the directory name under /ssd/Games.
      # Everything else is auto-detected from the game files. Supported keys:
      # name, comment, gameId, prefix, desktopFile, icon (absolute path),
      # exe (path relative to the game directory), exec (custom launcher,
      # invoked with the game directory as its argument), steamAppId (use
      # Steam instead of umu-run).
      overrides = {
        ASBR = {
          name = "JoJo's Bizarre Adventure: ASBR";
          gameId = "1372110";
          prefix = "jojo_asbr";
          desktopFile = "jojo_asbr.desktop";
        };

        Balatro = {
          comment = "Balatro with FlushHotkeys — D: best hand, A: add card, Space: play, W: discard";
          exec = "${balatroLauncher}/bin/balatro-launch";
        };

        BALLxPIT = {
          gameId = "2062430";
        };

        DELTARUNE = {
          gameId = "1671210";
        };

        "Dustforce DX" = {
          gameId = "65300";
        };

        "F-Zero X" = {
          comment = "Launch G-Diffuser";
          icon = "/ssd/Games/F-Zero X/source/assets/branding/gdiffuser-icon.png";
          desktopFile = "F-Zero X.desktop";
        };

        Gambonanza = {
          comment = "Turn-based chess roguelike";
        };

        HYPERDEEP = {
          gameId = "0";
        };

        IAYB = {
          name = "I Am Your Beast";
          gameId = "1869590";
        };

        MFE = {
          name = "Midnight Fight Express";
          gameId = "1390410";
        };

        NPLUSPLUS = {
          name = "N++";
        };

        "Plague.Inc" = {
          name = "Plague Inc.";
          comment = "Infect the world";
          prefix = "gambonanza";
        };

        "TBOI Afterbirth" = {
          name = "The Binding of Isaac: Afterbirth+";
          prefix = "isaac_afterbirth";
          desktopFile = "isaac_afterbirth.desktop";
        };
      };

      overridesJson = pkgs.writeText "game-overrides.json" (builtins.toJSON overrides);

      mkScript = name: runtimeInputs: text:
        pkgs.writeShellScriptBin name ''
          set -euo pipefail
          export PATH="${lib.makeBinPath runtimeInputs}:$PATH"
          ${text}
        '';

      balatroLauncher = mkScript "balatro-launch" (with pkgs; [
        umu-launcher
        coreutils
      ]) ''
          dir="''${1:-/ssd/Games/Balatro}"

          export WINEDLLOVERRIDES="winmm=n,b"
          export GAMEID=237970
          export WINEPREFIX="$HOME/.local/share/wineprefixes/balatro"
          : "''${UMU_RUNTIME_DIR:=$HOME/.local/share/Steam/steamapps/common}"
          : "''${PROTONPATH:=$HOME/.local/share/Steam/steamapps/common/Proton Hotfix/}"
          export UMU_RUNTIME_DIR PROTONPATH

          mkdir -p "$HOME/.local/state/balatro-modding"
          cd "$dir" || exit 1
          exec umu-run "$dir/Balatro.exe" --disable-console >> "$HOME/.local/state/balatro-modding/launcher.log" 2>&1
        '';

      gameLib = ''
        overrides_json=${overridesJson}

        override() {
          local name="$1" field="$2"
          jq -r --arg n "$name" --arg f "$field" '.[$n][$f] // empty' "$overrides_json"
        }

        slugify() {
          printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/_/g; s/^_+//; s/_+$//'
        }

        detect_icon() {
          local dir="$1" icon=""
          icon="$(find "$dir" -maxdepth 1 -type f -iname '*.ico' ! -name '._*' -print | sort | head -n1)"
          if [ -z "$icon" ]; then
            icon="$(find "$dir" -maxdepth 3 -type f -iname '*.ico' ! -name '._*' -print | sort | head -n1)"
          fi
          if [ -z "$icon" ]; then
            icon="$(find "$dir" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.svg' \) ! -name '._*' -print | sort | head -n1)"
          fi
          printf '%s' "$icon"
        }

        detect_exe() {
          local dir="$1"
          local candidates
          candidates="$(find "$dir" -maxdepth 1 -type f -iname '*.exe' \
            ! -name '._*' \
            ! -iname 'UnityCrashHandler*.exe' \
            ! -iname 'unins*.exe' \
            ! -iname 'LAUNCHER*.exe' \
            ! -iname 'start_protected_game.exe' \
            ! -iname '*CrashHandler*.exe' \
            -print | sort)"
          if [ -z "$candidates" ]; then
            candidates="$(find "$dir" -maxdepth 4 -type f -iname '*.exe' \
              ! -name '._*' \
              ! -iname 'UnityCrashHandler*.exe' \
              ! -iname 'unins*.exe' \
              ! -iname 'LAUNCHER*.exe' \
              ! -iname 'start_protected_game.exe' \
              ! -iname '*CrashHandler*.exe' \
              ! -path '*/_CommonRedist/*' \
              ! -path '*/EasyAntiCheat/*' \
              ! -path '*/_Redist/*' \
              ! -path '*/tools/*' \
              ! -path '*/ScenarioCreator/*' \
              ! -path '*/source/*' \
              -print | sort)"
          fi
          if [ -z "$candidates" ]; then
            return 1
          fi
          local count
          count="$(printf '%s\n' "$candidates" | wc -l)"
          if [ "$count" -eq 1 ]; then
            printf '%s' "$candidates"
            return 0
          fi
          local folder_norm cand base_norm
          folder_norm="$(basename "$dir" | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9')"
          while IFS= read -r cand; do
            base_norm="$(basename "$cand" .exe | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9')"
            if [ -n "$folder_norm" ] && [ -n "$base_norm" ]; then
              case "$folder_norm" in
                *"$base_norm"*)
                  printf '%s' "$cand"
                  return 0
                  ;;
              esac
            fi
          done <<< "$candidates"
          local best="" best_size=-1 size
          while IFS= read -r cand; do
            size="$(stat -c '%s' "$cand")"
            if [ "$size" -gt "$best_size" ]; then
              best="$cand"
              best_size="$size"
            fi
          done <<< "$candidates"
          printf '%s' "$best"
        }

        detect_gameid() {
          local dir="$1" f id
          while IFS= read -r f; do
            id="$(grep -oE '[0-9]+' "$f" 2>/dev/null | head -n1 || true)"
            if [ -n "$id" ]; then
              printf '%s' "$id"
              return 0
            fi
          done < <(find "$dir" -maxdepth 5 -type f -name 'steam_appid.txt' -print 2>/dev/null | awk -F/ '{print NF, $0}' | sort -n | cut -d' ' -f2-)
          while IFS= read -r f; do
            case "$(basename "$f")" in
              tenoke.ini)
                id="$(grep -iE '^[[:space:]]*id[[:space:]]*=' "$f" 2>/dev/null | head -n1 | grep -oE '[0-9]+' | head -n1 || true)"
                ;;
              steam_emu.ini|SmartSteamEmu.ini)
                id="$(grep -iE '^[[:space:]]*AppId[[:space:]]*=' "$f" 2>/dev/null | head -n1 | grep -oE '[0-9]+' | head -n1 || true)"
                ;;
              *)
                id=""
                ;;
            esac
            if [ -n "$id" ]; then
              printf '%s' "$id"
              return 0
            fi
          done < <(find "$dir" -maxdepth 5 -type f \( -name 'tenoke.ini' -o -name 'steam_emu.ini' -o -name 'SmartSteamEmu.ini' \) -print 2>/dev/null | sort)
          return 1
        }

        detect_steam_appid() {
          local name="$1" manifest installdir appid
          for manifest in "$HOME/.local/share/Steam/steamapps"/appmanifest_*.acf; do
            [ -f "$manifest" ] || continue
            installdir="$(grep -E '^[[:space:]]*"installdir"' "$manifest" | head -n1 | sed -E 's/.*"installdir"[[:space:]]*"([^"]*)".*/\1/')"
            if [ "$installdir" = "$name" ]; then
              appid="$(grep -E '^[[:space:]]*"appid"' "$manifest" | head -n1 | sed -E 's/.*"appid"[[:space:]]*"([^"]*)".*/\1/')"
              printf '%s' "$appid"
              return 0
            fi
          done
          return 1
        }
      '';

      gameLauncher = mkScript "game-launch" (with pkgs; [
        umu-launcher
        coreutils
        findutils
        gnugrep
        gnused
        gawk
        jq
      ]) ''
          ${gameLib}

          dir="''${1:?usage: game-launch <game-dir>}"
          dir="''${dir%/}"
          if [ ! -d "$dir" ]; then
            echo "game-launch: not a directory: $dir" >&2
            exit 1
          fi
          name="$(basename "$dir")"

          : "''${UMU_RUNTIME_DIR:=$HOME/.local/share/Steam/steamapps/common}"
          : "''${PROTONPATH:=$HOME/.local/share/Steam/steamapps/common/Proton Hotfix/}"
          export UMU_RUNTIME_DIR PROTONPATH

          custom_exec="$(override "$name" exec)"
          if [ -n "$custom_exec" ]; then
            exec "$custom_exec" "$dir"
          fi

          launch_script="$(find "$dir" -maxdepth 1 -type f -name 'Launch*.sh' -print | sort | head -n1)"
          if [ -n "$launch_script" ]; then
            cd "$dir"
            if [ -x "$launch_script" ]; then
              exec "$launch_script"
            else
              exec sh "$launch_script"
            fi
          fi

          exe="$(override "$name" exe)"
          if [ -z "$exe" ]; then
            exe="$(detect_exe "$dir")" || {
              echo "game-launch: no executable found in $dir" >&2
              exit 1
            }
          fi
          case "$exe" in
            /*) ;;
            *) exe="$dir/$exe" ;;
          esac

          game_id="$(override "$name" gameId)"
          if [ -z "$game_id" ]; then
            game_id="$(detect_gameid "$dir" || true)"
          fi
          if [ -z "$game_id" ]; then
            game_id="0"
          fi

          prefix="$(override "$name" prefix)"
          if [ -z "$prefix" ]; then
            prefix="$(slugify "$name")"
          fi

          export GAMEID="$game_id"
          export WINEPREFIX="$HOME/.local/share/wineprefixes/$prefix"

          cd "$dir"
          exec umu-run "$exe"
        '';

      gameShortcuts = mkScript "game-shortcuts" (with pkgs; [
        coreutils
        findutils
        gnugrep
        gnused
        gawk
        jq
        desktop-file-utils
      ]) ''
          ${gameLib}

          games_dir="${gamesDir}"
          apps_dir="$HOME/.local/share/applications"
          manifest="$apps_dir/.game-shortcuts-manifest"
          launcher="${gameLauncher}/bin/game-launch"

          if [ ! -d "$games_dir" ]; then
            exit 0
          fi

          mkdir -p "$apps_dir"
          tmp_manifest="$(mktemp)"
          trap 'rm -f "$tmp_manifest"' EXIT

          while IFS= read -r -d "" dir; do
            dir="''${dir%/}"
            name="$(basename "$dir")"

            display_name="$(override "$name" name)"
            if [ -z "$display_name" ]; then
              display_name="$name"
            fi

            comment="$(override "$name" comment)"
            icon="$(override "$name" icon)"
            if [ -z "$icon" ]; then
              icon="$(detect_icon "$dir")"
            fi

            desktop_file="$(override "$name" desktopFile)"
            if [ -z "$desktop_file" ]; then
              desktop_file="$(slugify "$name").desktop"
            fi

            steam_appid="$(override "$name" steamAppId)"
            if [ -z "$steam_appid" ]; then
              steam_appid="$(detect_steam_appid "$name" || true)"
            fi

            out="$apps_dir/$desktop_file"
            {
              printf '# Generated by game-shortcuts; do not edit.\n'
              printf '[Desktop Entry]\n'
              printf 'Type=Application\n'
              printf 'Name=%s\n' "$display_name"
              if [ -n "$steam_appid" ]; then
                if [ -z "$comment" ]; then
                  comment="Play this game on Steam"
                fi
                printf 'Comment=%s\n' "$comment"
                printf 'Exec=steam steam://rungameid/%s\n' "$steam_appid"
                printf 'Icon=steam_icon_%s\n' "$steam_appid"
              else
                if [ -n "$comment" ]; then
                  printf 'Comment=%s\n' "$comment"
                fi
                printf 'Exec=%s "%s"\n' "$launcher" "$dir"
                printf 'Path=%s\n' "$dir"
                if [ -n "$icon" ]; then
                  printf 'Icon=%s\n' "$icon"
                fi
              fi
              printf 'Terminal=false\n'
              printf 'Categories=Game;\n'
            } > "$out"

            printf '%s\n' "$desktop_file" >> "$tmp_manifest"
          done < <(find "$games_dir" -mindepth 1 -maxdepth 1 -type d -print0 | sort -z)

          if [ -f "$manifest" ]; then
            while IFS= read -r old; do
              [ -n "$old" ] || continue
              if ! grep -Fxq "$old" "$tmp_manifest"; then
                if [ -f "$apps_dir/$old" ] && grep -q '^# Generated by game-shortcuts' "$apps_dir/$old"; then
                  rm -f "$apps_dir/$old"
                fi
              fi
            done < "$manifest"
          fi

          sort -u "$tmp_manifest" -o "$tmp_manifest"
          mv "$tmp_manifest" "$manifest"

          if command -v update-desktop-database >/dev/null 2>&1; then
            update-desktop-database "$apps_dir" >/dev/null 2>&1 || true
          fi
        '';
    in
    {
      home.packages = [
        pkgs.umu-launcher
        gameLauncher
        gameShortcuts
      ];

      home.sessionVariables = {
        UMU_RUNTIME_DIR = "$HOME/.local/share/Steam/steamapps/common";
        PROTONPATH = "$HOME/.local/share/Steam/steamapps/common/Proton Hotfix/";
      };

      home.activation.gameShortcuts =
        lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run ${gameShortcuts}/bin/game-shortcuts
        '';

      systemd.user.services.game-shortcuts = {
        Unit = {
          Description = "Generate desktop entries for games in ${gamesDir}";
        };
        Service = {
          Type = "oneshot";
          ExecStart = "${gameShortcuts}/bin/game-shortcuts";
        };
        Install.WantedBy = [ "default.target" ];
      };

      systemd.user.paths.game-shortcuts = {
        Unit = {
          Description = "Watch ${gamesDir} for game changes";
        };
        Path = {
          PathChanged = gamesDir;
          Unit = "game-shortcuts.service";
        };
        Install.WantedBy = [ "default.target" ];
      };
    };
}
