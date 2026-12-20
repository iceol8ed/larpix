{
  flake.modules.homeManager.yazi = { pkgs, ... }:
  let
    tokyo-black = pkgs.fetchFromGitHub {
      owner = "azzamsa";
      repo = "tokyo-black.yazi";
      rev = "13c13602c8c24c531fb57a1ff4efb405c9dfc28d";
      hash = "sha256-mMKv3shbdipwPKAa0kMI6u3ALD75J4UJ9vFt1Sz7y/w=";
    };
  in
  {
    programs.yazi = {
      enable = true;
      enableNushellIntegration = true;

      flavors.tokyo-black = tokyo-black;

      theme.flavor = {
        dark = "tokyo-black";
      };

      settings = {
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
