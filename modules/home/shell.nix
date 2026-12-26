{
  flake.modules.homeManager.shell = { hostName, lib, config, pkgs, ... }: {
    programs.nushell = {
      enable = true;
      loadSessionVariables = true;
      settings.show_banner = false;
      settings.status_line.signature = false;
      settings.cursor_shape.emacs = "line";

      shellAliases = {
        nuf = "sudo nix flake update --flake '/etc/nixos'";
        sys = "sudo ${pkgs.rsync}/bin/rsync -a --delete --exclude='.git*' --exclude='AGENTS.md' --exclude='README.md' --exclude='flake.lock' ${config.home.homeDirectory}/larpix/ /etc/nixos/";
      };

      extraConfig = ''
        use ${pkgs.nu_scripts}/share/nu_scripts/themes/nu-themes/horizon-terminal-dark.nu
        $env.config.color_config = (horizon-terminal-dark)

        def sy [] {
          ^git -C ~/larpix add .
          ^git -C ~/larpix commit -m "updates"
          ^git -C ~/larpix push
        }

        def nos [] {
          ^sudo nixos-rebuild switch --flake '/etc/nixos#${hostName}'
          if (($env.MANGO_INSTANCE_SIGNATURE? | default "") != "") {
            ^mmsg dispatch reload_config
          }
        }

        def nr [package: string, ...args: string] {
          ^nix run $"nixpkgs#($package)" ...$args
        }
        def nrg [package: string, ...args: string] {
          ^nix run $"github:($package)" ...$args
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
            $path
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

    programs.zoxide = {
      enable = true;
      enableNushellIntegration = true;
      options = [ "--cmd" "d" ];
    };
  };
}
