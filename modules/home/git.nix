{
  # First-time sign-in: gh auth login --hostname github.com --web --skip-ssh-key
  flake.modules.homeManager.git = {
    programs.git = {
      enable = true;
    };

    programs.gh = {
      enable = true;
      settings.git_protocol = "https";
    };
  };
}
