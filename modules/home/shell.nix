{
  flake.modules.homeManager.shell = { hostName, lib, pkgs, ... }: {
    home.packages = [ pkgs.rom ];

    programs.nushell = {
      enable = true;
      loadSessionVariables = true;
      settings.show_banner = false;

      extraConfig = ''
        def nr [package: string, ...args: string] {
          ^nix run $"nixpkgs#($package)" ...$args
        }

        def nos [...args: string] {
          ^bash -o pipefail -c '
            flake="$1"
            shift
            sudo nixos-rebuild switch --flake "$flake" --log-format internal-json "$@" 2>&1 | rom --format plain
          ' bash "/etc/nixos#${hostName}" ...$args
        }

        def nuf [...args: string] {
          sudo ${pkgs.rom}/bin/rom --format plain flake update --flake "/etc/nixos" ...$args
        }
      '';

      environmentVariables = {
        PROMPT_COMMAND = lib.hm.nushell.mkNushellInline ''
          {||
            let home = $nu.home-dir
            let current = $env.PWD
            let path = if $current == $home {
              "~"
            } else {
              $current | str replace $"($home)/" "~/"
            }
            "(" + $path + ")"
          }
        '';
        PROMPT_INDICATOR = " > ";
        PROMPT_COMMAND_RIGHT = "";
      };

      loginFile.text = ''
        if ((^tty | str trim) == "/dev/tty1") and (($env.WAYLAND_DISPLAY? | default "") == "") and (($env.DISPLAY? | default "") == "") {
          exec mango
        }
      '';
    };
  };
}
