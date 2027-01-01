-- Auto-converted from hyprlang config: ~/.config/hypr/hyprland.conf
-- (which sourced ~/.config/hypr/colors.conf and ~/.config/hypr/monitors.conf)
--
-- The original .conf files are left untouched. Note that Hyprland prefers this
-- file: if hyprland.lua exists, hyprland.conf is ignored entirely at startup.
--
-- hi im silly mode

local colors = require("colors")
cm_auto_hdr = true
-- Cursor stuff
hl.env("HYPRCURSOR_THEME", "Theme_NotwaitaBlack")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("WLR_NO_HARDWARE_CURSORS", "1")

------------------
---- MONITORS ----
------------------

-- nwg-displays handles this (it already writes monitors.lua)
require("monitors")

---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "ghostty"
local fileManager = "dolphin"
local menu        = 'rofi -show combi -combi-modi "drun,run" -theme rounded-wallust.rasi'

-------------------
---- AUTOSTART ----
-------------------

-- hyprlang's `exec-once` has no direct keyword; the Lua idiom is to run the
-- commands from the hyprland.start event. Strings are still shell-interpreted,
-- so `&` and `&&` behave as before.
hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    -- hl.exec_cmd("awww-daemon & waypaper --restore")
    hl.exec_cmd("hypridle")
    -- hl.exec_cmd("swaync")
    -- hl.exec_cmd("waybar")
    hl.exec_cmd("hyprpm reload -n")
    hl.exec_cmd("grimblast")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_SESSION_TYPE XDG_CURRENT_DESKTOP QT_QPA_PLATFORMTHEME")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=Hyprland QT_QPA_PLATFORMTHEME=kde")
    hl.exec_cmd("/usr/lib/xdg-desktop-portal-hyprland")
    hl.exec_cmd("sleep 1 && /usr/lib/xdg-desktop-portal")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("QT_QPA_PLATFORMTHEME=kde caelestia shell start -d")
    hl.exec_cmd("$HOME/.local/bin/easyeffects --hide-window")
    hl.exec_cmd("ICON_THEME=hicolor kando") -- Papirus-Dark is set but not installed, and Kando has no hicolor fallback
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("CAELESTIA_RECORDINGS_DIR", "/mnt/det/rip my old shit ig")

hl.env("PATH", "/usr/local/sbin:/usr/local/bin:/usr/bin:/usr/sbin")

hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("NVD_BACKEND", "direct")
hl.env("__GL_GSYNC_ALLOWED", "0")
hl.env("AQ_FORCE_LINEAR_BLIT", "0")
hl.env("AQ_MGPU_NO_EXPLICIT", "1")
hl.env("AQ_DRM_DEVICES", "/dev/dri/card-nvidia")
--hl.env("AQ_DRM_DEVICES", "/dev/dri/card1")
--hl.env("__GL_GSYNC_ALLOWED", "0")
--hl.env("AQ_FORCE_LINEAR_BLIT", "0")
--hl.env("AQ_MGPU_NO_EXPLICIT", "1")
-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in  = 3,
        gaps_out = 6,

        border_size = 2,

        col = {
            active_border   = colors.primary,
            inactive_border = colors.surface,
        },

        resize_on_border = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 0,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 0.8,
        dim_inactive     = true,
        dim_strength     = 0.4,

        shadow = {
            enabled      = true,
            range          = 15,
            render_power   = 3,
            color          = (colors.primary:gsub("^rgb%((%x+)%)$", "rgba(%177)")), -- primary at ~47% alpha, same strength as the old fixed glow
            color_inactive = "rgb(000000)",
        },

        blur = {
            enabled  = true,
            size     = 10,
            passes   = 1,
            noise      = 0.0117,
            contrast   = 0.8916,
            brightness = 0.8172,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
    force_default_wallpaper = 0,
    disable_hyprland_logo   = true,
    disable_splash_rendering = true,
    background_color        = "rgb(000000)", -- shows through the Lain gif's transparent pixels

    key_press_enables_dpms   = true,
    mouse_move_enables_dpms  = true,

    enable_swallow = true,
    swallow_regex  = "^(com.mitchellh.ghostty)$",

    new_float_force_onscreen = 1, -- 2 shifts Kando's fullscreen menu off the cursor to fit inside caelestia's border
},


    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity   = 0, -- matches X11 (50-mouse.conf: flat, AccelSpeed 0)
        accel_profile = "flat",

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}    } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}  } })
hl.curve("overshoot",      { type = "bezier", points = { {0.05, 0.9},  {0.1, 1.1} } })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint", style = "popin 80%" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "overshoot",    style = "popin 80%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 80%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 5,    bezier = "easeOutQuint", style = "slidevert" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })

