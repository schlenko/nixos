
{ config, lib, pkgs, pkgs-unstable, inputs, ... }:
{
  users.users.t = {
    isNormalUser = true;
    shell = pkgs.zsh;

    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
      "libvirtd" 
      "kvm" 
    ];
  };

  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "en_US.UTF-8";

  services.xserver.xkb = {
    layout = "de";
  };


  programs.zsh = {
    enable = true;
    syntaxHighlighting.enable = true;
    autosuggestions.enable = true;

    shellAliases = {
      pkmn = "python3 /etc/nixos/Apps/pokemonscript/pokemon-colorscripts.py --random";
      wintonix = "sudo scp -r twin@192.168.122.4:/C:/Users/shared ~/";
      nixtowin = "sudo scp -r ~/shared twin@192.168.122.4:/C:/Users/";
      pipes = "pipes.sh -f 100 -r 0 -B -c 1 -c 2 -c 3 -c 4 -c 5 -c 6 -c 7";
      fetch = "reset; fastfetch -c ~/.config/fastfetch/nixos-01.jsonc; read -sk 1";
      cavabar = "kitten panel --edge=bottom --layer=top --override-exclusive-zone --exclusive-zone=0 --focus-policy=not-allowed --lines=10 -o background_opacity=0 -o background=#000000 -o window_padding_width=0 cava";
      tetris = "cargo run --manifest-path /etc/nixos/Apps/tetro-tui/Cargo.toml";
    };

    interactiveShellInit = ''
      if [ -f /etc/nixos/Apps/pokemonscript/pokemon-colorscripts.py ]; then
        python3 /etc/nixos/Apps/pokemonscript/pokemon-colorscripts.py --random
      fi
    '';

    ohMyZsh = {
      enable = true;
      plugins = [ "git" ];
    };
  };

    virtualisation.libvirtd = {
    enable = true;
    qemu = {
      swtpm.enable = true;
    };
  };
  programs.virt-manager.enable = true;
  virtualisation.spiceUSBRedirection.enable = true;

  programs.localsend.enable = true;

  networking.firewall = {
    allowedTCPPorts = [ 53317 ];
    allowedUDPPorts = [ 53317 ];
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024;
      priority = 0;
    }
  ];

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  boot.loader.systemd-boot.enable = true;   
  boot.loader.efi.canTouchEfiVariables = true;

  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  security.polkit.enable = true;

  networking.firewall.checkReversePath = "loose";

  # Dark polkit dialog
  systemd.user.services.polkit-gnome-agent = {
    description = "Polkit Authentication Agent";
    environment.GTK_THEME = "Adwaita:dark";
    serviceConfig = {
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 2;
    };
    wantedBy = [ "default.target" ];
  };

  # Dark GTK3 for root (GParted, anything run via sudo/pkexec)
  systemd.tmpfiles.rules = [
    "d /root/.config/gtk-3.0 0755 root root -"
    "L+ /root/.config/gtk-3.0/settings.ini - - - - ${pkgs.writeText "root-gtk-settings.ini" ''
      [Settings]
      gtk-application-prefer-dark-theme=1
      gtk-theme-name=Adwaita
    ''}"
  ];

  nixpkgs.flake.setFlakeRegistry = false;
  nixpkgs.flake.setNixPath = false;

  nix.registry.nixpkgs.to = {
    type = "git";
    url = "file:///etc/nixos";
  };
  
    nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nix.nixPath = [ "nixpkgs=flake:nixpkgs" ];  

  services.upower.enable = true;

  nixpkgs.config.allowUnfree = true;

  # virtualisation.libvirtd's virtchd service references pkgs.cloud-hypervisor
  # in its PATH unconditionally (since a recent nixpkgs update), even though
  # we only use libvirtd's qemu/kvm backend, not cloud-hypervisor itself.
  # That version is flagged insecure (GHSA-v7p5-939x-236r); allowing it here
  # just lets the build evaluate - we never actually run cloud-hypervisor guests.
  nixpkgs.config.permittedInsecurePackages = [
    "cloud-hypervisor-53.1"
  ];

  system.stateVersion = "25.11";

  environment.systemPackages = with pkgs; [
    adwaita-icon-theme

    hyprpaper
    hyprlock
    hyprpicker
      nemo-with-extensions   # if you actually want Nemo
      webp-pixbuf-loader     # webp
      libavif                # avif
      libheif                # heic/heif
      libjxl                 # jxl
      ffmpegthumbnailer
    pkgs-unstable.kitty
    rofi
    waybar
    eww
    mako
      libnotify
   (callPackage ./Apps/Packages/chromium-themed.nix { })
   mission-center

    git
    gh
    curl
    wget
    zip
    unzip
    python3
    bluetuith
    brightnessctl
    quickshell
    hyprsunset
    net-tools
    exploitdb
    arp-scan
    nmap
    nodejs
    rustc
    wayland
    libxkbcommon
    mesa
    libGL
    cargo
    pkg-config
    stdenv.cc


    wl-clipboard
    bluetui
    cmake
    bc
    jq
    wev
    playerctl
    lazygit
    lazydocker
    docker-compose
    fzf
    wayscriber
    imagemagick 
    papirus-icon-theme
    awww
    grim
    slurp
    msmtp

    sl
    (pkgs.cava.override {
      withSDL2 = true;
    })
    asciiquarium
    pipes
    cowsay
    fortune
    cmatrix
    nyancat
    genact
    pkgs-unstable.fastfetch

    dbeaver-bin
    xnviewmp
    gparted
    libreoffice
    trivy
    claude-code
    fontforge-gtk

    bettercap
    ghidra-bin
    gdb
    binutils
    file
    patchelf
    strace
    ltrace
    python3
    tcpdump

    prismlauncher
   ];

  environment.localBinInPath = true;

   programs.steam.enable = true;

  programs.chromium = {
    enable = true;

    extensions = [ "cdnlfphfngnfhjcnoikfhaomaaflaiie" ];

    extraOpts = {
      BrowserColorScheme = "dark";
      PasswordManagerEnabled = false;
    };

    initialPrefs = {
      bookmark_bar.visibility_state = 1;
    };
  };

  systemd.services.gpu-mode-reset = {
    wantedBy = [ "multi-user.target" ];
    serviceConfig.Type = "oneshot";
    script = "rm -f /var/lib/gpu-mode";
  };

  programs.hyprlock.enable = true;

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    package = pkgs-unstable.hyprland;
    portalPackage = pkgs-unstable.xdg-desktop-portal-hyprland;
  };

  services.greetd = {
    enable = true;

    settings = {
      default_session = {
        command = "${pkgs.uwsm}/bin/uwsm start -e -D Hyprland hyprland.desktop";
        user = "t";
      };
    };
  };

  programs.nix-ld.enable = true;

  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib
    zlib
  ];

