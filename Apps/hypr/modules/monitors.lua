
local section = require("modules.util").section

-- Laptop display
section("monitor", function()
    hl.monitor({
        output = "eDP-1",
        mode = "highrr",
        position = "0x0",
        scale = 1,
    })
end)

-- Virtual display (keep only if you need it)
section("monitor", function()
    hl.monitor({
        output = "Virtual-1",
        mode = "1280x720@60",
        position = "0x0",
        scale = 1,
    })
end)

-- External monitor (HDMI, wired to the NVIDIA GPU) - plug and play:
-- "preferred" picks the monitor's own best mode via EDID instead of a
-- hardcoded resolution/refresh rate, so any display just works.
section("monitor", function()
    hl.monitor({
        output = "HDMI-A-1",
        mode = "preferred",
        position = "auto-up",
        scale = 1,
    })
end)

-- Fallback: disable HDMI-A-1 cleanly when nothing is plugged in, and treat
-- any other/future external output the same way (preferred mode, auto
-- placement) so new monitors on other ports work without editing this file.
section("monitor fallback", function()
    hl.monitor({
        output = "",
        mode = "preferred",
        position = "auto",
        scale = 1,
    })
end)

-- Default workspace layout
section("workspace rules", function()
    for i = 5, 10 do
        hl.workspace_rule({ workspace = tostring(i), monitor = "HDMI-A-1" })
    end
    for i = 1, 4 do
        hl.workspace_rule({ workspace = tostring(i), monitor = "eDP-1" })
    end
end)
