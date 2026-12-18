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
      kernel.sysctl = {
        "vm.swappiness" = 180;
        "vm.watermark_boost_factor" = 0;
        "vm.watermark_scale_factor" = 125;
        "vm.page-cluster" = 0;
      };
    };

    systemd.services = {
      systemd-udev-settle.enable = false;
    };
  };
}
