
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

-- Any external monitor, on whatever port it lands on (HDMI, DP, USB-C...):
-- a safety-net placement so it's never left disabled before the dynamic
-- layout script (scripts/monitor-layout.sh, started from autostart.lua)
-- picks its real mode/position/workspaces a moment later. Port-independent
-- on purpose - see that script for why hardcoding a port name is the bug.
section("monitor fallback", function()
    hl.monitor({
        output = "",
        mode = "preferred",
        position = "auto",
        scale = 1,
    })
end)

-- Default workspace layout: 1-4 always on the laptop panel. External
-- monitors (5-9, or 5-7/8-10 with a second external) are bound dynamically
-- by scripts/monitor-layout.sh since which port/name they show up on varies.
section("workspace rules", function()
    for i = 1, 4 do
        hl.workspace_rule({ workspace = tostring(i), monitor = "eDP-1" })
    end
end)
