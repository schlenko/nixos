{ pkgs, lib, ... }:
{
  environment.systemPackages = with pkgs; [
    pkg-config
    fontconfig
    freetype
    openssl

    dbus
    zenity

    alsa-lib
    udev

    wayland
    libxkbcommon
    libGL
    vulkan-loader
    libx11
    libxcursor
    libxi
    libxrandr
    libxcb
  ];

  # Let pkg-config find the .pc files of everything above
  environment.variables.PKG_CONFIG_PATH = lib.makeSearchPath "lib/pkgconfig" (
    with pkgs; [
      alsa-lib.dev
      openssl.dev
      fontconfig.dev
      freetype.dev
      dbus.dev
      udev.dev
      wayland.dev
      libxkbcommon.dev
      libx11.dev
      libxcursor.dev
      libxi.dev
      libxrandr.dev
      libxcb.dev
    ]
  );

  # Runtime libs for winit/wgpu/egui (dlopen'd, so they must be on the loader path)
  environment.variables.LD_LIBRARY_PATH = lib.makeLibraryPath (
    with pkgs; [ alsa-lib vulkan-loader libxkbcommon wayland libGL ]
  );
}