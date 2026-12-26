{
  flake.modules.homeManager.yazi = { pkgs, ... }:
  let
    tokyo-night = pkgs.fetchFromGitHub {
      owner = "BennyOe";
      repo = "tokyo-night.yazi";
      rev = "8e6296f14daff24151c736ebd0b9b6cd89b02b03";
      hash = "sha256-LArhRteD7OQRBguV1n13gb5jkl90sOxShkDzgEf3PA0=";
    };
  in
  {
    programs.yazi = {
      enable = true;
      enableNushellIntegration = true;

      flavors.tokyo-night = tokyo-night;

      theme.flavor = {
        dark = "tokyo-night";
      };

      settings = {
        confirm.quit = false;

        mgr = {
          show_hidden = false;
          sort_by = "natural";
          sort_dir_first = true;
          linemode = "size";
          ratio = [ 1 3 4 ];
        };

        preview = {
          wrap = "yes";
          tab_size = 2;
        };

        opener = {
          edit = [ { run = "hx %s"; block = true; desc = "Helix"; for = "unix"; } ];
        };

        open.prepend_rules = [
          { mime = "{text/html,application/xhtml+xml}"; use = "open"; }
          { mime = "{text/*,application/{json,xml,x-yaml,toml,x-shellscript}}"; use = "edit"; }
        ];
      };
    };

    home.packages = with pkgs; [
      fd
      ripgrep
      jq
      poppler-utils
      imagemagick
      ffmpeg
    ];
  };
}
