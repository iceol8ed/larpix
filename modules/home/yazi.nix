{
  flake.modules.homeManager.yazi = { pkgs, ... }: {
    programs.yazi = {
      enable = true;
      enableNushellIntegration = true;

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
