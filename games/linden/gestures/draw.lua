local Catalog = require("games.linden.gestures.catalog")
local Dance = require("games.linden.gestures.dance")
local Icons = require("games.linden.gestures.icons")
local Figures = require("games.linden.gestures.figures")
local UI = require("games.linden.ui.panel")
local Gamepad = require("games.linden.gamepad")
local rect, circle, line = overlay.rect, overlay.circle, overlay.line
local ink, tile, border = 0x11232a, 0x203940, 0x355158
local paper, soft, mint, gold = 0xfff9ee, 0xb2c5c6, 0x8ce3c2, 0xffcf8f
local label = UI.label
local following = {emote = "Gehstil", walk = "Sitzen", seat = "Gesten"}

local function frame(fonts, l, pad)
    local p, close = l.panel, l.close
    local left, radius = p.x + l.pad, l.radius * 1.6
    rect(0, 0, l.w, l.h, 0, 0x3907131b)
    rect(p.x - 4, p.y + 3, p.w + 8, p.h + 5, radius + 4, 0x24051018)
    rect(p.x - 1, p.y - 1, p.w + 2, p.h + 2, radius + 1, 0x54628584)
    rect(p.x, p.y, p.w, p.h, radius, 0xf811232a)
    label(fonts.serif, "Gesten", left, l.title, l.titleSize, paper, p.w / 2)
    label(fonts.serif, "Gehen und Warten", left, l.headings.walk, l.titleSize - 3, paper, p.w / 2)
    label(fonts.serif, "Sitzen", left, l.headings.seat, l.titleSize - 3, paper, p.w / 2)
    local hot = UI.hit(close, input.position())
    rect(close.x, close.y, close.w, close.h, l.radius - 1, hot and border or tile)
    label(fonts.bold, pad and "B" or "Esc", close.cx - 9, close.cy, l.hint, hot and paper or soft, 32, "center")
    local x, y = close.x + close.w - 14, close.cy
    line(x - 4, y - 4, x + 4, y + 4, 1.8, paper)
    line(x - 4, y + 4, x + 4, y - 4, 1.8, paper)
end

local function gesture(font, l, r, id, focused)
    local bg, color = focused and mint or tile, focused and ink or paper
    rect(r.x, r.y, r.w, r.h, l.radius, bg)
    overlay.push(r.cx, r.cy - l.text * 0.53, l.icon / 32)
    Icons[id](focused and ink or mint, focused and 0x367264 or gold, bg)
    overlay.pop()
    label(font, Catalog.emote[id], r.cx, r.cy + l.icon * 0.49, l.text, color, r.w - 8, "center")
end

-- Keep the stop action in the same place as the start action.
local function dance(menu, l, r, focused)
    local bg, color = focused and mint or 0x25494a, focused and ink or paper
    rect(r.x, r.y, r.w, r.h, l.radius, bg)
    local x = r.x + l.pad + l.icon / 2
    overlay.push(x, r.cy, l.icon / 32)
    Icons[Dance.id](focused and ink or mint, focused and 0x367264 or gold)
    overlay.pop()
    local title = menu.dancing and "Tanz beenden" or Catalog.emote[Dance.id]
    local note = menu.dancing and "Losgehen beendet den Tanz" or "Im Stand mit freien Händen"
    label(menu.fonts.bold, title, x + l.icon, r.cy, l.text, color, r.w * 0.33)
    label(menu.fonts.body, note, r.x + r.w - l.pad, r.cy, l.hint, focused and ink or soft, r.w * 0.53, "right")
end

-- Show a lasting choice and mark the current one.
local function style(font, l, r, kind, id, focused, current)
    local bg = focused and mint or current and 0x2a4d4e or tile
    local color = focused and ink or current and mint or paper
    rect(r.x, r.y, r.w, r.h, l.radius, bg)
    local x = r.x + l.gap + l.figure * 0.48
    overlay.push(x, r.cy, l.figure / 32)
    Figures[kind][id](focused and ink or mint, focused and 0x458876 or 0x56898a)
    overlay.pop()
    x = x + l.figure * 0.60
    label(font, Catalog[kind][id], x, r.cy, l.text, color, r.x + r.w - x - l.gap - (current and 17 or 0))
    if current then
        x = r.x + r.w - 13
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
    local fonts, pad = menu.fonts, Gamepad.used()
    frame(fonts, l, pad)
    for i, area in ipairs(l.items) do
        local kind, id = Catalog.find(i)
        if i == Dance.id then
            dance(menu, l, area, menu.index == i)
        elseif kind == "emote" then
            gesture(fonts.bold, l, area, id, menu.index == i)
        else
            style(fonts.bold, l, area, kind, id, menu.index == i, menu[kind] == id)
        end
    end
    local kind = Catalog.find(menu.index)
    hint(fonts, l, l.items[1], pad and "Y" or "Tab", following[kind])
    hint(fonts, l, l.items[2], pad and "Kreuz" or "Pfeile", "Auswählen")
    hint(fonts, l, l.items[3], pad and "A" or "Enter", kind == "emote" and "Ausführen" or "Übernehmen")
end
