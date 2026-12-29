local Catalog = require("games.linden.gestures.catalog")
local Icons = require("games.linden.gestures.icons")
local Figures = require("games.linden.gestures.figures")
local UI = require("games.linden.ui.panel")
local rect, circle, line = overlay.rect, overlay.circle, overlay.line
local ink, tile, border = 0x11232a, 0x203940, 0x355158
local paper, soft, mint, gold = 0xfff9ee, 0xb2c5c6, 0x8ce3c2, 0xffcf8f
local label = UI.label

local function frame(fonts, l)
    local p, close = l.panel, l.close
    local left, radius = p.x + l.pad, l.radius * 1.6
    rect(0, 0, l.w, l.h, 0, 0x3907131b)
    rect(p.x - 4, p.y + 3, p.w + 8, p.h + 5, radius + 4, 0x24051018)
    rect(p.x - 1, p.y - 1, p.w + 2, p.h + 2, radius + 1, 0x54628584)
    rect(p.x, p.y, p.w, p.h, radius, 0xf811232a)
    label(fonts.serif, "Gesten", left, l.title, l.titleSize, paper, p.w / 2)
    label(fonts.serif, "Gehen und Warten", left, l.subtitle, l.titleSize - 3, paper, p.w / 2)
    local hot = UI.hit(close, input.position())
    rect(close.x, close.y, close.w, close.h, l.radius - 1, hot and border or tile)
    label(fonts.bold, "Esc", close.cx - 9, close.cy, l.hint, hot and paper or soft, 32, "center")
    local x, y = close.x + close.w - 14, close.cy
    line(x - 4, y - 4, x + 4, y + 4, 1.8, paper)
    line(x - 4, y + 4, x + 4, y - 4, 1.8, paper)
end

local function gesture(font, l, r, id, focused)
    local bg, color = focused and mint or tile, focused and ink or paper
    rect(r.x, r.y, r.w, r.h, l.radius, bg)
    overlay.push(r.cx, r.cy - l.text * 0.62, l.icon / 32)
    Icons[id](focused and ink or mint, focused and 0x367264 or gold, bg)
    overlay.pop()
    label(font, Catalog.emote[id], r.cx, r.cy + l.icon * 0.49, l.text, color, r.w - 8, "center")
end

local function gait(font, l, r, id, focused, current)
    local bg = focused and mint or current and 0x2a4d4e or tile
    local color = focused and ink or current and mint or paper
    rect(r.x, r.y, r.w, r.h, l.radius, bg)
    local x = r.x + l.gap + l.figure * 0.58
    overlay.push(x, r.cy, l.figure / 32)
    Figures[id](focused and ink or mint, focused and 0x458876 or 0x56898a)
    overlay.pop()
    x = x + l.figure * 0.65
    label(font, Catalog.walk[id], x, r.cy, l.text, color, r.x + r.w - x - l.gap - 17)
    if current then
        x = r.x + r.w - l.gap - 9
        circle(x, r.cy, 7.5, focused and ink or mint)
        line(x - 4, r.cy, x - 1, r.cy + 3, 1.8, bg)
        line(x - 1.7, r.cy + 3, x + 4, r.cy - 3, 1.8, bg)
    end
end

local function hint(fonts, l, item, keyName, text)
    local y, size = l.footer, l.hint
    local cap = fonts.bold:width(keyName, size - 1, 0) + 12
    local width = math.min(fonts.body:width(text, size, 0), item.w - cap - 6)
    local x = item.cx - (cap + width + 6) / 2
    rect(x, y - size * 0.72, cap, size * 1.44, 4, border)
    label(fonts.bold, keyName, x + cap / 2, y, size - 1, paper, cap, "center")
    label(fonts.body, text, x + cap + 6, y, size, soft, width)
end

return function(menu, l)
    local fonts = menu.fonts
    frame(fonts, l)
    if menu.session then UI.button(fonts.bold, l.pair, "Z   Zu zweit", false, l.h < 610) end
    for i, area in ipairs(l.items) do
        if i <= #Catalog.emote then
            gesture(fonts.bold, l, area, i, menu.index == i)
        else
            local id = i - #Catalog.emote
            gait(fonts.bold, l, area, id, menu.index == i, menu.walk == id)
        end
    end
    local walk = menu.index > #Catalog.emote
    hint(fonts, l, l.items[1], "Tab", walk and "Gesten" or "Gehstil")
    hint(fonts, l, l.items[2], "Pfeile", "Auswählen")
    hint(fonts, l, l.items[3], "Enter", walk and "Übernehmen" or "Ausführen")
end
