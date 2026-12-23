-- =============================================================================
-- Hyprland Lua configuration
-- Designed for: minimal dark desktop, Intel graphics, 8 GB RAM
-- Requires Hyprland 0.55+ with the native Lua configuration API.
--
-- Main config: ~/.config/hypr/hyprland.lua
-- Keep a backup of your current config before replacing it.
-- =============================================================================


-- =============================================================================
-- 1. MONITORS
-- =============================================================================

-- Automatically use the preferred mode and scale for the connected display.
-- Change this only if you need a custom resolution or scaling.
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = "auto",
})


-- =============================================================================
-- 2. APPLICATIONS
-- =============================================================================

local terminal      = "wezterm"
local fileManager   = "nautilus"
local browser       = "firefox"
local launcher = "qs -c raix ipc call raix toggle"
local lockScreen    = "qs -c raix-lock"
local colorPicker   = "hyprpicker -a"
local audioControl  = "pavucontrol"
local imageViewer   = "imv"
local wallpaper     = "qs -c raix-wallpaper"

local mainMod = "SUPER"


-- =============================================================================
-- 3. ENVIRONMENT & DARK THEME
-- =============================================================================

-- Cursor
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Prefer native Wayland for toolkits that support it.
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("NIXOS_OZONE_WL", "1")

-- GTK applications: use the dark Adwaita variant when it is installed.
-- Install an Adwaita-compatible dark theme if your system does not have it.
hl.env("GTK_THEME", "Adwaita:dark")


-- =============================================================================
-- 4. AUTOSTART
-- =============================================================================

hl.on("hyprland.start", function()
    -- Desktop services
    hl.exec_cmd("qs -c raix-bar")
    hl.exec_cmd("mako")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")

    -- Raix Launcher daemon
    hl.exec_cmd("qs -c raix -d")



    -- Clipboard history (text and images)
    hl.exec_cmd("wl-paste --watch cliphist store")

    -- Cursor theme
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 24")

    -- Ask GTK/libadwaita apps to prefer dark appearance.
    
end)


-- =============================================================================
-- 5. GENERAL APPEARANCE
-- =============================================================================

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",

        col = {
            active_border = {
                colors = {
                    "rgba(250, 250, 250, 0.90)",
                    "rgba(30, 25, 25, 0.90)",
                },
                angle = 45,
            },
            inactive_border = "rgba(454052aa)",
        },
    },

    decoration = {
        rounding = 12,
        rounding_power = 2,

        active_opacity = 1.0,
        inactive_opacity = 0.94,
        dim_inactive = true,
        dim_strength = 0.08,

        shadow = {
            enabled = true,
            range = 12,
            render_power = 3,
            color = "rgba(00000055)",
        },

        -- Keep blur subtle to avoid wasting resources on an 8 GB system.
        blur = {
            enabled = true,
            size = 3,
            passes = 1,
            vibrancy = 0.12,
        },
    },

    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0,

        touchpad = {
            natural_scroll = true,
            drag_lock = false,
            disable_while_typing = true,
        },
    },

    dwindle = {
        preserve_split = true,
        smart_split = true,
        smart_resizing = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
    },

    cursor = {
        inactive_timeout = 5,
    },
})


-- =============================================================================
-- 6. ANIMATIONS
-- =============================================================================

hl.curve("smoothOut", {
    type = "bezier",
    points = {
        { 0.16, 1.0 },
        { 0.30, 1.0 },
    },
})

hl.curve("smoothInOut", {
    type = "bezier",
    points = {
        { 0.65, 0.0 },
        { 0.35, 1.0 },
    },
})

hl.curve("quickOut", {
    type = "bezier",
    points = {
        { 0.20, 0.0 },
        { 0.00, 1.0 },
    },
})

hl.animation({
    leaf = "global",
    enabled = true,
    speed = 5,
    bezier = "smoothOut",
})

hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 5,
    bezier = "smoothOut",
})

hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 4,
    bezier = "smoothOut",
    style = "popin 85%",
})

hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 3,
    bezier = "quickOut",
    style = "popin 85%",
})

hl.animation({
    leaf = "fadeIn",
    enabled = true,
    speed = 3,
    bezier = "smoothOut",
})

hl.animation({
    leaf = "fadeOut",
    enabled = true,
    speed = 3,
    bezier = "quickOut",
})

hl.animation({
    leaf = "fade",
    enabled = true,
    speed = 3,
    bezier = "smoothOut",
})

hl.animation({
    leaf = "layers",
    enabled = true,
    speed = 4,
    bezier = "smoothOut",
})

hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 4,
    bezier = "smoothInOut",
    style = "slide",
})


-- =============================================================================
-- 7. INPUT GESTURES & DEVICE TUNING
-- =============================================================================

-- Three-finger horizontal swipe switches workspaces.
if hl.gesture then
    hl.gesture({
        fingers = 3,
        direction = "horizontal",
        action = "workspace",
    })
end


-- =============================================================================
-- 8. KEYBINDINGS — APPLICATIONS
-- =============================================================================

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(launcher))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd(colorPicker))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(audioControl))
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd(imageViewer))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(lockScreen))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(wallpaper))



-- =============================================================================
-- 9. KEYBINDINGS — WINDOW MANAGEMENT
-- =============================================================================

-- Close focused window
hl.bind(mainMod .. " + C", hl.dsp.window.close())

-- Toggle floating mode
hl.bind(mainMod .. " + V", hl.dsp.window.float({
    action = "toggle",
}))

-- Center the active window (works when the window is floating).
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.window.center())

-- Raise the active floating window above other windows.
hl.bind(mainMod .. " + T", hl.dsp.window.alter_zorder({
    mode = "top",
}))

-- Send the active window back to the normal/bottom stacking order.
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.window.alter_zorder({
    mode = "bottom",
}))

