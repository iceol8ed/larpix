{
  flake.modules.nixos.filesystems = { modulesPath, ... }: {
    imports = [
      (modulesPath + "/installer/scan/not-detected.nix")
    ];

    boot.initrd.availableKernelModules = [
      "nvme"
      "xhci_pci"
      "ahci"
      "usbhid"
      "usb_storage"
      "sd_mod"
    ];

    fileSystems."/" = {
      device = "/dev/disk/by-uuid/7e0f7455-60fe-46e3-9990-5599e993bbbe";
      fsType = "ext4";
    };

    fileSystems."/boot" = {
      device = "/dev/disk/by-uuid/E279-CC00";
      fsType = "vfat";
      options = [ "fmask=0022" "dmask=0022" ];
    };

    fileSystems."/ssd" = {
      device = "/dev/disk/by-uuid/af2ed2e0-3abd-41a4-90d0-12cccd42e6d2";
      fsType = "ext4";
      options = [ "defaults" "user" "rw" "exec" ];
    };
  };
}
