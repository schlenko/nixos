
local util = require("modules.util")
local section, safe, exec = util.section, util.safe, util.exec

section("gestures", function()

    -- 3 fingers left/right: switch workspace
    safe(hl.gesture, {
        fingers = 3,
        direction = "horizontal",
        action = "workspace",
    })

    -- 3 fingers up: fullscreen
    safe(hl.gesture, {
        fingers = 3,
        direction = "up",
        action = "fullscreen",
    })

    -- 3 fingers down: mute toggle
    safe(hl.gesture, {
        fingers = 3,
        direction = "down",
        action = function()
            exec("swayosd-client --output-volume mute-toggle")
        end,
    })

    -- 4 fingers: throttled volume control
    local sensitivity = 5
    local volume_movement = 0
    local volume_update_interval = 20
    local last_volume_update = 0

    local function apply_volume()
        local steps = math.floor(volume_movement / sensitivity)

        if steps == 0 then
            return
        end

        volume_movement = volume_movement - steps * sensitivity

        if steps > 0 then
            exec("swayosd-client --output-volume +" .. steps)
        else
            exec("swayosd-client --output-volume=-" .. math.abs(steps))
        end
    end

    safe(hl.gesture, {
        fingers = 4,
        direction = "vertical",

        action = {
            start = function(e)
                volume_movement = 0
                last_volume_update = e.time_ms
            end,

            update = function(e)
                volume_movement = volume_movement - e.delta.y

                if e.time_ms - last_volume_update >= volume_update_interval then
                    apply_volume()
                    last_volume_update = e.time_ms
                end
            end,

            finish = function(e)
                apply_volume()
                volume_movement = 0
            end,
        },
    })

    -- 4 fingers: throttled brightness control
    local brightness_sensitivity = 5
    local brightness_movement = 0
    local brightness_update_interval = 20
    local last_brightness_update = 0

    local function apply_brightness()
        local steps = math.floor(
            brightness_movement / brightness_sensitivity
        )

        if steps == 0 then
            return
        end

        brightness_movement =
            brightness_movement - steps * brightness_sensitivity

        if steps > 0 then
            exec("swayosd-client --brightness +" .. steps)
        else
            exec("swayosd-client --brightness=-" .. math.abs(steps))
        end
    end

    safe(hl.gesture, {
        fingers = 4,
        direction = "horizontal",

        action = {
            start = function(e)
                brightness_movement = 0
                last_brightness_update = e.time_ms
            end,

            update = function(e)
                brightness_movement =
                    brightness_movement + e.delta.x

                if e.time_ms - last_brightness_update >=
                    brightness_update_interval then

                    apply_brightness()
                    last_brightness_update = e.time_ms
                end
            end,

            finish = function(e)
                apply_brightness()
                brightness_movement = 0
            end,
        },
    })

    -- SUPER + 3 fingers vertical: browser-style zoom
    local zoom = 1.0
    local zoom_rate = 0.04
    local zoom_max = 10.0
    local zoom_osd_sent = 1.0

    local function set_zoom(z)
        z = math.max(1.0, math.min(z, zoom_max))
        if z == zoom then return end

        zoom = z
        hl.config({ cursor = { zoom_factor = zoom } })

        if math.abs(zoom - zoom_osd_sent) >= 0.1
            or zoom == 1.0
            or zoom == zoom_max then

            zoom_osd_sent = zoom

            exec(string.format(
                'swayosd-client --custom-progress %.2f --custom-progress-text "Zoom %.1fx" --custom-icon zoom-in',
                (zoom - 1.0) / (zoom_max - 1.0), zoom
            ))
        end
    end

    safe(hl.gesture, {
        fingers = 3,
        direction = "vertical",
        mods = "SUPER",

        action = {
            start = function(e) end,

            update = function(e)
                set_zoom(zoom * math.exp(-e.delta.y * zoom_rate))
            end,

            finish = function(e) end,
        },
    })

        -- SUPER + 4 fingers horizontal: color temperature
    local temp_min = 1500
    local temp_max = 6000
    local temp_rate = 10
    local temp_step = 50
    local temp_update_interval = 20   -- ms between hyprsunset + OSD updates
    local temp = temp_max
    local temp_sent = temp_max
    local last_temp_update = 0

    local function apply_temp()
        local snapped = math.floor(temp / temp_step + 0.5) * temp_step

        if snapped == temp_sent then return end
        temp_sent = snapped

        exec("hyprctl hyprsunset temperature " .. snapped)

        exec(string.format(
            'swayosd-client --custom-progress %.2f --custom-progress-text "%d K" --custom-icon weather-clear-night',
            (snapped - temp_min) / (temp_max - temp_min), snapped
        ))
    end

    safe(hl.gesture, {
        fingers = 4,
        direction = "horizontal",
        mods = "SUPER",

        action = {
            start = function(e)
                last_temp_update = e.time_ms
            end,

            update = function(e)
                temp = math.max(temp_min, math.min(temp + e.delta.x * temp_rate, temp_max))

                if e.time_ms - last_temp_update >= temp_update_interval then
                    apply_temp()
                    last_temp_update = e.time_ms
                end
            end,

            finish = function(e)
                apply_temp()
            end,
        },
    })

end)
