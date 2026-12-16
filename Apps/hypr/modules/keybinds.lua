
local section = require("modules.util").section
local vars = require("modules.vars")

local mainMod = vars.mainMod

section("binds.apps", function()
    hl.bind(mainMod .. " + Y",
        hl.dsp.exec_cmd(vars.terminal),
        { description = "Open terminal" })

    hl.bind(mainMod .. " + SPACE",
        hl.dsp.exec_cmd("pkill rofi || " .. vars.launcher),
        { description = "App launcher" })

    hl.bind(mainMod .. " + B",
        hl.dsp.exec_cmd("xdg-open https://"),
        { description = "Open default browser" })

    hl.bind(mainMod .. " + C",
        hl.dsp.exec_cmd("codium"),
        { description = "Open VSCodium" })

    hl.bind(mainMod .. " + SHIFT + C",
        hl.dsp.exec_cmd("codium /etc/nixos"),
        { description = "Open VSCodium in /etc/nixos" })

    hl.bind(mainMod .. " + L",
        hl.dsp.exec_cmd("hyprlock"),
        { description = "Lock screen" })

    hl.bind(mainMod .. " + A",
        hl.dsp.exec_cmd("/etc/nixos/Apps/sidebars/chromium-wrapper/launch.sh"),
        { description = "Chromium Apps Sidebar" })

    hl.bind(mainMod .. " + SHIFT + A",
        hl.dsp.exec_cmd("/etc/nixos/Apps/sidebars/command-launcher/launch.sh"),
        { description = "Command launcher" })

    hl.bind(mainMod .. " + CTRL + A",
        hl.dsp.exec_cmd("bash " .. os.getenv("HOME") .. "/.config/waybar/scripts/latto-toggle.sh"),
        { description = "Toggle latto" })

    hl.bind(mainMod .. " + SHIFT + W",
        hl.dsp.exec_cmd("rofi-wall"),
        { description = "Wallpaper picker" })

    hl.bind(mainMod .. " + D",
        hl.dsp.exec_cmd("wayscriber --active"),
        { description = "Show Wayscriber" })

    hl.bind(mainMod .. " + S",
        hl.dsp.exec_cmd([[mkdir -p "$HOME/Screenshots"; f="$HOME/Screenshots/$(date +%F_%H-%M-%S).png"; region="$(slurp)" || exit 0; sleep 0.3; grim -g "$region" "$f" && wl-copy < "$f" && notify-send -a screenshot "Screenshot saved" "$f"]]),
        { description = "Screenshot region" })

    hl.bind(mainMod .. "+ W", hl.dsp.exec_cmd([[dir="$HOME/Pictures/Wallpapers/Best"; state="$HOME/.cache/wallpaper-shuffle"; mkdir -p "$state"; find "$dir" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort > "$state/all"; if [ ! -s "$state/bag" ] || ! cmp -s "$state/all" "$state/previous"; then shuf "$state/all" > "$state/bag"; cp "$state/all" "$state/previous"; fi; choice="$(head -n 1 "$state/bag")"; tail -n +2 "$state/bag" > "$state/tmp"; mv "$state/tmp" "$state/bag"; last="$(cat "$state/last" 2>/dev/null)"; if [ "$choice" = "$last" ] && [ -s "$state/bag" ]; then next="$(head -n 1 "$state/bag")"; sed -i '1d' "$state/bag"; printf '%s\n' "$choice" >> "$state/bag"; choice="$next"; fi; if [ -n "$choice" ]; then printf '%s\n' "$choice" > "$state/last"; awww img "$choice" --transition-type wipe --transition-angle 135 --transition-duration 0.8 --transition-fps 60; fi]]), { description = "Random wallpaper" })

    -- Media playback: SUPER + Arrow keys
    hl.bind(mainMod .. " + DOWN",
        hl.dsp.exec_cmd("playerctl play-pause"),
        { description = "Play / Pause media" })

    hl.bind(mainMod .. " + UP",
        hl.dsp.exec_cmd("playerctl position 5+"),
        { description = "Seek forward 5 seconds" })

    hl.bind(mainMod .. " + SHIFT + UP",
        hl.dsp.exec_cmd("playerctl position 5-"),
        { description = "Seek backward 5 seconds" })

    hl.bind(mainMod .. " + RIGHT",
        hl.dsp.exec_cmd("playerctl next"),
        { description = "Next track" })

    hl.bind(mainMod .. " + LEFT",
        hl.dsp.exec_cmd("playerctl previous"),
        { description = "Previous track" })
end)


-- Window management
section("binds.window", function()
    hl.bind(mainMod .. " + Q",
        hl.dsp.window.close(),
        { description = "Close window" })

    hl.bind(mainMod .. " + SHIFT + V",
        hl.dsp.window.float({ action = "toggle" }),
        { description = "Toggle floating" })

    local rotate_step = 0

    hl.bind(mainMod .. " + V",
        function()
            rotate_step = (rotate_step + 1) % 2

            hl.dispatch(hl.dsp.layout("togglesplit"))

            -- every second press, swap the two windows as well
            if rotate_step == 0 then
                hl.dispatch(hl.dsp.layout("swapsplit"))
            end
        end,
        { description = "Rotate split (cycle window positions)" })

    hl.bind(mainMod .. " + F",
        hl.dsp.window.fullscreen(),
        { description = "Toggle fullscreen" })

    -- Window focus: SUPER + CTRL + Arrow keys
    hl.bind(mainMod .. " + CTRL + LEFT",
        hl.dsp.focus({ direction = "left" }),
        { description = "Focus left" })

    hl.bind(mainMod .. " + CTRL + RIGHT",
        hl.dsp.focus({ direction = "right" }),
        { description = "Focus right" })

    hl.bind(mainMod .. " + CTRL + UP",
        hl.dsp.focus({ direction = "up" }),
        { description = "Focus up" })

    hl.bind(mainMod .. " + CTRL + DOWN",
        hl.dsp.focus({ direction = "down" }),
        { description = "Focus down" })
end)