---------------
---- INPUT ----
---------------

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Peek waybar while Super is held (SIGUSR2 = show, SIGUSR1 = hide, set in waybar config)
-- Raw key event instead of a release bind: release binds get skipped when another key is pressed mid-hold.
-- Keycodes are XKB (evdev + 8): 133 = Super_L, 134 = Super_R.
hl.on("input.keyboard.key", function(keycode, _, state)
    if keycode ~= 133 and keycode ~= 134 then return end
    if state == 1 then
        hl.exec_cmd("pkill -SIGUSR2 -x waybar")
    elseif state == 0 then
        -- skip hiding when pinned via the waybar pin button
        hl.exec_cmd([[grep -q '"mode": "dock"' ~/.config/waybar/config.jsonc || pkill -SIGUSR1 -x waybar]])
    end
end)

hl.bind(mainMod .. " + W",     hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q",     hl.dsp.window.close())
hl.bind(mainMod .. " + M",     hl.dsp.global("caelestia:session"))
hl.bind(mainMod .. " + E",     hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V",     hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + Space", hl.dsp.global("menu.kando.Kando:launcher"))
hl.bind(mainMod .. " + P",     hl.dsp.window.pseudo())         -- dwindle
hl.bind(mainMod .. " + J",     hl.dsp.layout("togglesplit"))   -- dwindle
hl.bind(mainMod .. " + F",     hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + L",     hl.dsp.exec_cmd("qs -c caelestia ipc call lock lock"))    -- launch lock screen
hl.bind(mainMod .. " + N",     hl.dsp.global("caelestia:sidebar"))
hl.bind(mainMod .. " + B", hl.dsp.global("caelestia:wallpapers"))
hl.bind(mainMod .. " + Slash", hl.dsp.exec_cmd("rofi -show window -theme rounded-wallust.rasi"))
hl.bind(mainMod .. " + F1", hl.dsp.exec_cmd([[sleep 2 && hyprctl dispatch 'hl.dsp.dpms({ action = "disable" })']]))
hl.bind("F8", hl.dsp.exec_cmd("pkill -USR1 -f '^gpu-screen-recorder .* -r ' && notify-send 'Saving clip...'"))

-- Move windows with mainMod + CTRL + arrow keys
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + CTRL + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + CTRL + down",  hl.dsp.window.move({ direction = "down" }))

-- max aura
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- Misc
hl.bind("CTRL + SHIFT + K", hl.dsp.exec_cmd("grimblast copysave area ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png")) -- screenshot keybind

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    -- Wine reports FL's borderless, screen-sized window as fullscreen
    name  = "fl-studio-no-fullscreen",
    match = { class = "^fl64\\.exe$" },

    suppress_event = "fullscreen",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

hl.window_rule({
    name  = "kando",
    match = { class = "menu.kando.Kando", title = "Kando Menu" },

    no_blur     = true,
    opaque      = true,
    move        = { 0, 0 },
    size        = { "100%", "100%" },
    rounding    = 0,
    border_size = 0,
    no_anim     = true,
    float       = true,
    pin         = true,
})

hl.config({ render = { direct_scanout = 1 } })
