{ config, lib, pkgs, ... }:

{
  boot.kernelParams = [
    "intel_iommu=on"
    "iommu=pt"
    "kvmfr.static_size_mb=64"
  ];


  # Early in boot: if /var/lib/gpu-mode says "vfio", reserve the GPU for the VM.
  # Anything else (including no file) = Nvidia, the GPU is left alone.
  #
  # NOTE: boot.initrd.systemd is disabled (see Hardware/boot-style.nix), so this
  # must be a classic postMountCommands shell snippet, not a systemd initrd
  # service -- boot.initrd.systemd.services is silently ignored whenever
  # boot.initrd.systemd.enable = false, which made this a no-op before.
  boot.initrd.postMountCommands = ''
    mode="$(cat /mnt-root/var/lib/gpu-mode 2>/dev/null || true)"
    echo "gpu-mode: requested='$mode'"

    if [ "$mode" = vfio ]; then
      for d in 0000:01:00.0 0000:01:00.1; do
        if [ -e /sys/bus/pci/devices/$d/driver ]; then
          echo $d > /sys/bus/pci/devices/$d/driver/unbind || echo "gpu-mode: unbind $d failed"
        fi
        echo vfio-pci > /sys/bus/pci/devices/$d/driver_override || echo "gpu-mode: override $d failed"
        echo $d > /sys/bus/pci/drivers_probe || echo "gpu-mode: probe $d failed"
      done
    fi
  '';

  boot.initrd.kernelModules = [
    "vfio_pci"
    "vfio"
    "vfio_iommu_type1"
    "kvmfr"
  ];

  boot.extraModulePackages = [
    config.boot.kernelPackages.kvmfr
  ];

  services.udev.packages = lib.singleton (pkgs.writeTextFile {
    name = "kvmfr";
    text = ''
      SUBSYSTEM=="kvmfr", KERNEL=="kvmfr0", GROUP="kvm", MODE="0660", TAG+="uaccess", RUN+="${pkgs.coreutils}/bin/ln -sf /dev/kvmfr0 /dev/shm/looking-glass"
    '';
    destination = "/etc/udev/rules.d/70-kvmfr.rules";
  });

  users.users.t.extraGroups = [
    "libvirtd"
    "kvm"
  ];

  environment.systemPackages = with pkgs; [
    swtpm
    virt-viewer
    libguestfs
  ];

  programs.virt-manager.enable = true;


  virtualisation.libvirtd = {
    enable = true;

    qemu = {
      package = pkgs.qemu_kvm;
      swtpm.enable = true;

      verbatimConfig = ''
        namespaces = []
        cgroup_device_acl = [
          "/dev/null",
          "/dev/full",
          "/dev/zero",
          "/dev/random",
          "/dev/urandom",
          "/dev/ptmx",
          "/dev/kvm",
          "/dev/rtc",
          "/dev/hpet",
          "/dev/vfio/vfio",
          "/dev/kvmfr0"
        ]
      '';
    };

    onBoot = "ignore";
    onShutdown = "shutdown";
  };

  systemd.services.libvirt-default-network = {
    description = "Start libvirt default network";
    after = [ "libvirtd.service" ];
    wants = [ "libvirtd.service" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.libvirt}/bin/virsh net-start default";
      ExecStop = "${pkgs.libvirt}/bin/virsh net-destroy default";
      RemainAfterExit = true;
    };
  };
}