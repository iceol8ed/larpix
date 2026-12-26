{
  flake.modules.homeManager.mpv = { pkgs, ... }: {
    programs.mpv = {
      enable = true;
      package = pkgs.mpv.override {
        yt-dlp = pkgs.yt-dlp.override { jsRuntime = pkgs.quickjs-ng; };
      };

      config = {
        hwdec = "auto";
        save-position-on-quit = true;
        fullscreen = true;
        speed = 2.0;
        sub-auto = "fuzzy";
      };
    };
  };
}
