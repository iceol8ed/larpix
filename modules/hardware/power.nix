{
  flake.modules.nixos.power = { config, lib, ... }: {
    powerManagement = {
      enable = true;
      cpuFreqGovernor = "performance";
    };

    hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 25;
      priority = 100;
    };
  };
}
