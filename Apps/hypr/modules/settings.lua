local util = require("modules.util")
local section, safe, exec = util.section, util.safe, util.exec

local plugin_dir = "/home/t/.local/share/hypr-plugins/"


-- Plugins
section("plugins.load", function()
    safe(hl.plugin.load, plugin_dir .. "libhyprtasking.so")
    safe(hl.plugin.load, plugin_dir .. "libhyprbars.so")
end)


-- General
section("config.general", function()
    hl.config({
        general = {
            gaps_out = {
                top = 36,
                right = 18,
                bottom = 24,
                left = 18,
            },
            border_size = 2,
            resize_on_border = true,
            layout = "dwindle",

            col = {

                 active_border = {
       
            colors = {
                "rgb(C3A5E6)",
                "rgb(000000)",
                "rgb(C3A5E6)",
                "rgb(000000)",
            },
        angle = 45,
    },
    inactive_border = "rgb(3F3F42)",
},
        },
    })
end)

hl.animation({
    leaf = "borderangle",
    enabled = true,
    speed = 80,
    bezier = "linear",
    style = "loop",
})

-- Decoration
section("config.decoration", function()
    hl.config({
        decoration = {
            shadow = {
                enabled = true,
                range = 1,
                render_power = 2,
                color = "rgb(C3A5E6)",
                color_inactive = "rgba(0,0,0,0)",
            },
            rounding = 0,
            active_opacity = 1.0,
            inactive_opacity = 1.0,

            blur = {
                enabled = true,
                size = 6,
                passes = 4,
                new_optimizations = true,
                xray = false,
                ignore_opacity = true,
                noise = 0.03,
                contrast = 2,
                brightness = 0.6,
                vibrancy = 1.0,
                vibrancy_darkness = 0.1,
                popups = true,
                special = false,
            },
        },
    })
end)


-- Input
section("config.input", function()
    hl.config({
        input = {
            kb_layout = "de,de",
            kb_model = "pc105",
            kb_options = "",

            repeat_rate = 50,
            repeat_delay = 300,

            sensitivity = 0,
            numlock_by_default = true,
            left_handed = false,
            follow_mouse = 1,
            float_switch_override_focus = false,

            touchpad = {
                disable_while_typing = false,
                clickfinger_behavior = false,
                middle_button_emulation = false,
                tap_to_click = true,
                drag_lock = false,
            },

            touchdevice = {
                enabled = true,
            },

            tablet = {
                transform = 0,
                left_handed = false,
            },
        },
    })
end)


-- Dwindle layout
section("config.dwindle", function()
    hl.config({
        dwindle = {
            preserve_split = true,
            smart_resizing = true,
            use_active_for_splits = true,
            smart_split = false,
            default_split_ratio = 1.0,
            split_bias = 0,
            precise_mouse_move = false,
        },
    })
end)

hl.config({
    misc = {
        session_lock_xray = true,
        session_lock_blur = true,
    },
})


-- Master layout
section("config.master", function()
    hl.config({
        master = {
            new_status = "slave",
            new_on_top = false,
            new_on_active = "none",
            orientation = "left",
            mfact = 0.55,
            slave_count_for_center_master = 2,
            center_master_fallback = "left",
            smart_resizing = true,
            drop_at_cursor = true,
            always_keep_position = false,
        },
    })
end)


-- Miscellaneous
section("config.misc", function()
    hl.config({
        misc = {
            disable_hyprland_logo = true,
            disable_splash_rendering = true,
            force_default_wallpaper = false,
            vrr = 0,
            mouse_move_enables_dpms = true,
            enable_swallow = false,
            swallow_regex = "^(kitty)$",
            focus_on_activate = false,
            initial_workspace_tracking = 0,
            middle_click_paste = false,
            enable_anr_dialog = true,
            anr_missed_pings = 15,
            allow_session_lock_restore = true,
            on_focus_under_fullscreen = 1,
        },
    })
end)


