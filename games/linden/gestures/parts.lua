local UI = require("games.linden.ui.panel")
local rect, circle, line = overlay.rect, overlay.circle, overlay.line
local label = UI.label

-- The look both pages of the palette share.
local Parts = {
    ink = 0x11232a, tile = 0x203940, border = 0x355158, current = 0x2a4d4e, button = 0x25494a,
    paper = 0xfff9ee, soft = 0xb2c5c6, mint = 0x8ce3c2, gold = 0xffcf8f, deep = 0x367264,
}

local function keycap(l, r, hot)
    rect(r.x, r.y, r.w, r.h, l.radius - 1, hot and Parts.border or Parts.tile)
end

-- Dim the scene and draw the panel with its title and the way out.
function Parts.frame(fonts, l, title, exit)
    local p, close = l.panel, l.close
    local radius = l.radius * 1.6
    rect(0, 0, l.w, l.h, 0, 0x3907131b)
    rect(p.x - 4, p.y + 3, p.w + 8, p.h + 5, radius + 4, 0x24051018)
    rect(p.x - 1, p.y - 1, p.w + 2, p.h + 2, radius + 1, 0x54628584)
    rect(p.x, p.y, p.w, p.h, radius, 0xf811232a)
    label(fonts.serif, title, l.back and l.back.x + l.back.w + 3 * l.gap or p.x + l.pad, l.title, l.titleSize, Parts.paper, p.w / 2)
    local hot = UI.hit(close, input.position())
    keycap(l, close, hot)
    label(fonts.bold, exit, close.cx - 9, close.cy, l.hint, hot and Parts.paper or Parts.soft, 32, "center")
    local x, y = close.x + close.w - 14, close.cy
    line(x - 4, y - 4, x + 4, y + 4, 1.8, Parts.paper)
    line(x - 4, y + 4, x + 4, y - 4, 1.8, Parts.paper)
end

-- An arrow back to the page before.
function Parts.back(l, r)
    keycap(l, r, UI.hit(r, input.position()))
    line(r.cx + 3, r.cy - 6, r.cx - 4, r.cy, 2, Parts.paper)
    line(r.cx - 4, r.cy, r.cx + 3, r.cy + 6, 2, Parts.paper)
end

-- Mark what is in effect right now.
function Parts.check(x, y, color, bg)
    circle(x, y, 7.5, color)
    line(x - 4, y, x - 1, y + 3, 1.8, bg)
    line(x - 1.7, y + 3, x + 4, y - 3, 1.8, bg)
end

function Parts.hint(fonts, l, x, room, keyName, text)
    local y, size = l.footer, l.hint
    local cap = fonts.bold:width(keyName, size - 1, 0) + 12
    local width = math.min(fonts.body:width(text, size, 0), room - cap - 6)
    x = x - (cap + width + 6) / 2
    rect(x, y - size * 0.72, cap, size * 1.44, 4, Parts.border)
    label(fonts.bold, keyName, x + cap / 2, y, size - 1, Parts.paper, cap, "center")
    label(fonts.body, text, x + cap + 6, y, size, Parts.soft, width)
end

return Parts
