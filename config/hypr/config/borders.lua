-- Muted inactive borders: a blend of Noctalia's accent and background colors.
-- Loaded after the Noctalia theme in hyprland.lua, so it wins and follows the wallpaper.
local STRENGTH = 0.45 -- 0 = background color, 1 = same as the active border

local ok, theme = pcall(require, "noctalia")
if not ok or type(theme) ~= "table" or not theme.colors then return end

local function parts(color)
    local r, g, b = color:match("(%x%x)(%x%x)(%x%x)")
    return tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)
end

local r1, g1, b1 = parts(theme.colors.primary)
local r2, g2, b2 = parts(theme.colors.surface)
local function mix(a, b) return math.floor(a * STRENGTH + b * (1 - STRENGTH) + 0.5) end
local muted = string.format("rgb(%02x%02x%02x)", mix(r1, r2), mix(g1, g2), mix(b1, b2))

hl.config({
    general = { col = { inactive_border = muted } },
    group = { col = { border_inactive = muted } },
})
