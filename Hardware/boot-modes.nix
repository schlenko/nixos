{ lib, ... }:

{
  specialisation = {
    vfio.configuration = {
      imports = [ ./VFIO_Swift.nix ];
      environment.etc."boot-mode".text = "vfio";
    };
    nvidia.configuration = {
      imports = [ ./Nvidia.nix ];
      environment.etc."boot-mode".text = "nvidia";
    };
  };
}