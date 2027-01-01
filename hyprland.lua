-- Lua port of hyprland/hyprland.conf from https://github.com/x34-dzt/dotfiles
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaync")
    hl.exec_cmd("swaybg -m fill -i /home/user/Downloads/kita.png")
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 24")
end)

hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")

hl.config({
    input = { kb_layout = "us", follow_mouse = 1, sensitivity = 0.6, touchpad = { natural_scroll = true } },
    general = {
        gaps_in = 4, gaps_out = 5, border_size = 2, layout = "dwindle",
        col = {
            active_border = { colors = { "rgba(d7dbb1ee)", "rgba(7cb454ee)" }, angle = 45 },
            inactive_border = "rgba(4d5d69aa)",
        },
    },
    decoration = {
        rounding = 10, active_opacity = 1, inactive_opacity = 0.85, fullscreen_opacity = 1,
        blur = { enabled = true, size = 3, passes = 6, new_optimizations = true, ignore_opacity = true },
    },
    animations = { enabled = true },
    misc = { disable_hyprland_logo = false },
    dwindle = { preserve_split = true },
    master = { new_status = "master" },
})

local curves = {
    md3_decel = { 0.05, 0.7, 0.1, 1 }, md3_accel = { 0.3, 0, 0.8, 0.15 },
    menu_decel = { 0.1, 1, 0, 1 }, menu_accel = { 0.38, 0.04, 1, 0.07 },
    softAcDecel = { 0.26, 0.26, 0.15, 1 }, gentle_spring = { 0.3, 1.1, 0.4, 1 },
}
for name, c in pairs(curves) do
    hl.curve(name, { type = "bezier", points = { { c[1], c[2] }, { c[3], c[4] } } })
end

local function anim(leaf, speed, curve, style)
    hl.animation({ leaf = leaf, enabled = true, speed = speed, bezier = curve, style = style })
end
anim("windows", 3.6, "gentle_spring", "popin 60%")
anim("windowsIn", 3.6, "gentle_spring", "popin 60%")
anim("windowsOut", 3.6, "md3_accel", "popin 60%")
anim("border", 10, "default")
anim("fade", 3.6, "md3_decel")
anim("layers", 2.6, "md3_decel", "slide")
anim("layersIn", 3.6, "menu_decel", "slide")
anim("layersOut", 2.2, "menu_accel")
anim("fadeLayersIn", 2.6, "gentle_spring")
anim("fadeLayersOut", 1.1, "menu_accel")
anim("workspaces", 7.6, "menu_decel", "slidefade 15%")
anim("specialWorkspace", 3.6, "gentle_spring", "slidevert")

for _, class in ipairs({ "pavucontrol", "org.pulseaudio.pavucontrol", "blueman-manager", "nm-connection-editor" }) do
    hl.window_rule({ name = "float-" .. class, match = { class = "^(" .. class .. ")$" }, float = true })
end

local mod = "SUPER"
local function run(keys, cmd) hl.bind(keys, hl.dsp.exec_cmd(cmd)) end

run("Print", "hyprshot -m region -o ~/Pictures/Screenshots")
run("SHIFT + Print", "hyprshot -m window -o ~/Pictures/Screenshots")
run("ALT + space", "rofi -show drun -show-icons")
run(mod .. " + Return", "alacritty")
run(mod .. " + E", "thunar") -- added
run(mod .. " + SHIFT + L", "hyprlock")

hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + M", hl.dsp.exit())
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + C", hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + F", hl.dsp.window.fullscreen())

for key, dir in pairs({ Left = "left", Right = "right", Up = "up", Down = "down" }) do
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end
for key, r in pairs({ minus = "-0.1", equal = "+0.1", semicolon = "-0.1", apostrophe = "+0.1" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.layout("splitratio " .. r), { repeating = true })
end
-- h and l are as the author wrote them
for key, dir in pairs({ l = "left", h = "right", k = "up", j = "down" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = dir }))
end

hl.bind("ALT + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    for key, d in pairs({ l = { 10, 0 }, h = { -10, 0 }, k = { 0, -10 }, j = { 0, 10 } }) do
        hl.bind(key, hl.dsp.window.resize({ x = d[1], y = d[2], relative = true }), { repeating = true })
    end
    hl.bind("escape", hl.dsp.submap("reset"))
end)

for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

run("XF86MonBrightnessUp", "brightnessctl set +3%")
run("XF86MonBrightnessDown", "brightnessctl set 3%-")
run("XF86AudioRaiseVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%+")
run("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-")
