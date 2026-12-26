local util = require("modules.util")

local GAP = 0.3 -- seconds between each app, change this
local HOME = os.getenv("HOME")
local FLAG = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hypr-layout-done"
local WALLPAPER_DIR = HOME .. "/Pictures/Wallpapers/Best"
-- started one by one, in this order, after you unlock
local apps = {
    "waybar",
    -- kitty + codium stacked on the left, missioncenter full height on the right
    "bash " .. HOME .. "/.config/hypr/scripts/autostart-layout.sh",
}


local parts = {
    "for i in $(seq 30); do pgrep -x hyprlock >/dev/null && break; sleep 0.1; done",
    "while pgrep -x hyprlock >/dev/null; do sleep 0.2; done",
    "rm -f " .. FLAG,

    -- Set wallpaper first
    "awww img \"$(find " .. WALLPAPER_DIR .. " -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) | shuf -n 1)\" --transition-type wipe --transition-angle 135 --transition-duration 0.8 --transition-fps 60",

    -- Wait for the transition to finish
    "sleep 0.8",
}

for _, cmd in ipairs(apps) do
    parts[#parts + 1] = cmd .. " & sleep " .. GAP
end

parts[#parts + 1] = "touch " .. FLAG

hl.on("hyprland.start", function()
    -- daemon starts right away, ignoring the cached wallpaper, and is set to lack
    util.exec("awww-daemon --no-cache")
    util.exec("awww clear")
    util.exec("hyprlock")
    util.exec("swayosd-server")
    util.exec("hyprsunset -t 3000")
    util.exec("bash " .. HOME .. "/.config/hypr/scripts/monitor-layout.sh watch")
    util.exec("sh -c \"" .. table.concat(parts, "; "):gsub('"', '\\"'):gsub("%$", "\\$") .. "\"")
end)