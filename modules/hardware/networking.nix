{
  flake.modules.nixos.networking = { config, ... }: {
    networking = {
      hostName = config.host.name;
      wireless.iwd.enable = true;
      dhcpcd.wait = "background";
    };
  };
}