programs.vscode = {
  enable = true;
  package = pkgs.vscodium;

  extensions = with pkgs.vscode-extensions; [
    bbenoist.nix
    ms-python.python
  ] ++ pkgs.vscode-utils.extensionsFromVscodeMarketplace [
    {
      publisher = "bbenoist";
      name = "QML";
      version = "1.0.0";
      sha256 = "sha256-tphnVlD5LA6Au+WDrLZkAxnMJeTCd3UTyTN1Jelditk=";
    }
  ];
};

  security.sudo.extraConfig = ''
    Defaults pwfeedback
  '';

  systemd.services.wpa_supplicant.environment.OPENSSL_CONF =
    "/etc/NetworkManager/certs/wpa_openssl.cnf";

  environment.etc."NetworkManager/certs/wpa_openssl.cnf".text = ''
    openssl_conf = default_conf

    [default_conf]
    ssl_conf = ssl_sect

    [ssl_sect]
    system_default = system_default_sect

    [system_default_sect]
    MinProtocol = TLSv1
    CipherString = DEFAULT@SECLEVEL=0
  '';

  networking.networkmanager.ensureProfiles.profiles."AP-SuS" = {
    connection = {
      id = "AP-SuS";
      type = "wifi";
    };

    wifi = {
      ssid = "AP-SuS";
    };

    wifi-security = {
      key-mgmt = "wpa-eap";
    };

    "802-1x" = {
      eap = "peap";
      identity = "NikolenkoL672";
      phase2-auth = "mschapv2";
      ca-cert = "/etc/NetworkManager/certs/musterschule-DC01-CA.pem";
    };
  };
}
