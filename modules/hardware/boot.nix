{
  flake.modules.nixos.boot = { pkgs, ... }: {
    boot = {
      kernelPackages = pkgs.linuxPackages_latest;
      loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = false;
        timeout = 0;
      };
      initrd.compressor = "zstd";
      kernelParams = [ "amd_pstate=active" ];
      kernelModules = [ "kvm-amd" ];
    };

    systemd.services = {
      systemd-udev-settle.enable = false;
    };
  };
}