-- Toggle fullscreen
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({
    action = "toggle",
}))

-- Toggle pseudo tiling
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())

-- Toggle split direction
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

-- Move focused window in the tiling direction
hl.bind(mainMod .. " + SHIFT + LEFT", hl.dsp.window.move({
    direction = "left",
}))
hl.bind(mainMod .. " + SHIFT + RIGHT", hl.dsp.window.move({
    direction = "right",
}))
hl.bind(mainMod .. " + SHIFT + UP", hl.dsp.window.move({
    direction = "up",
}))
hl.bind(mainMod .. " + SHIFT + DOWN", hl.dsp.window.move({
    direction = "down",
}))


-- =============================================================================
-- 10. KEYBINDINGS — FOCUS
-- =============================================================================

hl.bind(mainMod .. " + LEFT", hl.dsp.focus({
    direction = "left",
}))
hl.bind(mainMod .. " + RIGHT", hl.dsp.focus({
    direction = "right",
}))
hl.bind(mainMod .. " + UP", hl.dsp.focus({
    direction = "up",
}))
hl.bind(mainMod .. " + DOWN", hl.dsp.focus({
    direction = "down",
}))

-- Focus the previously focused window
hl.bind(mainMod .. " + TAB", hl.dsp.focus({
    urgent_or_last = true,
}))


-- =============================================================================
-- 11. KEYBINDINGS — RESIZE WINDOWS
-- =============================================================================

-- Hold SUPER + CTRL and use the arrow keys to resize the focused window.
-- Increase/decrease width and height in 50-pixel steps.
hl.bind(mainMod .. " + CTRL + RIGHT", hl.dsp.exec_cmd(
    "hyprctl dispatch resizeactive 50 0"
))
hl.bind(mainMod .. " + CTRL + LEFT", hl.dsp.exec_cmd(
    "hyprctl dispatch resizeactive -50 0"
))
hl.bind(mainMod .. " + CTRL + DOWN", hl.dsp.exec_cmd(
    "hyprctl dispatch resizeactive 0 50"
))
hl.bind(mainMod .. " + CTRL + UP", hl.dsp.exec_cmd(
    "hyprctl dispatch resizeactive 0 -50"
))


-- =============================================================================
-- 12. KEYBINDINGS — WORKSPACES
-- =============================================================================

for i = 1, 10 do
    local key = tostring(i % 10)
    local workspace = tostring(i)

    -- Switch to workspace 1–10 (SUPER + 1 ... SUPER + 0)
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({
        workspace = workspace,
    }))

    -- Move the focused window to workspace 1–10
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({
        workspace = workspace,
    }))
end

-- Previous/next workspace
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({
    workspace = "e+1",
}))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({
    workspace = "e-1",
}))

-- Scratchpad (special workspace)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({
    workspace = "special:magic",
}))


-- =============================================================================
-- 12. KEYBINDINGS — MOUSE WINDOW CONTROL
-- =============================================================================

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), {
    mouse = true,
})

hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), {
    mouse = true,
})


-- =============================================================================
-- 13. KEYBINDINGS — SCREENSHOTS
-- =============================================================================

-- Full-screen screenshot, saved in ~/Pictures/Screenshots.
hl.bind("Print", hl.dsp.exec_cmd(
    'mkdir -p "$HOME/Pictures/Screenshots" && ' ..
    'grim "$HOME/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png"'
))

-- Select an area, copy it to the clipboard.
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(
    'grim -g "$(slurp)" - | wl-copy'
))


-- =============================================================================
-- 14. KEYBINDINGS — AUDIO
-- =============================================================================

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(
    "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
), {
    locked = true,
    repeating = true,
})

hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(
    "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
), {
    locked = true,
    repeating = true,
})

hl.bind("XF86AudioMute", hl.dsp.exec_cmd(
    "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
), {
    locked = true,
})

hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(
    "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
), {
    locked = true,
})


-- =============================================================================
-- 15. KEYBINDINGS — MEDIA
-- =============================================================================

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), {
    locked = true,
})
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), {
    locked = true,
})
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), {
    locked = true,
})
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), {
    locked = true,
})


-- =============================================================================
-- 16. KEYBINDINGS — BRIGHTNESS
-- =============================================================================

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(
    "brightnessctl -e4 -n2 set 5%+"
), {
    locked = true,
    repeating = true,
})

hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(
    "brightnessctl -e4 -n2 set 5%-"
), {
    locked = true,
    repeating = true,
})


-- =============================================================================
-- 17. KEYBINDINGS — SYSTEM
-- =============================================================================

-- Reload configuration
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))

-- Exit Hyprland
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exit())

-- Turn displays off/on
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.dpms({
    action = "toggle",
}))


-- =============================================================================
-- 18. WINDOW RULES
-- =============================================================================

-- Common utility dialogs should open floating and centered.

-- Raix launcher

hl.window_rule({
    name = "app-launcher",
    match = {
        class = "dev.zed.Zed",
    },
    border_size = 0,
    no_shadow = true,
})

hl.window_rule({
    name = "floating-dialogs",
    match = {
        class = "^(pavucontrol|nm-connection-editor|org.gnome.Settings|org.gnome.FileRoller)$",
    },
    float = true,
    center = true,
})

-- Picture-in-picture and media utility windows.
hl.window_rule({
    name = "picture-in-picture",
    match = {
        title = "^(Picture-in-Picture|Picture in picture)$",
    },
    float = true,
    pin = true,
})

-- Prevent applications from forcing maximized tiled windows.
hl.window_rule({
    name = "suppress-maximize-events",
    match = {
        class = ".*",
    },
    suppress_event = "maximize",
})


-- =============================================================================
-- END
-- =============================================================================