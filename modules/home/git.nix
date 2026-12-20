{
  # First-time sign-in: gh auth login --hostname github.com --web --skip-ssh-key
  flake.modules.homeManager.git = {
    programs.git = {
      enable = true;
      settings = {
        user.name = "iceol8ed";
        user.email = "t.leonidius@gmail.com";
      };
    };

    programs.gh = {
      enable = true;
      settings.git_protocol = "https";
    };
  };
}
