{ config, lib, pkgs, ... }:

let
  okColors = [ "ff5c8a" "5de4c7" "ffd166" "6ea8fe" "bd93f9" "78c8ff" ];

  # POSIX sh, so it runs in busybox (initrd) and bash (main system).
  # Picks a color once per boot (state in /run) and sets palette slot 2.
  okColorSnippet = ''
    state=/run/random-ok-color
    if [ ! -s "$state" ]; then
      read -r uuid < /proc/sys/kernel/random/uuid
      n=$(( 0x''${uuid%%-*} % ${toString (builtins.length okColors)} ))
      set -- ${lib.concatStringsSep " " okColors}
      shift "$n"
      echo "$1" > "$state"
    fi
    read -r color < "$state"
    printf '\033]P2%s' "$color" > /dev/tty0
  '';

  applyOkColor = pkgs.writeShellScript "apply-ok-color" okColorSnippet;
in
{
  console = {
    earlySetup = true;
    font = "ter-v12n";
    packages = [ pkgs.terminus_font ];
    keyMap = "de";
    colors = [
      "000000" # 0  background
      "ff5c8a" # 1  red
      "5de4c7" # 2  green slot (randomized at boot)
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

  # Stage 1: classic scripted initrd (no [ OK ] lines, small font loaded early).
  # Runs after udev, so a GPU driver loading in the initrd can't reset it.
  boot.initrd.systemd.enable = false;
  boot.initrd.postDeviceCommands = lib.mkAfter okColorSnippet;

  # Stage 2: re-apply the same color whenever vconsole-setup runs.
  systemd.services.systemd-vconsole-setup.serviceConfig.ExecStartPost = "${applyOkColor}";

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="drm", KERNEL=="card[0-9]*", RUN+="${config.systemd.package}/bin/systemctl restart --no-block systemd-vconsole-setup.service"
  '';
}