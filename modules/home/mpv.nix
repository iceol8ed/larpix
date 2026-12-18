{
  flake.modules.homeManager.mpv = {
    programs.mpv = {
      enable = true;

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
