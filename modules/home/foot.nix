{ lib, ... }:
let
  palette = (builtins.fromTOML (builtins.readFile ../themes/vantablack.toml)).palette;
  hex = color: builtins.substring 1 6 color;
  ansi = map (name: hex palette.${name}) [
    "vanta" "dim" "ash" "gray" "silver" "mist" "fog" "white"
    "ink" "dim" "ash" "gray" "silver" "mist" "fog" "pure"
  ];
  ansiColors = lib.listToAttrs (lib.imap0 (index: value: {
    name = "${if index < 8 then "regular" else "bright"}${toString (if index < 8 then index else index - 8)}";
    inherit value;
  }) ansi);
in
{
  flake.modules.homeManager.foot = {
    programs.foot = {
      enable = true;
      settings.main.font = "JetBrainsMono Nerd Font:size=11";
      settings.colors = ansiColors // {
        background = hex palette.vanta;
        foreground = hex palette.fog;
      };
      settings."colors-dark".alpha = 0.88;
      settings."colors-light".alpha = 0.88;
    };
  };
}
