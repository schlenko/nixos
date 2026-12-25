{ config, lib, pkgs, ... }:

{
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;
    powerManagement.enable = true;
    # Fine-grained RTD3 runtime power management suspends the dGPU (D3cold)
    # whenever nothing is offloaded to it. On this laptop the HDMI output is
    # wired directly to the NVIDIA GPU, so a suspended GPU can't sense the
    # cable or read EDID -> the port shows "disconnected" even with a
    # monitor plugged in. Keep the GPU awake so hotplug detection works.
    powerManagement.finegrained = false;

    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      intelBusId  = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  programs.steam.enable = true;
}