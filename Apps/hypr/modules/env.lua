local section = require("modules.util").section

section("env", function()
    hl.env("DOTS_VERSION", "2.3.26.4")

    -- Hybrid graphics: Intel iGPU drives the internal panel (eDP-1), the
    -- NVIDIA dGPU owns the physical HDMI port. Without this, wlroots only
    -- opens the primary (Intel) DRM node and never sees HDMI-A-1 at all.
    -- First device = primary renderer, rest = scanout-only secondary GPUs.
    hl.env("WLR_DRM_DEVICES", "/dev/dri/by-path/pci-0000:00:02.0-card:/dev/dri/by-path/pci-0000:01:00.0-card")

    hl.env("GDK_BACKEND", "wayland,x11,*")
    hl.env("QT_QPA_PLATFORM", "wayland;xcb")
    hl.env("CLUTTER_BACKEND", "wayland")

    hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
    hl.env("XDG_SESSION_DESKTOP", "Hyprland")
    hl.env("XDG_SESSION_TYPE", "wayland")

    hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
    hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
    hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
    hl.env("QT_STYLE_OVERRIDE", "Fusion")
    hl.env("QT_QUICK_CONTROLS_STYLE", "Basic")

    hl.env("GDK_SCALE", "1")
    hl.env("QT_SCALE_FACTOR", "1")

    hl.env("HYPRCURSOR_THEME", "Adwaita")
    hl.env("HYPRCURSOR_SIZE", "24")
    hl.env("XCURSOR_THEME", "Adwaita")
    hl.env("XCURSOR_SIZE", "24")

    hl.env("MOZ_ENABLE_WAYLAND", "1")
    hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
    hl.env("GSK_RENDERER", "ngl")
end)