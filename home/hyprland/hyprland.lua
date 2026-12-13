-- Home Manager is shared between both machines, so detect the host at runtime.
local hostname_file = io.open("/proc/sys/kernel/hostname", "r")
local hostname = hostname_file and hostname_file:read("*l") or ""
if hostname_file then
    hostname_file:close()
end

-- Monitors
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1.175 })
hl.monitor({ output = "HDMI-A-1", mode = "2560x1080@60", position = "0x0", scale = 1 })
hl.monitor({ output = "DP-2", mode = "3440x1440@144", position = "2560x-200", scale = 1 })
hl.monitor({ output = "DP-1", mode = "1280x1024@60", position = "6000x50", scale = 1 })
hl.monitor({ output = "Unknown-1", disabled = true })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.on("hyprland.start", function()
    hl.exec_cmd("ashell & swaync & nm-applet & blueman-applet")
    hl.exec_cmd("lxqt-policykit-agent")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("foot btop", { workspace = "special silent" })
    if hostname == "marc-desktop" then
        hl.exec_cmd("solaar --window hide")
    end
end)

hl.config({
    debug = {
        disable_logs = false,
    },
    misc = {
        on_focus_under_fullscreen = 2,
    },
    input = {
        kb_layout = "us",
        kb_variant = hostname == "marc-fw13" and "altgr-intl" or "",
        touchpad = {
            natural_scroll = true,
            disable_while_typing = false,
        },
        sensitivity = 0,
        numlock_by_default = true,
        accel_profile = hostname == "marc-fw13" and "adaptive" or "flat",
    },
    xwayland = {
        force_zero_scaling = true,
    },
    general = {
        gaps_in = 2,
        gaps_out = 10,
        border_size = 2,
        col = {
            active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        layout = "dwindle",
        allow_tearing = false,
    },
    decoration = {
        rounding = 5,
    },
    animations = {
        enabled = true,
    },
    dwindle = {
        smart_split = true,
    },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1, bezier = "default" })

local mainMod = "SUPER"

hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("foot"))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("nautilus"))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd([[selection=$(cliphist list | rofi -dmenu -p Clipboard); [ -n "$selection" ] && printf '%s\n' "$selection" | cliphist decode | wl-copy]]))
hl.bind(mainMod .. " + ALT + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind("ALT + Space", hl.dsp.exec_cmd("anyrun"))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("swaync-client -t"))

hl.bind(mainMod .. " + SHIFT + F", hl.dsp.exec_cmd("firefox"))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("firefox --private-window"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("firefox -P Second_user"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("code"))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("vesktop"))

-- Screenshots
hl.bind("Print", hl.dsp.exec_cmd("frozen-screenshot copy"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("frozen-screenshot edit"))
hl.bind("ALT + Print", hl.dsp.exec_cmd("grim - | swappy -f -"))

-- Focus and move windows with arrow keys
for _, direction in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mainMod .. " + " .. direction, hl.dsp.focus({ direction = direction }))
    hl.bind(mainMod .. " + ALT + " .. direction, hl.dsp.window.move({ direction = direction }))
end

hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind("ALT + Tab", hl.dsp.window.cycle_next())
hl.bind(mainMod .. " + Tab", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "e-1" }))

-- Switch workspaces or move the active window to one; 0 selects workspace 10.
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))

    hl.bind(mainMod .. " + ALT + " .. key, hl.dsp.focus({ workspace = i + 10 }))
    hl.bind(mainMod .. " + ALT + SHIFT + " .. key, hl.dsp.window.move({ workspace = i + 10 }))
end

hl.bind(mainMod .. " + SHIFT + Z", hl.dsp.window.move({ workspace = "special" }))
hl.bind(mainMod .. " + Z", hl.dsp.workspace.toggle_special())

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Lid switch and media keys remain active when the session is locked.
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("hyprlock"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })

-- Brightness and volume
hl.bind("code:233", hl.dsp.exec_cmd("brightnessctl set 5%+"), { repeating = true })
hl.bind("code:232", hl.dsp.exec_cmd("brightnessctl set 5%-"), { repeating = true })
hl.bind("code:123", hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_SINK@ 5%+"), { repeating = true })
hl.bind("code:122", hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_SINK@ 5%-"), { repeating = true })
hl.bind("code:121", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SINK@ toggle"))

-- Resize tiles
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.resize({ x = 15, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.resize({ x = -15, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.resize({ x = 0, y = -15, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.resize({ x = 0, y = 15, relative = true }), { repeating = true })
