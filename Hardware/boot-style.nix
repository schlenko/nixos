{ config, lib, pkgs, ... }:

let
  # the six colors that may land in the "green" slot (same hex values as in console.colors)
  okColors = [ "ff5c8a" "5de4c7" "ffd166" "6ea8fe" "bd93f9" "78c8ff" ];

  randomOkColor = pkgs.writeShellScript "random-ok-color" ''
    colors=(${lib.concatStringsSep " " okColors})
    n=$(( $(${pkgs.coreutils}/bin/od -An -N2 -tu2 /dev/urandom) % ${toString (builtins.length okColors)} ))
    # ESC ] P <slot-digit> <RRGGBB>  ->  redefine palette entry 2 (green)
    printf '\033]P2%s' "''${colors[$n]}" > /dev/tty0
  '';

in
{
  # console colors + font
  console = {
    earlySetup = true;
    font = "ter-v12n";
    packages = [ pkgs.terminus_font ];
    keyMap = "de";
    colors = [
        "000000" # 0  background
        "ff5c8a" # 1  red
        "5de4c7" # 2  green slot (randomized at boot by random-ok-color)
        "ffd166" # 3  yellow
        "6ea8fe" # 4  blue
        "bd93f9" # 5  purple
        "78c8ff" # 6  cyan
        "d8dee9" # 7  white

        "454052" # 8  bright black
        "ff7597" # 9  bright red
        "7af0d5" # 10 bright green
        "ffe08a" # 11 bright yellow
        "8bb8ff" # 12 bright blue
        "d6b3ff" # 13 bright purple
        "9bdcff" # 14 bright cyan
        "ffffff" # 15 bright white
    ];
  };

  boot.consoleLogLevel = 3;
  boot.initrd.verbose = false;

  # picks a random color for the green slot on every boot,
  # so the [ OK ] tags change color each time
  systemd.services.random-ok-color = {
    description = "Random color for the green console slot (OK messages)";
    wantedBy = [ "sysinit.target" ];
    before = [ "sysinit.target" "basic.target" ];
    after = [ "systemd-vconsole-setup.service" ];
    unitConfig.DefaultDependencies = false;
    serviceConfig = {
      Type = "oneshot";
      ExecStart = randomOkColor;
    };
  };

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="drm", KERNEL=="card[0-9]*", RUN+="${config.systemd.package}/bin/systemctl restart --no-block systemd-vconsole-setup.service"
  '';
}