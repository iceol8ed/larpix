{
  # First-time sign-in: gh auth login --hostname github.com --web --skip-ssh-key
  flake.modules.homeManager.git = {
    programs.git = {
      enable = true;
      extraConfig.credential."https://github.com".helper = "!gh auth git-credential";
    };

    programs.gh = {
      enable = true;
      settings.git_protocol = "https";
    };
  };
}