-- Binds behavior
section("config.binds", function()
    hl.config({
        binds = {
            workspace_back_and_forth = false,
            allow_workspace_cycles = false,
            pass_mouse_when_bound = false,
        },
    })
end)


-- XWayland
section("config.xwayland", function()
    hl.config({
        xwayland = {
            enabled = true,
            force_zero_scaling = true,
        },
    })
end)


-- Rendering
section("config.render", function()
    hl.config({
        render = {
            direct_scanout = 0,
        },
    })
end)


-- Cursor
section("config.cursor", function()
    hl.config({
        cursor = {
            sync_gsettings_theme = true,
            no_hardware_cursors = false,
            enable_hyprcursor = true,
            warp_on_change_workspace = 2,
            no_warps = true,
            no_break_fs_vrr = false,
            min_refresh_rate = 24,
            hotspot_padding = 1,
            inactive_timeout = 0,
            zoom_factor = 1.0,
            zoom_rigid = false,
            zoom_detached_camera = true,
            hide_on_key_press = true,
            hide_on_touch = false,
            hide_on_tablet = false,
            use_cpu_buffer = false,
        },
    })
end)


-- Gestures
section("config.gestures", function()
    hl.config({
        gestures = {
            workspace_swipe_invert = false,
            workspace_swipe_forever = true,
            workspace_swipe_distance = 100,
            workspace_swipe_create_new = false,
        },
    })
end)


-- Hyprtasking
section("config.hyprtasking", function()
    hl.config({
        plugin = {
            hyprtasking = {
                gestures = {
                    enabled = false,
                },

                exit_on_hovered = true,
                border_size = 0,
                gap_size = 0,
                bg_color = 0xff000000,

                grid = {
                    rows = 2,
                    cols = 2,
                },
            },
        },
    })
end)



-- Hyprbars
section("config.hyprbars", function()
    hl.config({
        plugin = {
            hyprbars = {
                bar_height = 24,
                bar_padding = 4,
                bar_button_padding = 6,
                bar_precedence_over_border = true,
                bar_part_of_window = true,

                -- Black at 50% over the blur, same as kitty's background_opacity 0.5
                -- and close to waybar, which is pure blur with a 1% black tint.
                bar_color = "rgba(00000080)",
                bar_blur = true,
                bar_buttons_alignment = "left",

                bar_text_font = "Chivo",
                bar_text_weight = 800,
                bar_text_size = 13,

                col = {
                    text = "rgba(c4a7e7ff)",
                },

                icon_on_hover = false,
            },
        },
    })

    -- Close button
    hl.plugin.hyprbars.add_button({
        bg_color = "rgba(00000000)",
        fg_color = "rgba(c4a7e7ff)",
        size = 18,
        icon = "×",
        action = [[hyprctl dispatch 'hl.dsp.window.close()']],
    })

    -- Fullscreen button
    hl.plugin.hyprbars.add_button({
        bg_color = "rgba(00000000)",
        fg_color = "rgba(c4a7e7ff)",
        size = 18,
        icon = "□",
        action = [[hyprctl dispatch 'hl.dsp.window.fullscreen()']],
    })
end)


-- Overview UI synchronization
section("config.overview_fix", function()
    local hidden = false

    local function waybar_toggle()
        hl.dispatch(
            hl.dsp.exec_cmd("pkill -SIGUSR1 waybar")
        )
    end

    local function set_ui(visible)
        hl.config({
            plugin = {
                hyprbars = {
                    enabled = visible,
                },
            },
        })

        if visible == hidden then
            waybar_toggle()
            hidden = not visible
        end
    end

    function toggle_overview(mode)
        if hl.plugin.hyprtasking.is_active() then
            hl.plugin.hyprtasking.toggle(mode)
            set_ui(true)
        else
            set_ui(false)
            hl.plugin.hyprtasking.toggle(mode)
        end
    end

    local function restore_ui()
        if not hl.plugin.hyprtasking.is_active() then
            set_ui(true)
        end
    end

    hl.on("window.active", restore_ui)
    hl.on("workspace.active", restore_ui)
end)
