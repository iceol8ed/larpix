{
  flake.modules.nixos.power = { config, lib, ... }: {
    powerManagement = {
      cpuFreqGovernor = "performance";
    };

    hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

    zramSwap = {
      enable = true;
      memoryPercent = 25;
      priority = 100;
    };
  };
}