-- Overview
hl.bind("SUPER + code:49",
    function()
        toggle_overview("cursor")
    end)


-- Mouse
section("binds.mouse", function()
    hl.bind(mainMod .. " + mouse:272",
        hl.dsp.window.drag(),
        { description = "Move window", mouse = true })

    hl.bind(mainMod .. " + ALT + mouse:272",
        hl.dsp.window.resize(),
        { description = "Resize window", mouse = true })
end)


-- Resize windows
section("binds.resize", function()
    hl.bind(mainMod .. " + SHIFT + LEFT",
        hl.dsp.window.resize({ x = -50, y = 0, relative = true }),
        { description = "Resize left" })

    hl.bind(mainMod .. " + SHIFT + RIGHT",
        hl.dsp.window.resize({ x = 50, y = 0, relative = true }),
        { description = "Resize right" })

    hl.bind(mainMod .. " + SHIFT + UP",
        hl.dsp.window.resize({ x = 0, y = -50, relative = true }),
        { description = "Resize up" })

    hl.bind(mainMod .. " + SHIFT + DOWN",
        hl.dsp.window.resize({ x = 0, y = 50, relative = true }),
        { description = "Resize down" })
end)


-- Swap windows
section("binds.swap", function()
    hl.bind(mainMod .. " + ALT + LEFT",
        hl.dsp.window.swap({ direction = "l" }),
        { description = "Swap window left" })

    hl.bind(mainMod .. " + ALT + RIGHT",
        hl.dsp.window.swap({ direction = "r" }),
        { description = "Swap window right" })

    hl.bind(mainMod .. " + ALT + UP",
        hl.dsp.window.swap({ direction = "u" }),
        { description = "Swap window up" })

    hl.bind(mainMod .. " + ALT + DOWN",
        hl.dsp.window.swap({ direction = "d" }),
        { description = "Swap window down" })
end)


-- Workspace navigation
section("binds.workspace.nav", function()
    hl.bind(mainMod .. " + TAB",
        hl.dsp.focus({ workspace = "m+1" }),
        { description = "Next workspace" })

    hl.bind(mainMod .. " + SHIFT + TAB",
        hl.dsp.focus({ workspace = "m-1" }),
        { description = "Previous workspace" })

    hl.bind(mainMod .. " + mouse_down",
        hl.dsp.focus({ workspace = "e+1" }),
        { description = "Next workspace" })

    hl.bind(mainMod .. " + mouse_up",
        hl.dsp.focus({ workspace = "e-1" }),
        { description = "Previous workspace" })

    hl.bind(mainMod .. " + PERIOD",
        hl.dsp.focus({ workspace = "e+1" }),
        { description = "Next workspace" })

    hl.bind(mainMod .. " + COMMA",
        hl.dsp.focus({ workspace = "e-1" }),
        { description = "Previous workspace" })
end)


-- Numbered workspaces
section("binds.workspace.numbers", function()
    local workspaceKeys = {
        { "code:10", 1 },
        { "code:11", 2 },
        { "code:12", 3 },
        { "code:13", 4 },
        { "code:14", 5 },
        { "code:15", 6 },
        { "code:16", 7 },
        { "code:17", 8 },
        { "code:18", 9 },
        { "code:19", 10 },
    }

    for _, item in ipairs(workspaceKeys) do
        local key, ws = item[1], item[2]

        hl.bind(mainMod .. " + " .. key,
            hl.dsp.focus({ workspace = ws }),
            { description = "Workspace " .. ws })

        hl.bind(mainMod .. " + SHIFT + " .. key,
            hl.dsp.window.move({ workspace = ws, follow = false }),
            { description = "Move silently to workspace " .. ws })

    end
end)





-- FN Buttons
section("binds.media", function()
    hl.bind("XF86AudioMute",
        hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"),
        { description = "Mute volume" })

    hl.bind("XF86AudioLowerVolume",
        hl.dsp.exec_cmd("swayosd-client --output-volume lower"),
        { description = "Volume down" })

    hl.bind("XF86AudioRaiseVolume",
        hl.dsp.exec_cmd("swayosd-client --output-volume raise"),
        { description = "Volume up" })

    hl.bind("XF86Launch6",
        hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"),
        { description = "Mute microphone" })

    hl.bind("XF86MonBrightnessDown",
        hl.dsp.exec_cmd("swayosd-client --brightness lower"),
        { description = "Brightness down" })

    hl.bind("XF86MonBrightnessUp",
        hl.dsp.exec_cmd("swayosd-client --brightness raise"),
        { description = "Brightness up" })
end)
