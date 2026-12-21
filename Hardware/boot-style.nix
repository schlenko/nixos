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

  summary = pkgs.writeShellScript "boot-summary" ''
    export PATH=${lib.makeBinPath [ pkgs.coreutils pkgs.gawk ]}:$PATH
    ctl=${config.systemd.package}/bin/systemctl

    ok=$($ctl list-units --type=service --state=active --no-legend | wc -l)
    bad=$($ctl list-units --state=failed --no-legend | wc -l)
    secs=$(awk '{printf "%.1f", $1}' /proc/uptime)

    # palette slots (bright variants, see console.colors)
    B=$'\033[95m'      # border: purple
    G=$'\033[96m'      # success: bright cyan/mint
    R=$'\033[91m'      # failure: bright red
    Y=$'\033[93m'      # timer: yellow
    W=$'\033[97;1m'    # labels: bold white
    X=$'\033[0m'

    if [ "$bad" -eq 0 ]; then
      rc=$G; result="SUCCESS"; fc=$G
    else
      rc=$R; result="DEGRADED"; fc=$R
    fi

    row() { printf '%s║%s  %-20s%s%14s%s  %s║%s\n' "$B" "$W" "$1" "$2" "$3" "$X" "$B" "$X"; }

    printf '\n%s╔══════════════════════════════════════╗%s\n' "$B" "$X"
    printf '%s║%s%9s%sDO WHATEVER YOU WANT%s%9s%s║%s\n' "$B" "$X" "" "$W" "$X" "" "$B" "$X"
    printf '%s╠══════════════════════════════════════╣%s\n' "$B" "$X"
    row "Services loaded:" "$G" "$ok"
    row "Services failed:" "$fc" "$bad"
    row "Boot time:"       "$Y" "''${secs}s"
    row "Boot result:"     "$rc" "$result"
    printf '%s╚══════════════════════════════════════╝%s\n' "$B" "$X"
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

  systemd.services.boot-summary = {
    wantedBy = [ "graphical.target" ];
    after = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      StandardOutput = "tty";
      TTYPath = "/dev/console";
      ExecStart = summary;
    };
  };

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="drm", KERNEL=="card[0-9]*", RUN+="${config.systemd.package}/bin/systemctl restart --no-block systemd-vconsole-setup.service"
  '';
}