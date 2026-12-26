{
  flake.modules.nixos.users = { config, pkgs, ... }: {
    programs.nushell.enable = true;
    environment.shells = [ pkgs.nushell ];

    users.users.${config.host.username} = {
      isNormalUser = true;
      extraGroups = [ "wheel" "video" "input" ];
      shell = pkgs.nushell;
      initialHashedPassword = "$6$V7wQf3pL$WPwlh1QO7/1LskMMF3v8DDSFavfsGWEJh/WVUCtp5IxAHCl9Tq9RHwjXD5Y2eraVUIfnWHAGW3eWQLaGxApVU0";
      packages = with pkgs; [
        tree
      ];
    };

    security.sudo.wheelNeedsPassword = false;

    services.getty.autologinUser = config.host.username;

    environment.variables.EDITOR = "hx";
    environment.variables.VISUAL = "hx";

    environment.systemPackages = with pkgs; [
      wget
    ];
  };
}
