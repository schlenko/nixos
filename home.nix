{ config, lib, pkgs, pkgs-unstable, inputs, ... }:
let
  appsPath = ./Apps;
  link = path: config.lib.file.mkOutOfStoreSymlink "/etc/nixos/Apps/${path}";

  wh = pkgs.callPackage (appsPath + "/Packages/wh.nix") { };
  latto = pkgs.callPackage (appsPath + "/latto/latto.nix") {src = appsPath + "/latto"; };
  looking-glass-client = pkgs.callPackage (appsPath + "/Packages/looking-glass-client.nix") { };
  rofi-wall = pkgs.callPackage (appsPath + "/Packages/rofi-wall.nix") { };
  tui-globe = pkgs.callPackage(appsPath + "/Packages/tui-globe/tui-globe.nix") { }; 
  waycat-font = pkgs.callPackage (appsPath + "/Packages/waycat-font.nix") { };
  mako-tools = pkgs.callPackage (appsPath + "/mako/tools.nix") { };
    inherit (mako-tools) notify-sound battery-notify usb-notify bluetooth-notify wifi-notify nixos-rebuild-notify;

  hyprtasking = pkgs-unstable.hyprlandPlugins.hyprtasking.overrideAttrs (old: {
    version = "0-unstable-${builtins.substring 0 8 inputs.hyprtasking-src.lastModifiedDate}";
    src = inputs.hyprtasking-src;
  });
in
{
  home.username = "t";
  home.homeDirectory = "/home/t";
  home.stateVersion = "25.11";

  imports = [
    (appsPath + "/gtk-3.0/nemo.nix")
  ];

  qt = {
    enable = true;
    platformTheme.name = "gtk";
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications."inode/directory" = "nemo.desktop";
  };

  dconf.settings = {
    "org/gnome/desktop/interface".color-scheme = "prefer-dark";

    "org/cinnamon/desktop/default-applications/terminal" = {
      exec = "kitty";
      exec-arg = "";
    };

    "org/nemo/preferences" = {
      show-image-thumbnails = "always";
      thumbnail-limit = lib.hm.gvariant.mkUint64 104857600; # 100 MB
      enable-delete = true;
    };
  };

  home.packages = [
    looking-glass-client
    wh
    tui-globe
    rofi-wall
    latto 

   notify-sound
   battery-notify
   usb-notify
   bluetooth-notify
   wifi-notify
   nixos-rebuild-notify

    pkgs.swayosd
    pkgs.mako
    pkgs.libnotify
    pkgs.awww

    pkgs.google-fonts
    pkgs.nerd-fonts.symbols-only
      waycat-font
  ];


    systemd.user.services.mako = {
    Unit = {
      Description = "Mako notification daemon";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      Type = "dbus";
      BusName = "org.freedesktop.Notifications";
      ExecStart = "${pkgs.mako}/bin/mako";
      ExecReload = "${pkgs.mako}/bin/makoctl reload";
      Environment = "PATH=${lib.makeBinPath [ notify-sound pkgs.bash pkgs.coreutils ]}";
      Restart = "always";
      RestartSec = 1;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.battery-notify = {
    Unit = {
      Description = "Battery notifications";
      After = [ "graphical-session.target" "mako.service" ];
      Wants = [ "mako.service" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${battery-notify}/bin/battery-notify";
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.usb-notify = {
    Unit = {
      Description = "USB notifications";
      After = [ "graphical-session.target" "mako.service" ];
      Wants = [ "mako.service" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${usb-notify}/bin/usb-notify";
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

    systemd.user.services.bluetooth-notify = {
    Unit = {
      Description = "Bluetooth notifications";
      After = [ "graphical-session.target" "mako.service" ];
      Wants = [ "mako.service" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${bluetooth-notify}/bin/bluetooth-notify";
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.wifi-notify = {
    Unit = {
      Description = "Wi-Fi notifications";
      After = [ "graphical-session.target" "mako.service" ];
      Wants = [ "mako.service" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${wifi-notify}/bin/wifi-notify";
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

fonts.fontconfig = {
  enable = true;
  defaultFonts = {
    sansSerif = [ "IBM Plex Sans" ];
    serif = [ "IBM Plex Serif" ];
    monospace = [ "IBM Plex Mono" ];
  };
};

  home.file.".config/hypr".source = link "hypr";
  home.file.".config/kitty".source = link "kitty";
  home.file.".config/rofi".source = link "rofi";
  home.file.".config/waybar".source = link "waybar";
  home.file.".config/gtk-3.0".source = link "gtk-3.0";
  home.file.".local/share/wallpaper".source = link "wallpaper";
  home.file.".config/mako".source = link "mako";
  home.file.".config/looking-glass".source = link "looking-glass";
  home.file.".config/fastfetch".source = link "fastfetch";
  home.file.".config/cava".source = link "cava";
  home.file.".config/latto/config.json".source = link "latto/config.json";
  home.file.".config/swayosd".source = link "/swayosd";


  home.file.".zshrc".source = link "zsh/.zshrc";
  home.file.".oh-my-zsh/custom/themes".source = link "zsh/themes";
  home.file.".config/zsh/bongocat.zsh".source = link "zsh/bongocat.zsh";


  home.file.".local/share/hypr-plugins/libhyprtasking.so".source =
    "${hyprtasking}/lib/libhyprtasking.so";

  home.file.".local/share/hypr-plugins/libhyprbars.so".source =
    "${pkgs-unstable.hyprlandPlugins.hyprbars}/lib/libhyprbars.so";

  programs.home-manager.enable = true;
}