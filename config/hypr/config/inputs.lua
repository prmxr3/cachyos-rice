-- Input configuration

hl.config({
    input = {
        -- sensitivity = -0.25,
        accel_profile = "flat",
        -- Alt+Shift toggle lives in binds.lua: kb_options = "grp:alt_shift_toggle" would break SUPER + SHIFT + ALT binds
        kb_layout = "us,ru",
        touchpad = {
            natural_scroll = true,
            scroll_factor = 0.5,
        },
    },
    -- Uncomment the section below to enable software cursors; this can help with cursor display or behavior issues
    -- cursor = {
    --     no_hardware_cursors = 1,
    -- },
})

-- Touchpad only, so external mice keep the default speed
hl.device({
    name        = "asce1200:00-04f3:32e2-touchpad",
    sensitivity = 0.3, -- flat profile: pointer speed = 1 + sensitivity, so 1.3x
    accel_profile = "flat", -- no acceleration, even if the global profile changes
})

hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "down",       action = "close" })
hl.gesture({ fingers = 3, direction = "up",         action = "fullscreen" })
hl.gesture({ fingers = 3, direction = "left",       action = "float" })
