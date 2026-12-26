{
  flake.modules.nixos.boot = { pkgs, ... }: {
    boot = {
      kernelPackages = pkgs.linuxPackages_latest;
      loader = {
        systemd-boot.enable = true;
        timeout = 0;
      };
      kernelParams = [ "amd_pstate=active" ];
      kernelModules = [ "kvm-amd" ];
    };

    systemd.services = {
      systemd-udev-settle.enable = false;
    };
  };
}
