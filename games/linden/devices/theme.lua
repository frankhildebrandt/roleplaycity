-- Colours of the light and the dark appearance: ink blue and brass from Klint. Apps take every surface colour from here.
local Theme = {}

Theme.light = {
    paper = 0xf7f5f1, ink = 0x1f2433, soft = 0x5a6072, accent = 0x8a4e12, warn = 0xa03d2b, stroke = 0xdedad3,
    hover = 0xeceae6, panel = 0xe7e8ef, field = 0xe9e9ec, round = 0xe5e5ea, quiet = 0xd3d7e4, primary = 0x2f3d66,
    danger = 0xb0433a, bubble = 0xe5e6ec, mine = 0x2f3d66, faint = 0xd6ddf1,
}

Theme.dark = {
    dark = true,
    paper = 0x14161f, ink = 0xf1eee8, soft = 0xa9acba, accent = 0xf0b95f, warn = 0xf0937a, stroke = 0x2d3142,
    hover = 0x20232f, panel = 0x222635, field = 0x242837, round = 0x282d3e, quiet = 0x353b51, primary = 0x4a5b8f,
    danger = 0xb84a40, bubble = 0x262b3a, mine = 0x44547f, faint = 0xd6ddf1,
}

-- The dark surfaces outside of the apps: lock screen, calls and previews.
Theme.night = {paper = 0x181b30, pill = 0xc40e1224, hot = 0xd82c3252, round = 0x363c5c, glow = 0x705a5296, note = 0xf4cd8c,
               soft = 0xd3d5e4, ring = 0x2ef0b95f, banner = 0xfb1c2038}

return Theme
