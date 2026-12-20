{ inputs, ... }:
{
  flake.modules.nixos.helium = {
    nixpkgs.overlays = [ inputs.helium.overlays.default ];

    # Helium is themed by the extension installed by the Home Manager wrapper.
    # A Chromium policy theme would take precedence and block extension themes.
    stylix.targets.chromium.enable = false;
  };

  flake.modules.homeManager.helium = { config, pkgs, ... }:
    let
      colors = config.lib.stylix.colors;

      rgb = name: map (channel: builtins.fromJSON colors."${name}-rgb-${channel}") [
        "r"
        "g"
        "b"
      ];

      themeManifest = builtins.toJSON {
        manifest_version = 3;
        name = "Builtin Pastel Dark";
        version = "1.0.0";
        theme.colors = {
          frame = rgb "base00";
          frame_inactive = rgb "base00";
          toolbar = rgb "base11";
          toolbar_text = rgb "base05";
          toolbar_button_icon = rgb "base04";
          bookmark_text = rgb "base05";
          tab_text = rgb "base06";
          tab_background_text = rgb "base04";
          background_tab = rgb "base00";
          background_tab_inactive = rgb "base00";
          button_background = rgb "base11";
          omnibox_background = rgb "base00";
          omnibox_text = rgb "base05";
          ntp_background = rgb "base00";
          ntp_header = rgb "base00";
          ntp_text = rgb "base05";
          ntp_link = rgb "base0D";
        };
      };

      themePath = "${config.xdg.dataHome}/helium-theme";

      helium = pkgs.symlinkJoin {
        name = "helium-wrapped";
        paths = [ pkgs.helium ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/helium \
            --add-flags "--load-extension=${themePath}"
        '';
      };
    in
    {
      xdg.dataFile."helium-theme/manifest.json".text = themeManifest;
      home.packages = [ helium ];
    };
}
