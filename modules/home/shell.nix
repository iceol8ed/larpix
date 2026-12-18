{
  flake.modules.homeManager.shell = { hostName, lib, ... }: {
    programs.nushell = {
      enable = true;
      loadSessionVariables = true;
      settings.show_banner = false;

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

      shellAliases = {
        nos = "sudo nixos-rebuild switch --flake '/etc/nixos#${hostName}'";
        nuf = "sudo nix flake update --flake '/etc/nixos#${hostName}'";
      };

      loginFile.text = ''
        if ((^tty | str trim) == "/dev/tty1") and (($env.WAYLAND_DISPLAY? | default "") == "") and (($env.DISPLAY? | default "") == "") {
          exec mango
        }
      '';
    };
  };
}
