---@module 'oxwc'
-- oxwc version of the niri config (github:eclipxia/niri-config).
-- A ~/.config/oxwc/config.lua replaces this file.

local mod, shift, ctrl, alt = "Mod4", "Shift", "Control", "Mod1"

oxwc.set_terminal("kitty")
oxwc.set_modkey(mod)
oxwc.set_tags({ "1", "2", "3", "4", "5", "6", "7", "8", "9" })
oxwc.set_tag_back_and_forth(true)
oxwc.set_layout("scrolling")
oxwc.set_floating_position("center")
oxwc.set_warp_cursor(true)
oxwc.set_focus_follows_mouse(true)

-- Input
oxwc.set_repeat_rate(50, 300)
oxwc.input.keyboard({ layout = "us", options = "altwin:swap_lalt_lwin,ctrl:nocaps,compose:ralt" })
-- oxwc applies this profile to the mouse too.
oxwc.input.touchpad({ tap = false, accel_profile = "flat" })

-- Monitors
oxwc.output.set("HDMI-A-2", { mode = "2560x1440@143.991", position = { x = 1920, y = 0 }, scale = 1 })
oxwc.output.set("HDMI-A-3", { mode = "1920x1080@143.80", position = { x = 0, y = 0 }, scale = 1 })

-- Appearance. niri's focus ring is a gradient; oxwc borders are one color.
oxwc.gaps.set(8, 8)
oxwc.border.set_width(4)
oxwc.border.set_focused_color("#bfbfbf")
oxwc.border.set_unfocused_color("#404040")

oxwc.autostart({
    "nm-applet --indicator",
    "wl-paste --watch cliphist -max-items 20 store",
})

-- Keep password managers and mail out of screen captures.
for _, app_id in ipairs({
    "org.keepassxc.KeePassXC",
    "org.gnome.World.Secrets",
    "Bitwarden",
    "bitwarden",
    "proton-pass",
    "me.proton.Pass",
    "proton-mail",
    "me.proton.Mail",
    "chrome-hpfldicfbfomlpcikngkocigghgafkph-Default",
    "chrome-jnpecgipniidlgicjocehkhajgdnjekh-Default",
    "chrome-hkhckfoofhljcngmlnlojcbplgkcpcab-Default",
    "io.ente.auth",
}) do
    oxwc.rule.add({ app_id = app_id, block_screen_capture = true })
end

local function bind(mods, key, action, description)
    oxwc.key.bind(mods, key, action, description)
end

-- Apps
bind({ mod }, "Return", oxwc.spawn_terminal(), "Terminal")
bind({ mod }, "space", oxwc.spawn("rofi -show drun"), "Launcher")
bind({ mod }, "B", oxwc.spawn("chromium-browser"), "Browser")
bind({ mod }, "O", oxwc.spawn("env QT_QPA_PLATFORMTHEME=kde dolphin"), "Files")
bind({ mod }, "V", oxwc.spawn("qs-bar ipc call clipboard toggle"), "Clipboard history")
bind({ mod, alt }, "L", oxwc.spawn("swaylock"), "Lock")
bind({ mod, alt }, "P", oxwc.spawn("bitwarden"), "Bitwarden")

-- Windows
-- oxwc.show_keybinds() only tells oxwc-bar to draw the list, and this session
-- runs the Quickshell bar, so list them in rofi.
local keybinds = oxwc.spawn([[oxwc-msg keybinds | awk -F'\t' '$1 == "bind" { printf "%-28s %s\n", $2, ($5 != "" ? $5 : $3 " " $4) }' | rofi -dmenu -i -p Keybinds]])
bind({ mod }, "Slash", keybinds, "Show keybinds")
bind({ mod, shift }, "Slash", keybinds)
bind({ mod }, "W", oxwc.client.kill(), "Close window")
bind({ mod }, "R", oxwc.layout.maximize(), "Maximize column")
bind({ mod, ctrl }, "R", oxwc.layout.cycle_width(1), "Next preset width")
bind({ mod }, "T", oxwc.layout.cycle(), "Switch tiling / scrolling")
bind({ mod }, "F", oxwc.client.toggle_fullscreen(), "Fullscreen")
bind({ mod, alt }, "F", oxwc.client.toggle_floating(), "Toggle floating")
bind({ mod }, "Minus", oxwc.set_master_factor(-10), "Narrower column")
bind({ mod }, "Equal", oxwc.set_master_factor(10), "Wider column")

-- Focus and move columns
for _, key in ipairs({ "Left", "H" }) do
    bind({ mod }, key, oxwc.client.focus_stack(-1), "Focus left")
    bind({ mod, shift }, key, oxwc.client.move_stack(-1), "Move left")
    bind({ mod, ctrl }, key, oxwc.monitor.focus(-1), "Focus other monitor")
    bind({ mod, ctrl, shift }, key, oxwc.monitor.tag(-1), "Send to other monitor")
end
for _, key in ipairs({ "Right", "L" }) do
    bind({ mod }, key, oxwc.client.focus_stack(1), "Focus right")
    bind({ mod, shift }, key, oxwc.client.move_stack(1), "Move right")
    bind({ mod, ctrl }, key, oxwc.monitor.focus(1), "Focus other monitor")
    bind({ mod, ctrl, shift }, key, oxwc.monitor.tag(1), "Send to other monitor")
end

-- Workspaces (tags)
for _, key in ipairs({ "Down", "J", "D", "Page_Down" }) do
    bind({ mod }, key, oxwc.tag.view_next(), "Next workspace")
end
for _, key in ipairs({ "Up", "K", "U", "Page_Up" }) do
    bind({ mod }, key, oxwc.tag.view_prev(), "Previous workspace")
end
for i = 1, 9 do
    bind({ mod }, tostring(i), oxwc.tag.view(i - 1))
    bind({ mod, shift }, tostring(i), oxwc.tag.move_to(i - 1))
end

-- Screenshots: saved and copied. oxwc cannot capture a single window.
local shot = 'mkdir -p ~/Pictures/Screenshots && f=~/Pictures/Screenshots/Screenshot_from_$(date +%Y-%m-%d_%H-%M-%S).png && '
local area = oxwc.spawn(shot .. 'grim -g "$(slurp)" "$f" && wl-copy < "$f"')
local screen = oxwc.spawn(shot .. 'grim "$f" && wl-copy < "$f"')
bind({}, "Print", area, "Screenshot area")
bind({ mod, alt, shift }, "S", area)
bind({ shift }, "Print", screen, "Screenshot all screens")
bind({ mod, alt }, "S", screen)

-- Audio and brightness
local function spawn_on(mods, key, command)
    bind(mods, key, oxwc.spawn(command))
end
spawn_on({}, "XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+")
spawn_on({}, "XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
spawn_on({}, "XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
spawn_on({ shift }, "XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SOURCE@ 5%+")
spawn_on({ shift }, "XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 5%-")
spawn_on({ shift }, "XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
spawn_on({}, "XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
spawn_on({}, "XF86MonBrightnessUp", "brightnessctl set 5%+")
spawn_on({}, "XF86MonBrightnessDown", "brightnessctl set 5%-")

-- Session
bind({ mod, alt, ctrl }, "V", oxwc.spawn("cliphist wipe"), "Wipe clipboard history")
bind({ mod, alt, ctrl }, "P", oxwc.output.power(false), "Monitors off")
bind({ mod, alt, ctrl }, "Q", oxwc.quit(), "Quit oxwc")
