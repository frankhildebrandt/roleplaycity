local Catalog = require("games.linden.gestures.catalog")
local Icons = require("games.linden.gestures.icons")
local Figures = require("games.linden.gestures.figures")
local Parts = require("games.linden.gestures.parts")
local UI = require("games.linden.ui.panel")
local Gamepad = require("games.linden.gamepad")
local rect, line = overlay.rect, overlay.line
local ink, tile, paper, soft, mint = Parts.ink, Parts.tile, Parts.paper, Parts.soft, Parts.mint
local label = UI.label
local headings = {walk = "Gehen und Warten", seat = "Sitzen"}
local following = {emote = "Gehstil", area = "Gehstil", walk = "Sitzen", seat = "Gesten"}
local verbs = {emote = "Ausführen", area = "Öffnen", walk = "Übernehmen", seat = "Übernehmen"}

local function gesture(font, l, r, id, focused)
    local bg, color = focused and mint or tile, focused and ink or paper
    rect(r.x, r.y, r.w, r.h, l.radius, bg)
    overlay.push(r.cx, r.cy - l.text * 0.53, l.icon / 32)
    Icons[id](focused and ink or mint, focused and Parts.deep or Parts.gold, bg)
    overlay.pop()
    label(font, Catalog.emote[id], r.cx, r.cy + l.icon * 0.49, l.text, color, r.w - 8, "center")
end

-- The button to a page of its own. A wide one also tells what it takes or what is running.
local function area(menu, l, r, id, focused)
    local page, color = Catalog.areas[id], focused and ink or paper
    rect(r.x, r.y, r.w, r.h, l.radius, focused and mint or Parts.button)
    local x = r.x + l.pad + l.icon / 2
    overlay.push(x, r.cy, l.icon / 32)
    Icons[#Catalog.emote + id](focused and ink or mint, focused and Parts.deep or Parts.gold)
    overlay.pop()
    x = x + l.icon
    local arrow = r.x + r.w - l.pad
    line(arrow - 5, r.cy - 5, arrow, r.cy, 2, color)
    line(arrow, r.cy, arrow - 5, r.cy + 5, 2, color)
    if #Catalog.areas > 1 then return label(menu.fonts.bold, page.label, x, r.cy, l.text, color, arrow - 10 - x) end
    label(menu.fonts.bold, page.label, x, r.cy, l.text, color, r.w * 0.33)
    local group, item = page.current(menu.me)
    local note = group and page.groups[group][item].label .. " läuft" or page.note
    label(menu.fonts.body, note, arrow - 14, r.cy, l.hint, focused and ink or soft, r.w * 0.5, "right")
end

-- Show a lasting choice and mark the current one.
local function style(font, l, r, kind, id, focused, current)
    local bg = focused and mint or current and Parts.current or tile
    local color = focused and ink or current and mint or paper
    rect(r.x, r.y, r.w, r.h, l.radius, bg)
    local x = r.x + l.gap + l.figure * 0.48
    overlay.push(x, r.cy, l.figure / 32)
    Figures[kind][id](focused and ink or mint, focused and 0x458876 or 0x56898a)
    overlay.pop()
    x = x + l.figure * 0.60
    label(font, Catalog[kind][id], x, r.cy, l.text, color, r.x + r.w - x - l.gap - (current and 17 or 0))
    if current then Parts.check(r.x + r.w - 13, r.cy, focused and ink or mint, bg) end
end

return function(menu, l)
    local fonts, pad = menu.fonts, Gamepad.used()
    Parts.frame(fonts, l, "Gesten", pad and "B" or "Esc")
    for kind, y in pairs(l.headings) do
        label(fonts.serif, headings[kind], l.panel.x + l.pad, y, l.titleSize - 3, paper, l.panel.w / 2)
    end
    for i, r in ipairs(l.items) do
        local kind, id = Catalog.find(i)
        if kind == "area" then
            area(menu, l, r, id, menu.index == i)
        elseif kind == "emote" then
            gesture(fonts.bold, l, r, id, menu.index == i)
        else
            style(fonts.bold, l, r, kind, id, menu.index == i, menu[kind] == id)
        end
    end
    local kind, third = Catalog.find(menu.index), l.items[1].w
    Parts.hint(fonts, l, l.items[1].cx, third, pad and "Y" or "Tab", following[kind])
    Parts.hint(fonts, l, l.items[2].cx, third, pad and "Kreuz" or "Pfeile", "Auswählen")
    Parts.hint(fonts, l, l.items[3].cx, third, pad and "A" or "Enter", verbs[kind])
end
